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

function pass(code, msg) {
  console.log(`PASS ${code} ${msg}`);
}

const browser = await launchChrome(runDir, chromePath);
const cdp = browser.client;
const consoleErrors = [];
const pageErrors = [];
let allowExpectedErrors = false;

cdp.listeners.push((msg) => {
  if (msg.method === 'Runtime.exceptionThrown') {
    pageErrors.push(msg.params.exceptionDetails?.text || 'Runtime exception');
  } else if (msg.method === 'Console.messageAdded' && msg.params.message?.level === 'error') {
    const txt = msg.params.message.text || '';
    if (!(allowExpectedErrors && (txt.includes('400') || txt.includes('404') || txt.includes('409')))) {
      consoleErrors.push(txt);
    }
  }
});
await cdp.send('Console.enable');

async function submitAndWaitLoad(fnExpr) {
  const loadPromise = cdp.waitForEvent('Page.loadEventFired');
  await cdp.evalExpr(fnExpr);
  await loadPromise;
  await cdp.sleep(150);
}

async function logoutIfSignedIn() {
  let hasLogout = await cdp.evalExpr(`!!document.querySelector('form[action*="/logout"]')`);
  if (!hasLogout) {
    await cdp.goto(`${baseUrl}/user/account`);
    hasLogout = await cdp.evalExpr(`!!document.querySelector('form[action*="/logout"]')`);
  }
  if (hasLogout) {
    await submitAndWaitLoad(`document.querySelector('form[action*="/logout"]').submit()`);
  } else {
    await cdp.send('Network.clearBrowserCookies');
  }
}

async function loginAs(email, password = 'TroFinder-Demo-001!') {
  await logoutIfSignedIn();
  await cdp.goto(`${baseUrl}/login`);
  await submitAndWaitLoad(`(() => {
    document.querySelector('input[name="email"]').value = ${JSON.stringify(email)};
    document.querySelector('input[name="password"]').value = ${JSON.stringify(password)};
    document.querySelector('form').submit();
  })()`);
}

async function setFilesBySelector(selector, filePaths) {
  const { root } = await cdp.send('DOM.getDocument', { depth: -1 });
  const { nodeId } = await cdp.send('DOM.querySelector', { nodeId: root.nodeId, selector });
  assert(nodeId > 0, `Input selector not found: ${selector}`);
  await cdp.send('DOM.setFileInputFiles', { nodeId, files: filePaths });
  await cdp.sleep(250);
}

async function checkViewports(label, widths = [360, 390, 768, 1024, 1440]) {
  for (const w of widths) {
    await cdp.setViewport(w, w < 768 ? 844 : 900);
    const m = await cdp.evalExpr(`({ w: window.innerWidth, sw: document.documentElement.scrollWidth })`);
    assert(m.sw <= m.w, `Horizontal overflow on ${label} at ${w}px: scrollWidth=${m.sw} > innerWidth=${m.w}`);
  }
  await cdp.setViewport(1280, 900);
}

const f1 = path.join(fixtureDir, 'room-1-anh-bia-tong-quan.jpg');
const f2Long = path.join(fixtureDir, 'room-2-gac-lung-sang-sua-ten-tap-tin-rat-dai-de-kiem-tra-cat-chuoi-ellipsis-khong-vo-giao-dien-tren-card.png');
const f3 = path.join(fixtureDir, 'room-3-khu-bep-tien-nghi.jpg');
const f4 = path.join(fixtureDir, 'room-4-ban-cong-thoang-mat.png');
const f5 = path.join(fixtureDir, 'room-5-nha-ve-sinh-rieng.jpg');
const f6 = path.join(fixtureDir, 'room-6-vuot-gioi-han.jpg');
const fTxt = path.join(fixtureDir, 'invalid-notes.txt');
const fWebp = path.join(fixtureDir, 'fake-webp.webp');
const fOversize = path.join(fixtureDir, 'oversize.png');

try {
  // 1. Auth UX Copy Polish & Balance
  await cdp.setViewport(1280, 900);
  await cdp.goto(`${baseUrl}/login`);
  const loginCheck = await cdp.evalExpr(`({
    bodyText: document.body.innerText,
    hasCodeTag: !!document.querySelector('.tf-auth-aside code')
  })`);
  assert(!loginCheck.bodyText.includes('CSRF token') && !loginCheck.bodyText.includes('LOCKED') && !loginCheck.hasCodeTag,
    `Login aside still has raw technical terms: ${JSON.stringify(loginCheck)}`);
  await checkViewports('login');
  await cdp.screenshot(path.join(outDir, 'after-login-desktop.png'));
  pass('T01-LOGIN', 'Login aside displays natural Vietnamese copy without technical tags');

  await cdp.goto(`${baseUrl}/register`);
  const regCheck = await cdp.evalExpr(`({
    bodyText: document.body.innerText,
    hasUserTag: document.body.innerText.includes('(USER)') || document.body.innerHTML.includes('<code>USER</code>')
  })`);
  assert(!regCheck.hasUserTag, `Register aside still shows USER tag: ${JSON.stringify(regCheck)}`);
  await checkViewports('register');
  await cdp.screenshot(path.join(outDir, 'after-register-desktop.png'));
  pass('T01-REGISTER', 'Register aside displays natural Vietnamese copy and balanced spacing');

  // 2. Room Create — Dropzone Hero, Keyboard, Drag-Over & Drag-Drop, Preview Grid
  await loginAs('an@example.test');
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await cdp.setViewport(1280, 900);

  const heroCheck = await cdp.evalExpr(`(() => {
    const zone = document.querySelector('[data-tf-upload-zone]');
    const drop = document.querySelector('[data-tf-upload-drop]');
    const browse = document.querySelector('[data-tf-upload-browse]');
    const input = document.querySelector('#room-images-input');
    const heroRect = drop ? drop.getBoundingClientRect() : null;
    const browseRect = browse ? browse.getBoundingClientRect() : null;
    const inputStyle = input ? getComputedStyle(input) : null;
    return {
      isEnhanced: !!zone?.classList.contains('is-enhanced'),
      heroHeight: heroRect ? Math.round(heroRect.height) : 0,
      hasIcon: !!drop?.querySelector('.tf-upload-hero__icon svg'),
      browseVisible: !!browseRect && browseRect.width > 80 && browseRect.height >= 32,
      inputRect: input ? input.getBoundingClientRect() : null,
      inputOpacity: inputStyle?.opacity,
    };
  })()`);
  assert(heroCheck.isEnhanced && heroCheck.heroHeight >= 180 && heroCheck.hasIcon && heroCheck.browseVisible,
    `Dropzone hero geometry not upgraded: ${JSON.stringify(heroCheck)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-create-desktop.png'));
  await cdp.setViewport(390, 844);
  await cdp.screenshot(path.join(outDir, 'after-room-create-mobile-empty.png'));
  await cdp.setViewport(1280, 900);
  pass('T02-HERO', `Dropzone hero enhanced (${heroCheck.heroHeight}px tall on desktop) with icon and visible select CTA`);

  // Keyboard Tab reachability of file input
  const focusReach = await cdp.evalExpr(`(() => {
    const input = document.querySelector('#room-images-input');
    input.focus();
    const drop = document.querySelector('[data-tf-upload-drop]');
    return document.activeElement === input && !!drop.matches(':focus-within');
  })()`);
  assert(focusReach, 'Keyboard focus does not activate :focus-within on dropzone hero');
  await cdp.evalExpr(`document.activeElement && document.activeElement.blur && document.activeElement.blur()`);
  pass('T02-FOCUS', 'Keyboard focus reaches file input and highlights dropzone hero');

  // Drag-over visual highlight + Drag-drop simulation with File
  const f1Bytes = Array.from(fs.readFileSync(f1));
  await cdp.evalExpr(`(() => {
    const drop = document.querySelector('[data-tf-upload-drop]');
    const dt = new DataTransfer();
    dt.items.add(new File([new Uint8Array(${JSON.stringify(f1Bytes)})], 'room-1-anh-bia-tong-quan.jpg', { type: 'image/jpeg' }));
    drop.dispatchEvent(new DragEvent('dragenter', { bubbles: true, cancelable: true, dataTransfer: dt }));
    drop.dispatchEvent(new DragEvent('dragover', { bubbles: true, cancelable: true, dataTransfer: dt }));
  })()`);
  await cdp.sleep(100);
  const dragOverState = await cdp.evalExpr(`({
    zoneHas: document.querySelector('[data-tf-upload-zone]')?.classList.contains('is-dragover'),
    dropHas: document.querySelector('[data-tf-upload-drop]')?.classList.contains('is-dragover')
  })`);
  assert(dragOverState.zoneHas && dragOverState.dropHas, `Dragover visual class missing: ${JSON.stringify(dragOverState)}`);
  await cdp.screenshot(path.join(outDir, 'after-drag-over-desktop.png'));

  await cdp.evalExpr(`(() => {
    const drop = document.querySelector('[data-tf-upload-drop]');
    const dt = new DataTransfer();
    dt.items.add(new File([new Uint8Array(${JSON.stringify(f1Bytes)})], 'room-1-anh-bia-tong-quan.jpg', { type: 'image/jpeg' }));
    drop.dispatchEvent(new DragEvent('drop', { bubbles: true, cancelable: true, dataTransfer: dt }));
  })()`);
  await cdp.sleep(200);
  const afterDropState = await cdp.evalExpr(`({
    zoneHas: document.querySelector('[data-tf-upload-zone]')?.classList.contains('is-dragover'),
    dropHas: document.querySelector('[data-tf-upload-drop]')?.classList.contains('is-dragover'),
    inputLen: document.querySelector('#room-images-input')?.files.length,
    previewCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    selectedText: document.querySelector('[data-tf-upload-selected]')?.textContent
  })`);
  assert(!afterDropState.zoneHas && !afterDropState.dropHas && afterDropState.inputLen === 1 && afterDropState.previewCount === 1 && afterDropState.selectedText === '1',
    `Drop handler failed: ${JSON.stringify(afterDropState)}`);
  pass('T02-DRAGDROP', 'Dragover highlight activates cleanly and drop queues image #1 synced with input.files');

  // Add #2 (long filename) and #3 via native chooser simulation -> 3-column grid + ellipsis + zero overflow
  await setFilesBySelector('#room-images-input', [f2Long, f3]);
  const threeState = await cdp.evalExpr(`(() => {
    const cards = Array.from(document.querySelectorAll('[data-tf-upload-preview-item]'));
    const widths = cards.map((c) => Math.round(c.getBoundingClientRect().width));
    const names = Array.from(document.querySelectorAll('.tf-upload-preview-card__name')).map((el) => ({
      text: el.textContent,
      title: el.title,
      clientW: el.clientWidth,
      scrollW: el.scrollWidth
    }));
    const grid = document.querySelector('[data-tf-upload-previews]');
    return {
      inputLen: document.querySelector('#room-images-input')?.files.length,
      cardCount: cards.length,
      widths,
      names,
      selectedText: document.querySelector('[data-tf-upload-selected]')?.textContent,
      hasPendingBadge: cards.every((c) => c.innerText.includes('Chờ tải lên')),
      gridCols: grid ? getComputedStyle(grid).gridTemplateColumns : '',
      noPageOverflow: document.documentElement.scrollWidth <= window.innerWidth
    };
  })()`);
  assert(threeState.inputLen === 3 && threeState.cardCount === 3 && threeState.selectedText === '3'
    && threeState.hasPendingBadge && threeState.widths.every((w) => w >= 220),
    `3-card preview grid check failed: ${JSON.stringify(threeState)}`);
  assert(threeState.names[1].title.includes('ellipsis') && threeState.names[1].clientW < threeState.names[1].scrollW
    && threeState.noPageOverflow && threeState.widths.every((w) => Math.abs(w - threeState.widths[0]) <= 2),
    `Long filename overflowed card/page: ${JSON.stringify(threeState)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-create-3-desktop.png'));
  await checkViewports('room-create-3');
  await cdp.setViewport(390, 844);
  await cdp.screenshot(path.join(outDir, 'after-room-create-3-mobile.png'));
  await cdp.setViewport(1280, 900);
  pass('T02-GRID3', `Desktop 3-col preview grid balanced (${threeState.widths.join('/')}px), ellipsis safe, responsive clean`);

  // Invalid files (.txt, .webp, >5MB) keep queue intact
  await setFilesBySelector('#room-images-input', [fTxt, fWebp, fOversize]);
  const errCheck = await cdp.evalExpr(`({
    hidden: document.querySelector('[data-tf-upload-feedback]')?.hidden,
    isError: document.querySelector('[data-tf-upload-feedback]')?.classList.contains('is-error'),
    text: document.querySelector('[data-tf-upload-feedback]')?.textContent,
    inputLen: document.querySelector('#room-images-input')?.files.length,
    cardCount: document.querySelectorAll('[data-tf-upload-preview-item]').length
  })`);
  assert(!errCheck.hidden && errCheck.isError && errCheck.text.includes('JPG') && errCheck.text.includes('5 MB')
    && errCheck.inputLen === 3 && errCheck.cardCount === 3,
    `Invalid upload rejection check failed: ${JSON.stringify(errCheck)}`);
  pass('T02-INVALID', 'Bad MIME (.txt/.webp) and >5MB rejected cleanly with queue preserved');

  // Add #4 & #5 to reach 5/5 queued, then attempt #6 -> rejected cleanly
  await setFilesBySelector('#room-images-input', [f4, f5]);
  const fiveState = await cdp.evalExpr(`({
    inputLen: document.querySelector('#room-images-input')?.files.length,
    cardCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    isFull: document.querySelector('[data-tf-upload-zone]')?.classList.contains('is-queue-full'),
    selectedText: document.querySelector('[data-tf-upload-selected]')?.textContent,
    countText: document.querySelector('[data-tf-upload-count]')?.textContent
  })`);
  assert(fiveState.inputLen === 5 && fiveState.cardCount === 5 && fiveState.isFull && fiveState.selectedText === '5',
    `5/5 queued state failed: ${JSON.stringify(fiveState)}`);

  await setFilesBySelector('#room-images-input', [f6]);
  const sixReject = await cdp.evalExpr(`({
    inputLen: document.querySelector('#room-images-input')?.files.length,
    cardCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
    errText: document.querySelector('[data-tf-upload-feedback]')?.textContent
  })`);
  assert(sixReject.inputLen === 5 && sixReject.cardCount === 5 && sixReject.errText.includes('tối đa 5'),
    `6th queued image must be rejected: ${JSON.stringify(sixReject)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-create-5-error-desktop.png'));
  pass('T02-LIMIT-QUEUE', '5/5 queue reached and 6th image rejected with visible Vietnamese error');

  // Remove 2 queued photos via "Bỏ chọn" -> 3 remain, then submit Create
  await cdp.evalExpr(`document.querySelectorAll('.tf-upload-preview-card__remove')[4].click()`);
  await cdp.sleep(100);
  await cdp.evalExpr(`document.querySelectorAll('.tf-upload-preview-card__remove')[3].click()`);
  await cdp.sleep(100);
  const postRemoveLen = await cdp.evalExpr(`({
    inputLen: document.querySelector('#room-images-input')?.files.length,
    cardCount: document.querySelectorAll('[data-tf-upload-preview-item]').length
  })`);
  assert(postRemoveLen.inputLen === 3 && postRemoveLen.cardCount === 3, `Remove mismatch: ${JSON.stringify(postRemoveLen)}`);

  const createTitle = 'QA015 Studio Tiện Nghi 3 Ảnh';
  await cdp.evalExpr(`(() => {
    document.querySelector('#room-title').value = ${JSON.stringify(createTitle)};
    const areaSelect = document.querySelector('#room-area');
    if (areaSelect.options.length > 1) areaSelect.selectedIndex = 1;
    document.querySelector('#room-description').value = 'Phòng đẹp rộng rãi gần trung tâm Đà Nẵng, có gác lửng và ban công.';
    document.querySelector('#room-price').value = '2650000';
    document.querySelector('#room-area-m2').value = '26.5';
    document.querySelector('#room-address').value = '128 Nguyễn Lương Bằng, Liên Chiểu';
    document.querySelector('#room-phone').value = '0905123456';
  })()`);
  await submitAndWaitLoad(`document.querySelector('form[data-tf-room-form="create"]').submit()`);

  const createdId = runSql(`SELECT id FROM rooms WHERE title = '${createTitle}' LIMIT 1`);
  const dbImgCount = Number(runSql(`SELECT COUNT(*) FROM room_images WHERE room_id = ${createdId}`));
  assert(createdId && dbImgCount === 3, `Expected 3 saved images in DB, got room=${createdId}, imgs=${dbImgCount}`);
  pass('T02-SUBMIT-CREATE', `Create submitted with 3 uploaded images persisted in DB (room #${createdId})`);

  // 3. Edit Room: Saved Album Grid (3 cols), Cover Set, Upload +2 -> 5/5 Limit State, Delete #5 -> Unlocked
  await cdp.goto(`${baseUrl}/user/rooms/edit?id=${createdId}`);
  await cdp.setViewport(1280, 900);
  const edit3BeforeCover = await cdp.evalExpr(`(() => {
    const cards = Array.from(document.querySelectorAll('[data-tf-room-image]'));
    const widths = cards.map((c) => Math.round(c.getBoundingClientRect().width));
    const imgsLoaded = cards.every((c) => {
      const img = c.querySelector('img[data-tf-media-img]');
      return img && img.complete && img.naturalWidth > 0;
    });
    return {
      count: cards.length,
      widths,
      imgsLoaded,
      hasCoverPill: !!document.querySelector('.tf-existing-image-card.is-cover .tf-existing-image-card__cover-pill'),
      savedPillCount: document.querySelectorAll('.tf-existing-image-card__saved-pill').length
    };
  })()`);
  assert(edit3BeforeCover.count === 3 && edit3BeforeCover.widths.every((w) => w >= 220)
    && edit3BeforeCover.imgsLoaded && !edit3BeforeCover.hasCoverPill && edit3BeforeCover.savedPillCount === 3,
    `Edit 3 saved images initial check failed: ${JSON.stringify(edit3BeforeCover)}`);

  // Explicitly click "Đặt ảnh bìa" (no auto-cover on create)
  await submitAndWaitLoad(`document.querySelectorAll('form[action*="/user/rooms/images/cover"]')[0].submit()`);
  const secondCoverCount = Number(runSql(`SELECT COUNT(*) FROM room_images WHERE room_id = ${createdId} AND is_cover = 1`));
  const edit3WithCover = await cdp.evalExpr(`({
    hasCoverPill: !!document.querySelector('.tf-existing-image-card.is-cover .tf-existing-image-card__cover-pill'),
    savedPillCount: document.querySelectorAll('.tf-existing-image-card__saved-pill').length,
    coverTagCount: document.querySelectorAll('.tf-existing-image-card__cover-tag').length
  })`);
  assert(secondCoverCount === 1 && edit3WithCover.hasCoverPill && edit3WithCover.savedPillCount === 2 && edit3WithCover.coverTagCount === 1,
    `Expected explicit cover state after clicking set cover: ${JSON.stringify(edit3WithCover)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-edit-3-desktop.png'));
  await checkViewports('room-edit-3');
  await cdp.setViewport(390, 844);
  await cdp.screenshot(path.join(outDir, 'after-room-edit-3-mobile.png'));
  await cdp.setViewport(1280, 900);
  pass('T03-EDIT-GRID3', `Edit saved album 3-col layout balanced (${edit3BeforeCover.widths.join('/')}px), cover & saved cards verified`);
  pass('T03-COVER', 'Set cover image succeeded cleanly');

  // Upload 2 more photos on edit form -> reach 5/5 saved images -> limit state!
  await setFilesBySelector('#room-images-input', [f4, f5]);
  await submitAndWaitLoad(`document.querySelector('form[data-tf-room-form="edit"]').submit()`);
  const afterAddDbCount = Number(runSql(`SELECT COUNT(*) FROM room_images WHERE room_id = ${createdId}`));
  assert(afterAddDbCount === 5, `Expected 5 saved images after adding 2 on edit, got ${afterAddDbCount}`);

  await cdp.goto(`${baseUrl}/user/rooms/edit?id=${createdId}`);
  const limit5State = await cdp.evalExpr(`(() => {
    const limitEl = document.querySelector('[data-tf-upload-limit="true"]');
    const browseBtn = document.querySelector('[data-tf-upload-browse]');
    const input = document.querySelector('#room-images-input');
    const savedCards = document.querySelectorAll('[data-tf-room-image]').length;
    return {
      hasLimitBanner: !!limitEl,
      bannerText: limitEl ? limitEl.innerText : '',
      hasBrowseBtn: !!browseBtn,
      inputDisabled: !!input?.disabled,
      savedCards
    };
  })()`);
  assert(limit5State.hasLimitBanner && limit5State.bannerText.includes('5 / 5')
    && !limit5State.hasBrowseBtn && limit5State.inputDisabled && limit5State.savedCards === 5,
    `5/5 limit-reached state failed: ${JSON.stringify(limit5State)}`);
  await checkViewports('room-edit-limit5');
  await cdp.screenshot(path.join(outDir, 'after-room-edit-limit5-desktop.png'));
  pass('T03-LIMIT5', 'Edit page displays dedicated 5/5 limit notice with disabled/non-fake input');

  // Delete image #5 -> dropzone unlocks back to 4/5!
  await submitAndWaitLoad(`document.querySelectorAll('form[action*="/user/rooms/images/delete"]')[4].submit()`);
  await cdp.goto(`${baseUrl}/user/rooms/edit?id=${createdId}`);
  const unlockedCheck = await cdp.evalExpr(`({
    hasLimitBanner: !!document.querySelector('[data-tf-upload-limit="true"]'),
    existingAttr: document.querySelector('[data-tf-upload-zone]')?.getAttribute('data-existing-count'),
    browseVisible: !!document.querySelector('[data-tf-upload-browse]')
  })`);
  assert(!unlockedCheck.hasLimitBanner && unlockedCheck.existingAttr === '4' && unlockedCheck.browseVisible,
    `Limit unlock after delete failed: ${JSON.stringify(unlockedCheck)}`);
  pass('T03-DELETE-UNLOCK', 'Deleting 1 saved image unlocks dropzone (4 / 5) cleanly');

  // 4. Native Fallback (DataTransfer unavailable) & No-JS Fallback
  const { identifier: dtScriptId } = await cdp.send('Page.addScriptToEvaluateOnNewDocument', {
    source: 'window.DataTransfer = undefined;',
  });
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  await setFilesBySelector('#room-images-input', [f1, f3]);
  const fallbackCheck = await cdp.evalExpr(`(() => {
    const zone = document.querySelector('[data-tf-upload-zone]');
    const label = document.querySelector('[data-tf-upload-label]');
    const browse = document.querySelector('[data-tf-upload-browse]');
    const input = document.querySelector('#room-images-input');
    return {
      isNativeFallback: !!zone?.classList.contains('is-native-fallback'),
      isEnhanced: !!zone?.classList.contains('is-enhanced'),
      labelHasDrag: (label?.textContent || '').includes('kéo thả'),
      browseHidden: !browse || getComputedStyle(browse).display === 'none',
      inputVisible: !!input && input.getBoundingClientRect().width > 120,
      inputLen: input?.files.length,
      previewCount: document.querySelectorAll('[data-tf-upload-preview-item]').length,
      removeCount: document.querySelectorAll('.tf-upload-preview-card__remove').length
    };
  })()`);
  assert(fallbackCheck.isNativeFallback && !fallbackCheck.isEnhanced && !fallbackCheck.labelHasDrag
    && fallbackCheck.browseHidden && fallbackCheck.inputVisible
    && fallbackCheck.inputLen === 2 && fallbackCheck.previewCount === 2 && fallbackCheck.removeCount === 0,
    `Native fallback failed: ${JSON.stringify(fallbackCheck)}`);
  await cdp.screenshot(path.join(outDir, 'after-native-fallback-desktop.png'));
  await cdp.send('Page.removeScriptToEvaluateOnNewDocument', { identifier: dtScriptId });
  pass('T04-NATIVE-FALLBACK', 'Runtime fallback disables drag/remove cleanly and keeps preview synced with input.files');

  // No-JS fallback check + real multipart upload submit without JS
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: true });
  await cdp.goto(`${baseUrl}/user/rooms/create`);
  const noJsState = await cdp.evalExpr(`(() => {
    const zone = document.querySelector('[data-tf-upload-zone]');
    const browse = document.querySelector('[data-tf-upload-browse]');
    const input = document.querySelector('#room-images-input');
    return {
      hasEnhanced: !!zone?.classList.contains('is-enhanced'),
      browseHidden: !browse || getComputedStyle(browse).display === 'none',
      inputVisible: !!input && input.getBoundingClientRect().width > 120
    };
  })()`);
  assert(!noJsState.hasEnhanced && noJsState.browseHidden && noJsState.inputVisible,
    `No-JS fallback failed: ${JSON.stringify(noJsState)}`);
  await setFilesBySelector('#room-images-input', [f1]);
  const noJsTitle = 'QA015 Phong Khong JS Upload';
  await cdp.evalExpr(`(() => {
    document.querySelector('#room-title').value = ${JSON.stringify(noJsTitle)};
    const areaSelect = document.querySelector('#room-area');
    if (areaSelect.options.length > 1) areaSelect.selectedIndex = 1;
    document.querySelector('#room-description').value = 'Kiem thu tao tin va tai anh khi JavaScript bi tat hoan toan.';
    document.querySelector('#room-price').value = '2100000';
    document.querySelector('#room-area-m2').value = '22';
    document.querySelector('#room-address').value = '45 Ngo Si Lien, Lien Chieu';
    document.querySelector('#room-phone').value = '0905123456';
  })()`);
  await submitAndWaitLoad(`document.querySelector('form[data-tf-room-form="create"]').submit()`);
  const noJsRoomId = runSql(`SELECT id FROM rooms WHERE title = '${noJsTitle}' LIMIT 1`);
  const noJsImgs = Number(runSql(`SELECT COUNT(*) FROM room_images WHERE room_id = ${noJsRoomId}`));
  assert(noJsRoomId && noJsImgs === 1, `No-JS multipart upload failed: room=${noJsRoomId}, imgs=${noJsImgs}`);
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: false });
  pass('T04-NOJS-FALLBACK', `No-JS mode reveals native input and submits uploaded file cleanly (room #${noJsRoomId})`);

  // 5. Full Site Regression & Responsive Visual Sweep
  await cdp.goto(`${baseUrl}/user/rooms`);
  await checkViewports('my-rooms');
  await cdp.screenshot(path.join(outDir, 'after-my-rooms-desktop.png'));

  for (const userRoute of ['/user/account', '/user/profile', '/user/favorites']) {
    await cdp.goto(`${baseUrl}${userRoute}`);
    await checkViewports(userRoute);
  }
  await cdp.goto(`${baseUrl}/home`);
  await checkViewports('home-user');
  await cdp.goto(`${baseUrl}/rooms`);
  await checkViewports('rooms-user');

  // Login as admin and check all Admin views + Approve our QA015 room so detail page can show its 4 real photos!
  await loginAs('admin@example.test');
  for (const adminRoute of ['/admin/dashboard', '/admin/users', '/admin/rooms?status=ALL', '/admin/catalog/areas']) {
    await cdp.goto(`${baseUrl}${adminRoute}`);
    await checkViewports(adminRoute);
  }

  // Approve QA015 room via SQL for public detail showcase check & verify media loads cleanly
  runSql(`UPDATE rooms SET approval_status = 'APPROVED' WHERE id = ${createdId}`);
  await cdp.goto(`${baseUrl}/room?id=${createdId}`);
  await checkViewports('room-detail-photos');
  const detailLoaded = await cdp.evalExpr(`(async () => {
    const thumbs = document.querySelector('[data-tf-gallery-thumbs]');
    if (thumbs) thumbs.scrollIntoView({ behavior: 'instant', block: 'center' });
    await new Promise((r) => setTimeout(r, 200));
    const imgs = Array.from(document.querySelectorAll('.tf-pub-gallery img[data-tf-media-img]'));
    return {
      count: imgs.length,
      allOk: imgs.every((i) => i.complete && i.naturalWidth > 0)
    };
  })()`);
  assert(detailLoaded.count >= 5 && detailLoaded.allOk, `Public room detail images did not load cleanly: ${JSON.stringify(detailLoaded)}`);
  await cdp.screenshot(path.join(outDir, 'after-room-detail-photos.png'));
  pass('T05-RESPONSIVE-ALL', 'Public, User, and Admin routes passed 360/390/768/1024/1440px responsive overflow & image checks');

  assert(consoleErrors.length === 0, `Unexpected browser console errors: ${JSON.stringify(consoleErrors)}`);
  assert(pageErrors.length === 0, `Unexpected browser runtime exceptions: ${JSON.stringify(pageErrors)}`);
  pass('T05-CONSOLE-ZERO', 'Zero console errors and zero uncaught page errors');

  const filesOnDisk = fs.readdirSync(mediaRoot).filter((f) => /\.(jpg|png)$/i.test(f));
  assert(filesOnDisk.length === 5, `Expected 5 uploaded files remaining on media disk (4 from QA015 + 1 from No-JS), found ${filesOnDisk.length}`);
  pass('T05-MEDIA-DISK', `Verified ${filesOnDisk.length} uploaded image binaries in media root`);
} finally {
  await browser.close();
}
