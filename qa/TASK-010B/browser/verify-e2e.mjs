import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { launchChrome } from './cdp.mjs';

const baseUrl = process.env.TF_BASE_URL;
const mediaRoot = process.env.TF_MEDIA_ROOT;
const runDir = process.env.TF_RUN_DIR;
const outDir = process.env.TF_OUT_DIR;
const mysqlBin = process.env.TF_MYSQL_BIN;
const dbPort = process.env.TF_DB_PORT || '13307';
const chromePath = process.env.TF_CHROME_PATH;
const fixtureScript = process.env.TF_FIXTURE_SCRIPT;

const fixtureDir = path.join(runDir, 'fixtures');
execFileSync('powershell', [
  '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', fixtureScript, '-Dir', fixtureDir,
], { stdio: 'inherit' });

function runSql(sql) {
  return execFileSync(mysqlBin, [
    '--no-defaults', '--protocol=TCP', '--host=127.0.0.1', `--port=${dbPort}`,
    '--user=root', '--default-character-set=utf8mb4', '--skip-column-names', '--batch',
    'trofinder',
  ], { input: sql + '\n', encoding: 'utf8' }).trim();
}

function assert(cond, msg) {
  if (!cond) throw new Error(`ASSERTION_FAILED: ${msg}`);
}

const browser = await launchChrome(runDir, chromePath);
const cdp = browser.client;
const consoleErrors = [];
const pageErrors = [];
let allowExpected404Console = false;

cdp.listeners.push((msg) => {
  if (msg.method === 'Runtime.exceptionThrown') {
    pageErrors.push(msg.params.exceptionDetails?.text || 'Runtime exception');
  } else if (msg.method === 'Console.messageAdded' && msg.params.message?.level === 'error') {
    const txt = msg.params.message.text || '';
    if (!(allowExpected404Console && txt.includes('404'))) {
      consoleErrors.push(txt);
    }
  }
});
await cdp.send('Console.enable');

async function checkViewportOverflow(vpName, width, height) {
  await cdp.setViewport(width, height);
  const metrics = await cdp.evalExpr(`({ w: window.innerWidth, sw: document.documentElement.scrollWidth })`);
  assert(metrics.sw <= metrics.w, `Horizontal overflow at ${vpName} (${width}px): scrollWidth=${metrics.sw} > innerWidth=${metrics.w}`);
}

async function setFilesBySelector(selector, filePaths) {
  const { root } = await cdp.send('DOM.getDocument', { depth: -1 });
  const { nodeId } = await cdp.send('DOM.querySelector', { nodeId: root.nodeId, selector });
  assert(nodeId > 0, `Input selector not found: ${selector}`);
  await cdp.send('DOM.setFileInputFiles', { nodeId, files: filePaths });
  await cdp.sleep(250);
}

try {
  await cdp.setViewport(1440, 900);

  // 1. Guest Public Views
  await cdp.goto(`${baseUrl}/home`);
  const homeGuestInfo = await cdp.evalExpr(`({
    cookie: document.cookie,
    hasFavToggle: document.documentElement.outerHTML.includes('/user/favorites/toggle'),
    hasGuestSaveCta: !!document.querySelector('a.tf-fav-btn--guest')
  })`);
  assert(homeGuestInfo.cookie === '' && !homeGuestInfo.hasFavToggle && homeGuestInfo.hasGuestSaveCta,
    `Home Guest failed contract: ${JSON.stringify(homeGuestInfo)}`);
  await cdp.screenshot(path.join(outDir, 'after-home-desktop.png'));

  await cdp.goto(`${baseUrl}/rooms`);
  await cdp.screenshot(path.join(outDir, 'after-rooms-desktop.png'));

  await cdp.goto(`${baseUrl}/room?id=1`);
  const seedDetailInfo = await cdp.evalExpr(`document.body.innerText.includes('Chưa có ảnh.')`);
  assert(seedDetailInfo, 'Seed room id=1 must preserve "Chưa có ảnh."');

  // 2. Login as an@example.test & check F03 UX labels (no raw USER / Khu vực User)
  await cdp.goto(`${baseUrl}/login`);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`(() => {
      document.querySelector('input[name="email"]').value = 'an@example.test';
      document.querySelector('input[name="password"]').value = 'TroFinder-Demo-001!';
      document.querySelector('form').submit();
    })()`),
  ]);
  await cdp.sleep(200);
  const accCheck = await cdp.evalExpr(`({
    roleMarker: document.body.getAttribute('data-tf-role'),
    text: document.body.innerText,
    hasCodeRoute: document.body.innerHTML.includes('<code>/user/')
  })`);
  assert(
    accCheck.roleMarker === 'USER'
    && !accCheck.hasCodeRoute
    && accCheck.text.includes('Khu vực cá nhân')
    && accCheck.text.includes('Thành viên')
    && !accCheck.text.includes('Khu vực User'),
    `F03 account UX label check failed`
  );

  // 3. Profile page QA
  await cdp.goto(`${baseUrl}/user/profile`);
  const profBefore = await cdp.evalExpr(`(() => {
    const toggle = document.querySelector('[data-tf-password-toggle="prof-new-pwd"]');
    const input = document.getElementById('prof-new-pwd');
    toggle.click();
    const afterToggle = input.type;
    toggle.click();
    input.value = 'short';
    input.dispatchEvent(new Event('input'));
    const errClass = document.querySelector('[data-tf-rule="length"]').classList.contains('is-error');
    input.value = 'ValidPassword123!';
    input.dispatchEvent(new Event('input'));
    document.getElementById('prof-confirm-pwd').value = 'ValidPassword123!';
    document.getElementById('prof-confirm-pwd').dispatchEvent(new Event('input'));
    const metLen = document.querySelector('[data-tf-rule="length"]').classList.contains('is-met');
    const metMatch = document.querySelector('[data-tf-rule="match"]').classList.contains('is-met');
    input.value = '';
    document.getElementById('prof-confirm-pwd').value = '';
    input.dispatchEvent(new Event('input'));
    document.getElementById('prof-confirm-pwd').dispatchEvent(new Event('input'));
    return { afterToggle, errClass, metLen, metMatch };
  })()`);
  assert(profBefore.afterToggle === 'text' && profBefore.errClass && profBefore.metLen && profBefore.metMatch,
    `Profile toggle/checklist failed: ${JSON.stringify(profBefore)}`);

  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`(() => {
      document.getElementById('prof-curr-pwd').value = 'SecretWrongPass!';
      document.getElementById('prof-new-pwd').value = 'AnotherSecret123!';
      document.getElementById('prof-confirm-pwd').value = 'AnotherSecret123!';
      document.querySelector('main form').submit();
    })()`),
  ]);
  const profErrState = await cdp.evalExpr(`({
    hasErr: !!document.querySelector('[data-tf-field-error="currentPassword"]'),
    currVal: document.getElementById('prof-curr-pwd').value,
    newVal: document.getElementById('prof-new-pwd').value,
    leaked: document.documentElement.innerHTML.includes('SecretWrongPass!')
  })`);
  assert(profErrState.hasErr && profErrState.currVal === '' && profErrState.newVal === '' && !profErrState.leaked,
    `Profile error state leaked password`);

  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`(() => {
      document.getElementById('prof-phone').value = '0905888999';
      document.querySelector('main form').submit();
    })()`),
  ]);
  await cdp.sleep(200);
  const profSaved = await cdp.evalExpr(`document.getElementById('prof-phone').value === '0905888999'`);
  assert(profSaved, 'Profile phone save failed');
  await cdp.screenshot(path.join(outDir, 'after-profile-desktop.png'));

  // 4A. F01 Native Upload Fallback Tests: (1) DataTransfer missing & (2) runtime input.files assignment rejection
  const dtMockScript = await cdp.send('Page.addScriptToEvaluateOnNewDocument', {
    source: `
      (function () {
        const origDesc = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'files');
        Object.defineProperty(HTMLInputElement.prototype, 'files', {
          configurable: true,
          get() { return origDesc.get.call(this); },
          set(val) {
            if (val && val.length > 0) {
              throw new Error('Simulated non-empty input.files write failure');
            }
          }
        });
      })();
    `,
  });
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await setFilesBySelector('#room-images-input', [
    path.join(fixtureDir, 'room-cover.jpg'),
    path.join(fixtureDir, 'invalid-notes.txt'),
  ]);
  const runtimeFallbackUpload = await cdp.evalExpr(`({
    zoneFallback: document.querySelector('[data-tf-upload-zone]').classList.contains('is-native-fallback'),
    labelText: document.querySelector('[data-tf-upload-label]').textContent,
    previewCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    removeButtons: document.querySelectorAll('.tf-upload-preview-card__remove').length,
    inputLen: document.getElementById('room-images-input').files.length,
    feedbackVisible: !document.querySelector('[data-tf-upload-feedback]').hidden
  })`);
  assert(
    runtimeFallbackUpload.zoneFallback
    && !runtimeFallbackUpload.labelText.includes('kéo thả')
    && runtimeFallbackUpload.previewCount === runtimeFallbackUpload.inputLen
    && runtimeFallbackUpload.inputLen === 2
    && runtimeFallbackUpload.removeButtons === 0
    && runtimeFallbackUpload.feedbackVisible,
    `F01 runtime fallback check failed: ${JSON.stringify(runtimeFallbackUpload)}`
  );
  await cdp.send('Page.removeScriptToEvaluateOnNewDocument', { identifier: dtMockScript.identifier });

  const noDtMockScript = await cdp.send('Page.addScriptToEvaluateOnNewDocument', {
    source: `window.DataTransfer = undefined;`,
  });
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await setFilesBySelector('#room-images-input', [path.join(fixtureDir, 'room-cover.jpg')]);
  const noDtUpload = await cdp.evalExpr(`({
    zoneFallback: document.querySelector('[data-tf-upload-zone]').classList.contains('is-native-fallback'),
    previewCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    inputLen: document.getElementById('room-images-input').files.length,
    removeButtons: document.querySelectorAll('.tf-upload-preview-card__remove').length
  })`);
  assert(
    noDtUpload.zoneFallback && noDtUpload.previewCount === 1 && noDtUpload.inputLen === 1 && noDtUpload.removeButtons === 0,
    `F01 DataTransfer=undefined fallback failed: ${JSON.stringify(noDtUpload)}`
  );
  await cdp.send('Page.removeScriptToEvaluateOnNewDocument', { identifier: noDtMockScript.identifier });

  // 4B. Full Upload + Server 400 + MIME/Size + Blob Preview + Remove + Submit
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`(() => {
      document.getElementById('room-title').value = 'Draft Giữ Lại Khi Lỗi';
      document.getElementById('room-description').value = 'Mo ta';
      document.getElementById('room-price').value = '0';
      document.getElementById('room-area-m2').value = '20';
      document.getElementById('room-address').value = 'Dia chi hop le';
      document.getElementById('room-phone').value = '0905888999';
      const f = document.querySelector('form[data-tf-room-form="create"]');
      f.noValidate = true;
      f.submit();
    })()`),
  ]);
  const form400Check = await cdp.evalExpr(`({
    keptTitle: document.getElementById('room-title').value,
    hasInlineErr: !!document.querySelector('.tf-field-error')
  })`);
  assert(form400Check.keptTitle === 'Draft Giữ Lại Khi Lỗi' && form400Check.hasInlineErr,
    `Form 400 failed to preserve value or show inline error`);

  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await setFilesBySelector('#room-images-input', [path.join(fixtureDir, 'invalid-notes.txt')]);
  const badMimeMsg = await cdp.evalExpr(`document.querySelector('[data-tf-upload-feedback]').textContent`);
  assert(badMimeMsg.includes('JPG') && badMimeMsg.includes('PNG'), `Expected MIME error, got: ${badMimeMsg}`);

  await setFilesBySelector('#room-images-input', [path.join(fixtureDir, 'oversize.png')]);
  const badSizeMsg = await cdp.evalExpr(`document.querySelector('[data-tf-upload-feedback]').textContent`);
  assert(badSizeMsg.includes('5 MB'), `Expected 5 MB error, got: ${badSizeMsg}`);

  await setFilesBySelector('#room-images-input', [
    path.join(fixtureDir, 'room-cover.jpg'),
    path.join(fixtureDir, 'room-kitchen.png'),
    path.join(fixtureDir, 'room-balcony.jpg'),
  ]);
  const prev3 = await cdp.evalExpr(`({
    count: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    inputLen: document.getElementById('room-images-input').files.length,
    isBlob: document.querySelector('[data-tf-upload-preview-item] img').src.startsWith('blob:')
  })`);
  assert(prev3.count === 3 && prev3.inputLen === 3 && prev3.isBlob, `Expected 3 synced blob previews`);

  await cdp.evalExpr(`document.querySelectorAll('.tf-upload-preview-card__remove')[2].click()`);
  await cdp.sleep(150);
  const prev2 = await cdp.evalExpr(`({
    count: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    inputLen: document.getElementById('room-images-input').files.length
  })`);
  assert(prev2.count === 2 && prev2.inputLen === 2, `Preview removal failed to sync DataTransfer`);

  await cdp.evalExpr(`(() => {
    document.getElementById('room-title').value = 'Phòng Studio Ban Công Mỹ Khê';
    document.getElementById('room-area').value = document.querySelector('#room-area option[value]:not([value=""])').value;
    document.getElementById('room-description').value = 'Phòng mới xây rộng rãi, có ban công thoáng mát, gần biển Mỹ Khê và chợ đêm, giờ giấc tự do.';
    document.getElementById('room-price').value = '3200000';
    document.getElementById('room-price').dispatchEvent(new Event('input'));
    document.getElementById('room-area-m2').value = '28.5';
    document.getElementById('room-address').value = '42 Võ Văn Kiệt, Sơn Trà, Đà Nẵng';
    document.getElementById('room-phone').value = '0905888999';
    document.querySelectorAll('input[name="amenityId"]').forEach((cb, i) => { cb.checked = i < 3; });
  })()`);
  await cdp.screenshot(path.join(outDir, 'after-room-form-desktop.png'));

  await setFilesBySelector('#room-images-input', [path.join(fixtureDir, 'room-balcony.jpg')]);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('form[data-tf-room-form="create"]').submit()`),
  ]);
  await cdp.sleep(250);

  const postCreatePath = await cdp.evalExpr(`window.location.pathname`);
  assert(postCreatePath.endsWith('/user/rooms'), `Expected PRG to /user/rooms after create`);
  const newRoomId = runSql("SELECT id FROM rooms WHERE title = 'Phòng Studio Ban Công Mỹ Khê' ORDER BY id DESC LIMIT 1");
  assert(/^\d+$/.test(newRoomId), `Created room not found in DB`);

  const myRoomCheck = await cdp.evalExpr(`(() => {
    const row = document.querySelector('[data-tf-managed-room="${newRoomId}"]');
    const img = row.querySelector('img[data-tf-media-img]');
    return {
      found: !!row,
      imgLoaded: img && img.complete && img.naturalWidth > 0,
      hasFormattedPrice: row.innerText.includes('3.200.000'),
      noRevisionLabel: !row.innerText.includes('Phiên bản')
    };
  })()`);
  assert(myRoomCheck.found && myRoomCheck.imgLoaded && myRoomCheck.hasFormattedPrice && myRoomCheck.noRevisionLabel,
    `My Rooms check failed: ${JSON.stringify(myRoomCheck)}`);
  await cdp.screenshot(path.join(outDir, 'after-my-rooms-desktop.png'));
  await checkViewportOverflow('my-rooms-360', 360, 780);
  await cdp.screenshot(path.join(outDir, 'after-my-rooms-mobile-360.png'));
  await cdp.setViewport(1440, 900);

  // 5. Edit Room + Dirty Guard + Cover + Delete + Stale 409 + F03 check
  await cdp.goto(`${baseUrl}/user/rooms/edit?id=${newRoomId}`);
  await cdp.sleep(200);
  const editInit = await cdp.evalExpr(`({
    imgCards: document.querySelectorAll('[data-tf-room-image]').length,
    loadedAll: Array.from(document.querySelectorAll('[data-tf-room-image] img')).every((i) => i.complete && i.naturalWidth > 0),
    hasHiddenRevision: !!document.querySelector('input[type="hidden"][name="contentRevision"]'),
    noVisibleRevisionLabel: !document.body.innerText.includes('Phiên bản')
  })`);
  assert(editInit.imgCards === 3 && editInit.loadedAll && editInit.hasHiddenRevision && editInit.noVisibleRevisionLabel,
    `Edit room check failed: ${JSON.stringify(editInit)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-edit-desktop.png'));

  let dialogSeen = false;
  const dialogPromise = cdp.waitForEvent('Page.javascriptDialogOpening').then(async () => {
    dialogSeen = true;
    await cdp.send('Page.handleJavaScriptDialog', { accept: false });
  });
  await cdp.evalExpr(`(() => {
    document.getElementById('room-title').value = 'Phòng Studio Unsaved Change';
    document.querySelector('form[action$="/images/cover"] button[type="submit"]').click();
  })()`);
  await dialogPromise;
  await cdp.sleep(100);
  assert(dialogSeen && (await cdp.evalExpr(`document.getElementById('room-title').value`)) === 'Phòng Studio Unsaved Change',
    'Dirty edit guard failed');

  await cdp.goto(`${baseUrl}/user/rooms/edit?id=${newRoomId}`);
  await cdp.sleep(150);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('form[action$="/images/cover"] button[type="submit"]').click()`),
  ]);
  await cdp.sleep(200);
  assert((await cdp.evalExpr(`document.querySelector('input[name="contentRevision"]').value`)) === '2', 'Cover revision failed');

  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelectorAll('form[action$="/images/delete"] button[type="submit"]')[2].click()`),
  ]);
  await cdp.sleep(200);
  const afterDel = await cdp.evalExpr(`({
    count: document.querySelectorAll('[data-tf-room-image]').length,
    rev: document.querySelector('input[name="contentRevision"]').value,
    firstImageId: document.querySelector('[data-tf-room-image]').getAttribute('data-tf-room-image')
  })`);
  assert(afterDel.count === 2 && afterDel.rev === '3', 'Delete image revision failed');

  const staleStatus = await cdp.evalExpr(`(async () => {
    const token = document.querySelector('input[name="csrfToken"]').value;
    const body = new URLSearchParams({
      csrfToken: token,
      id: '${newRoomId}',
      contentRevision: '1',
      imageId: '${afterDel.firstImageId}'
    });
    const r = await fetch('${baseUrl}/user/rooms/images/delete', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body
    });
    return r.status;
  })()`);
  assert(staleStatus === 409, `Expected 409 Conflict, got ${staleStatus}`);

  runSql(`UPDATE rooms SET approval_status = 'APPROVED', created_at = '2031-01-01 00:00:00' WHERE id = ${newRoomId}`);

  // 6A. F02 Gallery Progressive Enhancement (NO JS mode)
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: true });
  await cdp.goto(`${baseUrl}/room?id=${newRoomId}`);
  await cdp.sleep(250);
  const galleryNoJs = await cdp.evalExpr(`(() => {
    const gal = document.querySelector('[data-tf-gallery]');
    const mainImg = document.querySelector('[data-tf-gallery-main]');
    const mainLink = document.querySelector('[data-tf-gallery-main-link]');
    const thumbs = Array.from(document.querySelectorAll('[data-tf-gallery-thumb]'));
    const jsOnlyEls = Array.from(document.querySelectorAll('.tf-gallery-js-only'));
    const lb = document.getElementById('tf-gallery-lightbox');
    return {
      readyClass: gal.classList.contains('tf-pub-gallery-ready'),
      mainLoaded: mainImg && mainImg.complete && mainImg.naturalWidth > 0,
      mainHref: mainLink ? mainLink.getAttribute('href') : '',
      thumbsCount: thumbs.length,
      allThumbAnchors: thumbs.every((t) => t.tagName === 'A' && (t.getAttribute('href') || '').includes('/media?id=')),
      allThumbImgsLoaded: thumbs.every((t) => { const i = t.querySelector('img'); return i && i.complete && i.naturalWidth > 0; }),
      jsOnlyAllHidden: jsOnlyEls.every((el) => getComputedStyle(el).display === 'none'),
      lightboxHidden: lb && lb.hidden === true
    };
  })()`);
  assert(
    !galleryNoJs.readyClass
    && galleryNoJs.mainLoaded
    && galleryNoJs.mainHref.includes('/media?id=')
    && galleryNoJs.thumbsCount === 2
    && galleryNoJs.allThumbAnchors
    && galleryNoJs.allThumbImgsLoaded
    && galleryNoJs.jsOnlyAllHidden
    && galleryNoJs.lightboxHidden,
    `F02 gallery no-JS check failed: ${JSON.stringify(galleryNoJs)}`
  );
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: false });

  // 6B. Gallery WITH JS (Keyboard, Thumb Switch, Favorite, Lightbox Escape + Focus Restore)
  await cdp.goto(`${baseUrl}/room?id=${newRoomId}`);
  await cdp.sleep(250);
  const detailPre = await cdp.evalExpr(`({
    readyClass: document.querySelector('[data-tf-gallery]').classList.contains('tf-pub-gallery-ready'),
    mainLoaded: document.querySelector('[data-tf-gallery-main]').complete && document.querySelector('[data-tf-gallery-main]').naturalWidth > 0,
    thumbCount: document.querySelectorAll('[data-tf-gallery-thumb]').length,
    counter1: document.querySelector('[data-tf-gallery-counter]').textContent.trim(),
    navVisible: getComputedStyle(document.querySelector('[data-tf-gallery-next]')).display !== 'none'
  })`);
  assert(detailPre.readyClass && detailPre.mainLoaded && detailPre.thumbCount === 2 && detailPre.counter1 === '1 / 2' && detailPre.navVisible,
    `Gallery JS check failed: ${JSON.stringify(detailPre)}`);

  await cdp.evalExpr(`(() => {
    const firstThumb = document.querySelectorAll('[data-tf-gallery-thumb]')[0];
    firstThumb.focus();
    firstThumb.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true }));
  })()`);
  await cdp.sleep(200);
  assert((await cdp.evalExpr(`document.querySelector('[data-tf-gallery-counter]').textContent.trim()`)) === '2 / 2', 'ArrowRight failed');

  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('form[action$="/user/favorites/toggle"] button').click()`),
  ]);
  await cdp.sleep(200);
  assert(await cdp.evalExpr(`document.querySelector('form[action$="/user/favorites/toggle"] button').classList.contains('is-favorited')`), 'Detail favorite failed');
  await cdp.screenshot(path.join(outDir, 'after-detail-user-desktop.png'));

  await cdp.evalExpr(`document.querySelector('[data-tf-gallery-zoom]').click()`);
  await cdp.sleep(200);
  assert(await cdp.evalExpr(`!document.getElementById('tf-gallery-lightbox').hidden`), 'Lightbox did not open');
  await cdp.screenshot(path.join(outDir, 'after-detail-lightbox-desktop.png'), false);

  await cdp.evalExpr(`document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))`);
  await cdp.sleep(150);
  const lbClosed = await cdp.evalExpr(`({
    hidden: document.getElementById('tf-gallery-lightbox').hidden,
    focusedIsZoom: document.activeElement === document.querySelector('[data-tf-gallery-zoom]')
  })`);
  assert(lbClosed.hidden && lbClosed.focusedIsZoom, 'Lightbox close/focus restore failed');

  // 7. Home & Search User Favorite Preservation + Header F03 check
  await cdp.goto(`${baseUrl}/home`);
  await cdp.sleep(200);
  const homeUserCheck = await cdp.evalExpr(`(() => {
    const card = document.querySelector('[data-tf-room-id="${newRoomId}"]');
    const img = card.querySelector('img[data-tf-media-img]');
    const fav = card.querySelector('form[action$="/user/favorites/toggle"] button');
    const headerText = document.querySelector('.tf-header').innerText;
    return {
      loaded: img && img.complete && img.naturalWidth > 0,
      isFav: fav && fav.classList.contains('is-favorited'),
      headerClean: headerText.includes('Thành viên') && headerText.includes('Khu vực cá nhân') && !headerText.includes('Khu vực User')
    };
  })()`);
  assert(homeUserCheck.loaded && homeUserCheck.isFav && homeUserCheck.headerClean,
    `Home User check failed: ${JSON.stringify(homeUserCheck)}`);
  await cdp.screenshot(path.join(outDir, 'after-home-user-desktop.png'));

  await cdp.goto(`${baseUrl}/rooms?keyword=Studio&minPrice=2000000&sort=price_desc`);
  await cdp.sleep(200);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('[data-tf-room-id="${newRoomId}"] form[action$="/user/favorites/toggle"] button').click()`),
  ]);
  await cdp.sleep(200);
  const urlSearch1 = await cdp.evalExpr(`window.location.search`);
  assert(urlSearch1.includes('keyword=Studio') && urlSearch1.includes('minPrice=2000000') && urlSearch1.includes('sort=price_desc'), 'Search filters lost');
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('[data-tf-room-id="${newRoomId}"] form[action$="/user/favorites/toggle"] button').click()`),
  ]);
  await cdp.sleep(200);
  await cdp.screenshot(path.join(outDir, 'after-rooms-user-desktop.png'));

  // 8. Favorites Page + Hidden Favorite Isolation
  const hiddenRoomId = runSql("SELECT id FROM rooms WHERE title = 'Phòng chờ duyệt' LIMIT 1");
  const anUserId = runSql("SELECT id FROM users WHERE email = 'an@example.test' LIMIT 1");
  runSql(`INSERT IGNORE INTO favorites(user_id, room_id) VALUES (${anUserId}, ${hiddenRoomId})`);

  await cdp.goto(`${baseUrl}/user/favorites`);
  await cdp.sleep(200);
  const favPageCheck = await cdp.evalExpr(`(() => {
    const html = document.body.innerHTML;
    return {
      hasVisibleSavedCard: !!document.querySelector('[data-tf-room-id="${newRoomId}"]'),
      hasHiddenEl: !!document.querySelector('[data-tf-hidden-favorite="${hiddenRoomId}"]'),
      leakedHiddenTitle: html.includes('Phòng chờ duyệt'),
      leakedHiddenLink: html.includes('/room?id=${hiddenRoomId}')
    };
  })()`);
  assert(favPageCheck.hasVisibleSavedCard && favPageCheck.hasHiddenEl && !favPageCheck.leakedHiddenTitle && !favPageCheck.leakedHiddenLink,
    `Favorites isolation check failed`);
  await cdp.screenshot(path.join(outDir, 'after-favorites-desktop.png'));
  await checkViewportOverflow('favorites-360', 360, 780);
  await cdp.screenshot(path.join(outDir, 'after-favorites-mobile-360.png'));

  // 9. Multi-Viewport Responsive Checks + Mobile Screenshots BEFORE deleting physical file
  for (const [label, url] of [
    ['home', `${baseUrl}/home`],
    ['rooms', `${baseUrl}/rooms`],
    ['detail', `${baseUrl}/room?id=${newRoomId}`],
    ['my-rooms', `${baseUrl}/user/rooms`],
    ['room-form', `${baseUrl}/user/rooms/create`],
    ['favorites', `${baseUrl}/user/favorites`],
    ['profile', `${baseUrl}/user/profile`],
  ]) {
    await cdp.goto(url);
    for (const [w, h] of [[360, 780], [390, 844], [768, 1024], [1024, 768], [1440, 900]]) {
      await checkViewportOverflow(`${label}@${w}`, w, h);
    }
  }
  await cdp.setViewport(390, 844);
  await cdp.goto(`${baseUrl}/room?id=${newRoomId}`);
  await cdp.screenshot(path.join(outDir, 'after-detail-mobile-390.png'));
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await cdp.screenshot(path.join(outDir, 'after-room-form-mobile-390.png'));

  // 10. Broken Media 404 Fallback UI Check
  await cdp.setViewport(1440, 900);
  const imageFiles = fs.readdirSync(mediaRoot, { recursive: true }).filter((f) => /\.(png|jpe?g)$/i.test(String(f)));
  assert(imageFiles.length > 0, 'Expected physical media files in isolated mediaRoot');
  fs.rmSync(path.join(mediaRoot, String(imageFiles[0])), { force: true });
  allowExpected404Console = true;
  await cdp.goto(`${baseUrl}/room?id=${newRoomId}`);
  await cdp.sleep(300);
  allowExpected404Console = false;
  assert(await cdp.evalExpr(`Array.from(document.querySelectorAll('[data-tf-media-frame]')).some((f) => f.classList.contains('is-media-fallback'))`),
    'Broken/missing /media file did not trigger is-media-fallback UI state');

  // 11. No-JS Form Operations (Create + Delete + Hidden Unsave)
  await cdp.setViewport(1440, 900);
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: true });
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`(() => {
      document.getElementById('room-title').value = 'NoJS Room QA';
      document.getElementById('room-area').value = document.querySelector('#room-area option[value]:not([value=""])').value;
      document.getElementById('room-description').value = 'Submitted without JavaScript enabled.';
      document.getElementById('room-price').value = '1950000';
      document.getElementById('room-area-m2').value = '19.5';
      document.getElementById('room-address').value = '99 Nguyen Luong Bang';
      document.getElementById('room-phone').value = '0905111222';
      document.querySelector('form[data-tf-room-form="create"]').submit();
    })()`),
  ]);
  const noJsCreatedId = runSql("SELECT id FROM rooms WHERE title = 'NoJS Room QA' ORDER BY id DESC LIMIT 1");
  assert(/^\d+$/.test(noJsCreatedId), 'Create room failed under No-JS mode');

  await cdp.goto(`${baseUrl}/user/rooms`);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('[data-tf-managed-room="${noJsCreatedId}"] form[action$="/user/rooms/delete"]').submit()`),
  ]);
  assert(runSql(`SELECT COUNT(*) FROM rooms WHERE id = ${noJsCreatedId}`) === '0', 'Delete room failed under No-JS mode');

  await cdp.goto(`${baseUrl}/user/favorites`);
  await Promise.all([
    cdp.waitForEvent('Page.loadEventFired'),
    cdp.evalExpr(`document.querySelector('[data-tf-hidden-favorite="${hiddenRoomId}"] form button').click()`),
  ]);
  assert(runSql(`SELECT COUNT(*) FROM favorites WHERE user_id = ${anUserId} AND room_id = ${hiddenRoomId}`) === '0',
    'No-JS unsave on hidden favorite failed');

  await cdp.send('Emulation.setScriptExecutionDisabled', { value: false });

  assert(pageErrors.length === 0, `JS Page exceptions encountered: ${JSON.stringify(pageErrors)}`);
  assert(consoleErrors.length === 0, `Unexpected Console errors encountered: ${JSON.stringify(consoleErrors)}`);
  console.log('ALL_BROWSER_E2E_CHECKS_PASSED_OK');
} finally {
  await browser.close();
}
