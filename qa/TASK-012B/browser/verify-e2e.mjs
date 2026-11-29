import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { launchChrome } from './cdp.mjs';

const baseUrl = process.env.TF_BASE_URL;
const runDir = process.env.TF_RUN_DIR;
const outDir = process.env.TF_OUT_DIR;
const mysqlBin = process.env.TF_MYSQL_BIN;
const dbPort = process.env.TF_DB_PORT || '13307';
const chromePath = process.env.TF_CHROME_PATH;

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
let allowExpectedHttpErrors = false;
let lastDocStatus = 0;

cdp.listeners.push((msg) => {
  if (msg.method === 'Network.responseReceived' && msg.params.type === 'Document') {
    lastDocStatus = msg.params.response?.status || 0;
  } else if (msg.method === 'Runtime.exceptionThrown') {
    pageErrors.push(msg.params.exceptionDetails?.text || 'Runtime exception');
  } else if (msg.method === 'Console.messageAdded' && msg.params.message?.level === 'error') {
    const txt = msg.params.message.text || '';
    const isExpected = allowExpectedHttpErrors && (txt.includes('400') || txt.includes('409'));
    if (!isExpected) {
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
  const hasLogout = await cdp.evalExpr(`!!document.querySelector('form[action*="/logout"]')`);
  if (hasLogout) {
    await submitAndWaitLoad(`document.querySelector('form[action*="/logout"]').submit()`);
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

async function checkViewportOverflow(routeLabel, vpWidth, vpHeight = 900) {
  await cdp.setViewport(vpWidth, vpHeight);
  const m = await cdp.evalExpr(`({ w: window.innerWidth, sw: document.documentElement.scrollWidth })`);
  assert(m.sw <= m.w, `Horizontal overflow at ${routeLabel} @ ${vpWidth}px: scrollWidth=${m.sw} > innerWidth=${m.w}`);
}

async function clickPoint(x, y) {
  await cdp.send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y });
  await cdp.send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 });
  await cdp.send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 });
  await cdp.sleep(150);
}

async function realClick(selector) {
  await cdp.evalExpr(`(() => {
    const el = document.querySelector(${JSON.stringify(selector)});
    if (el) el.scrollIntoView({ behavior: 'instant', block: 'center', inline: 'nearest' });
  })()`);
  await cdp.sleep(80);
  const box = await cdp.evalExpr(`(() => {
    const el = document.querySelector(${JSON.stringify(selector)});
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2, w: r.width, h: r.height };
  })()`);
  assert(box && box.w > 0 && box.h > 0, `Clickable element not visible: ${selector}`);
  await clickPoint(box.x, box.y);
}

try {
  await cdp.setViewport(1440, 900);

  // 1. Admin Login -> Dashboard
  await cdp.goto(`${baseUrl}/user/account`);
  await loginAs('admin@example.test');
  const dashInfo = await cdp.evalExpr(`({
    url: location.pathname,
    page: document.body.getAttribute('data-tf-page'),
    role: document.body.getAttribute('data-tf-role'),
    view: document.body.getAttribute('data-tf-admin-view'),
    hasAriaCurrent: !!document.querySelector('#tf-workspace-sidebar a[aria-current="page"]'),
    sidebarText: document.getElementById('tf-workspace-sidebar')?.innerText || '',
    mainText: document.getElementById('main-content')?.innerText || '',
    kpis: Object.fromEntries(Array.from(document.querySelectorAll('[data-tf-stat]')).map(e => [e.getAttribute('data-tf-stat'), Number(e.textContent.trim())])),
    areas: Array.from(document.querySelectorAll('[data-tf-stat-area]')).map(e => [e.getAttribute('data-tf-stat-area'), Number(e.getAttribute('data-tf-stat-count'))]),
    months: Array.from(document.querySelectorAll('[data-tf-stat-month]')).map(e => [e.getAttribute('data-tf-stat-month'), Number(e.getAttribute('data-tf-stat-count'))]),
    pendingIds: Array.from(document.querySelectorAll('[data-tf-pending-room]')).map(e => e.getAttribute('data-tf-pending-room')),
  })`);

  assert(dashInfo.url.endsWith('/admin/dashboard'), `Expected /admin/dashboard, got ${dashInfo.url}`);
  assert(dashInfo.page === 'account' && dashInfo.role === 'ADMIN' && dashInfo.view === 'dashboard' && dashInfo.hasAriaCurrent,
    'Admin layout markers mismatch');
  assert(dashInfo.mainText.includes('Thành viên') && dashInfo.mainText.includes('không bao gồm Quản trị viên'),
    'Dashboard must explicitly note USER-only account KPIs');

  const sqlUserCount = Number(runSql("SELECT COUNT(*) FROM users WHERE role='USER'"));
  const sqlPendingCount = Number(runSql("SELECT COUNT(*) FROM rooms WHERE approval_status='PENDING'"));
  const sqlApprovedCount = Number(runSql("SELECT COUNT(*) FROM rooms WHERE approval_status='APPROVED'"));
  assert(dashInfo.kpis.userCount === sqlUserCount
    && dashInfo.kpis.pendingRoomCount === sqlPendingCount
    && dashInfo.kpis.approvedRoomCount === sqlApprovedCount,
    `Dashboard KPIs mismatch SQL: ${JSON.stringify(dashInfo.kpis)}`);
  assert(dashInfo.areas.some(([, c]) => c === 0) && dashInfo.months.length === 6 && dashInfo.months.some(([, c]) => c === 0),
    'Charts must preserve zero-count areas and all 6 months with zero-fill');
  assert(dashInfo.pendingIds.length <= 5 && dashInfo.pendingIds.length > 0, 'Pending queue count invalid');

  await cdp.screenshot(path.join(outDir, 'after-dashboard-desktop.png'));
  await cdp.setViewport(390, 844);
  await cdp.screenshot(path.join(outDir, 'after-dashboard-mobile.png'));
  await cdp.setViewport(1440, 900);
  pass('E2E-C01', 'Admin login, Dashboard real KPIs, zero-filled charts, pending queue, and desktop/mobile screenshots');

  // 2. Responsive & Keyboard Sidebar Check across viewports (360..1440)
  for (const vp of [360, 390, 768, 1024, 1280, 1440]) {
    await checkViewportOverflow('/admin/dashboard', vp);
  }
  await cdp.setViewport(390, 844);
  await cdp.evalExpr(`document.querySelector('[data-tf-sidebar-toggle]').click()`);
  await cdp.sleep(200);
  const drawerOpen = await cdp.evalExpr(`document.getElementById('tf-workspace-sidebar').classList.contains('is-open')`);
  assert(drawerOpen, 'Mobile sidebar drawer did not open');
  await cdp.dispatchKey('Escape', 'Escape', 0, 27);
  await cdp.sleep(200);
  const drawerClosed = await cdp.evalExpr(`({
    open: document.getElementById('tf-workspace-sidebar').classList.contains('is-open'),
    focusedToggle: document.activeElement === document.querySelector('[data-tf-sidebar-toggle]')
  })`);
  assert(!drawerClosed.open && drawerClosed.focusedToggle, 'Mobile sidebar drawer Escape/focus restore failed');
  await cdp.setViewport(1440, 900);
  pass('E2E-C02', 'Dashboard responsive 360..1440px and mobile sidebar keyboard/Escape accessibility');

  // 3. User Management: search, filter, pagination, ADMIN guard, lock/unlock
  await cdp.goto(`${baseUrl}/admin/users`);
  const usersPage1 = await cdp.evalExpr(`({
    rows: Array.from(document.querySelectorAll('[data-tf-admin-user]')).map(r => r.getAttribute('data-tf-admin-user')),
    page: document.querySelector('[data-tf-admin-page]').getAttribute('data-tf-admin-page'),
    total: Number(document.querySelector('[data-tf-admin-total]').getAttribute('data-tf-admin-total')),
    tableText: document.querySelector('table')?.innerText || '',
  })`);
  assert(usersPage1.rows.length === 10 && usersPage1.page === '1' && usersPage1.total >= 17,
    `Users page 1 unexpected: ${JSON.stringify(usersPage1)}`);
  assert(!/\b(USER|ADMIN|ACTIVE|LOCKED)\b/.test(usersPage1.tableText),
    'Raw English enum text leaked into Users table');
  assert(/[0-9]{2}\/[0-9]{2}\/[0-9]{4}/.test(usersPage1.tableText), 'Vietnamese date format dd/MM/yyyy missing');
  await cdp.screenshot(path.join(outDir, 'after-users-desktop.png'));

  for (const vp of [360, 390, 768, 1024, 1280, 1440]) {
    await checkViewportOverflow('/admin/users', vp);
  }
  await cdp.setViewport(390, 844);
  await cdp.screenshot(path.join(outDir, 'after-users-mobile.png'));
  await cdp.setViewport(1440, 900);

  // Check pagination -> page 2
  await cdp.goto(`${baseUrl}/admin/users?page=2`);
  const page2Count = await cdp.evalExpr(`document.querySelectorAll('[data-tf-admin-user]').length`);
  assert(page2Count >= 7, `Expected >=7 rows on users page 2, got ${page2Count}`);

  // Check ADMIN lock button hidden on admin@example.test
  await cdp.goto(`${baseUrl}/admin/users?keyword=admin@example.test&status=ALL`);
  const adminHasLockBtn = await cdp.evalExpr(`!!document.querySelector('form[action*="/admin/users/lock"]')`);
  assert(!adminHasLockBtn, 'ADMIN row must NOT render Lock button');

  // Lock & Unlock member-12 with confirmation dialog + Escape test
  await cdp.goto(`${baseUrl}/admin/users?keyword=qa012-member-12@example.test&status=ALL`);
  await cdp.evalExpr(`document.querySelector('[data-tf-admin-user] summary').click()`);
  await cdp.sleep(100);
  await cdp.dispatchKey('Escape', 'Escape', 0, 27);
  await cdp.sleep(100);
  const lockEscClosed = await cdp.evalExpr(`!document.querySelector('[data-tf-admin-user] details').open`);
  assert(lockEscClosed, 'Lock confirmation disclosure did not close on Escape');

  await cdp.evalExpr(`document.querySelector('[data-tf-admin-user] summary').click()`);
  await cdp.sleep(80);
  const warnText = await cdp.evalExpr(`document.querySelector('[data-tf-admin-user] .tf-confirm-disclosure__text').innerText`);
  assert(warnText.includes('Tài khoản sẽ không thể tiếp tục truy cập các chức năng thành viên khi hệ thống kiểm tra yêu cầu tiếp theo.')
    && !warnText.includes('đăng xuất ngay lập tức'),
  `Lock confirmation wording mismatch: ${warnText}`);
  await submitAndWaitLoad(`document.querySelector('[data-tf-admin-user] form[action*="/admin/users/lock"] button[type="submit"]').click()`);
  const lockSql = runSql("SELECT status FROM users WHERE email='qa012-member-12@example.test'");
  assert(lockSql === 'LOCKED' && await cdp.evalExpr(`document.body.innerText.includes('Đã khóa tài khoản.')`),
    'Lock action failed');

  await cdp.goto(`${baseUrl}/admin/users?keyword=qa012-member-12@example.test&status=LOCKED`);
  await submitAndWaitLoad(`document.querySelector('[data-tf-admin-user] form[action*="/admin/users/unlock"] button[type="submit"]').click()`);
  assert(runSql("SELECT status FROM users WHERE email='qa012-member-12@example.test'") === 'ACTIVE', 'Unlock failed');
  pass('E2E-C03', 'Users search, filter, pagination, Vietnamese labels, ADMIN guard, lock confirmation & unlock');

  // 4. Room Moderation: cards, cover, badges, preview album, Lightbox, approve, reject + 400 + 409, delete
  await cdp.goto(`${baseUrl}/admin/rooms?status=PENDING`);
  const roomsCheck = await cdp.evalExpr(`({
    roomCount: document.querySelectorAll('[data-tf-admin-room]').length,
    bodyText: document.getElementById('main-content').innerText,
    hasHiddenRevision: document.querySelectorAll('[data-tf-admin-room] input[name="contentRevision"]').length > 0,
    firstCoverLoaded: (() => {
      const img = document.querySelector('[data-tf-admin-room] .tf-admin-room-thumb img');
      return img ? (img.complete && img.naturalWidth > 0) : false;
    })()
  })`);
  assert(roomsCheck.roomCount >= 5 && roomsCheck.hasHiddenRevision && roomsCheck.firstCoverLoaded,
    `Pending rooms view check failed: ${JSON.stringify(roomsCheck)}`);
  assert(!roomsCheck.bodyText.includes('Phiên bản') && !/\b(PENDING|APPROVED|REJECTED|AVAILABLE|RENTED)\b/.test(roomsCheck.bodyText),
    'Internal jargon or raw enum leaked on /admin/rooms');
  assert(roomsCheck.bodyText.includes('Kiểm duyệt:') && roomsCheck.bodyText.includes('Tình trạng phòng:'),
    'Moderation and Availability badges must be clearly separated');
  await cdp.screenshot(path.join(outDir, 'after-rooms-desktop.png'));

  for (const vp of [360, 390, 768, 1024, 1280, 1440]) {
    await checkViewportOverflow('/admin/rooms', vp);
  }
  await cdp.setViewport(1440, 900);

  // Expand Preview on QA012 Room 7 (2 photos) & QA012 Room 6 (1 photo)
  const room7Id = runSql("SELECT id FROM rooms WHERE title='QA012 Room 7'");
  const room6Id = runSql("SELECT id FROM rooms WHERE title='QA012 Room 6'");
  await cdp.evalExpr(`(() => { const el = document.querySelector('#room-${room7Id}'); el.scrollIntoView({ block: 'center' }); el.querySelector('[data-tf-admin-preview] summary').click(); })()`);
  await cdp.evalExpr(`Promise.all(Array.from(document.querySelectorAll('#room-${room7Id} [data-tf-admin-image] img')).map(img => img.complete ? Promise.resolve() : new Promise(r => { img.addEventListener('load', r, { once: true }); img.addEventListener('error', r, { once: true }); setTimeout(r, 3000); })))`);
  await cdp.sleep(200);
  const albumInfo = await cdp.evalExpr(`(() => {
    const imgs = Array.from(document.querySelectorAll('#room-${room7Id} [data-tf-admin-image] img'));
    return {
      count: imgs.length,
      loaded: imgs.every(i => i.complete && i.naturalWidth > 0),
      hasAmenities: document.querySelector('#room-${room7Id}').innerText.includes('QA012 Amenity in use'),
      hasDesc: document.querySelector('#room-${room7Id}').innerText.includes('Mô tả phòng kiểm thử <QA>')
    };
  })()`);
  assert(albumInfo.count === 2 && albumInfo.loaded && albumInfo.hasAmenities && albumInfo.hasDesc,
    `Room 7 album preview failed: ${JSON.stringify(albumInfo)}`);
  await cdp.evalExpr(`window.scrollTo(0, 0)`);
  await cdp.sleep(100);
  await cdp.screenshot(path.join(outDir, 'after-rooms-preview-desktop.png'));

  // Expand QA012 Room 6 (single image) as well for 1-photo Lightbox regression
  await cdp.evalExpr(`(() => { const el = document.querySelector('#room-${room6Id}'); el.scrollIntoView({ block: 'center' }); el.querySelector('[data-tf-admin-preview] summary').click(); })()`);
  await cdp.evalExpr(`Promise.all(Array.from(document.querySelectorAll('#room-${room6Id} [data-tf-admin-image] img')).map(img => img.complete ? Promise.resolve() : new Promise(r => { img.addEventListener('load', r, { once: true }); img.addEventListener('error', r, { once: true }); setTimeout(r, 3000); })))`);
  await cdp.sleep(150);

  // F01 Regression 1 (Desktop, multi-image album): real mouse & keyboard inside non-inert Lightbox
  await realClick(`#room-${room7Id} [data-tf-lightbox-trigger]`);
  const lbMultiOpen = await cdp.evalExpr(`(() => {
    const lb = document.getElementById('tf-admin-lightbox');
    const ws = document.querySelector('.tf-workspace');
    const skip = document.querySelector('.tf-skip-link');
    const closeBtn = lb.querySelector('[data-tf-lightbox-close]');
    const img = lb.querySelector('[data-tf-lightbox-img]');
    return {
      open: !lb.hidden,
      parentIsBody: lb.parentElement === document.body,
      noInertAncestor: !lb.closest('[inert]'),
      noAriaHiddenAncestor: !lb.closest('[aria-hidden="true"]'),
      bgInert: ws.inert === true && ws.getAttribute('aria-hidden') === 'true' && skip.inert === true,
      activeInsideModal: lb.contains(document.activeElement),
      activeIsCloseBtn: document.activeElement === closeBtn,
      counter: lb.querySelector('[data-tf-lightbox-counter]').textContent.trim(),
      imgLoaded: img.complete && img.naturalWidth > 0,
    };
  })()`);
  assert(lbMultiOpen.open && lbMultiOpen.parentIsBody && lbMultiOpen.noInertAncestor
    && lbMultiOpen.noAriaHiddenAncestor && lbMultiOpen.bgInert
    && lbMultiOpen.activeInsideModal && lbMultiOpen.activeIsCloseBtn
    && lbMultiOpen.counter === 'Ảnh 1 / 2' && lbMultiOpen.imgLoaded,
  `F01 Lightbox open state failed: ${JSON.stringify(lbMultiOpen)}`);

  // Tab & Shift+Tab circular loop inside multi-image modal
  await cdp.dispatchKey('Tab', 'Tab', 8, 9); // Shift+Tab from first (close) -> last (rawLink)
  assert(await cdp.evalExpr(`(() => { const lb = document.getElementById('tf-admin-lightbox'); return lb.contains(document.activeElement) && document.activeElement === lb.querySelector('[data-tf-lightbox-raw]'); })()`),
    'F01 Shift+Tab from Close must wrap to Mở ảnh gốc');
  await cdp.dispatchKey('Tab', 'Tab', 0, 9); // Tab from last -> wraps back to first (closeBtn)
  assert(await cdp.evalExpr(`document.activeElement === document.querySelector('[data-tf-lightbox-close]')`),
    'F01 Tab from last element must wrap back to Close button');
  await cdp.dispatchKey('Tab', 'Tab', 0, 9); // close -> prevBtn
  assert(await cdp.evalExpr(`document.activeElement === document.querySelector('[data-tf-lightbox-prev]')`),
    'F01 Tab from Close must advance to Ảnh trước button');
  await cdp.dispatchKey('Tab', 'Tab', 0, 9); // prevBtn -> nextBtn
  assert(await cdp.evalExpr(`document.activeElement === document.querySelector('[data-tf-lightbox-next]')`),
    'F01 Tab from Ảnh trước must advance to Ảnh sau button');

  // Real CDP mouse clicks on Next, Prev, Close
  await realClick('[data-tf-lightbox-next]');
  assert(await cdp.evalExpr(`document.querySelector('[data-tf-lightbox-counter]').textContent.trim() === 'Ảnh 2 / 2'`),
    'F01 real mouse click on Ảnh sau failed');
  await cdp.screenshot(path.join(outDir, 'after-rooms-lightbox-desktop.png'), false);

  await realClick('[data-tf-lightbox-prev]');
  assert(await cdp.evalExpr(`document.querySelector('[data-tf-lightbox-counter]').textContent.trim() === 'Ảnh 1 / 2'`),
    'F01 real mouse click on Ảnh trước failed');

  await realClick('[data-tf-lightbox-close]');
  const lbClosedByClick = await cdp.evalExpr(`({
    hidden: document.getElementById('tf-admin-lightbox').hidden,
    inert: document.querySelector('.tf-workspace').inert,
    restoredFocus: document.activeElement === document.querySelector('#room-${room7Id} [data-tf-lightbox-trigger]')
  })`);
  assert(lbClosedByClick.hidden && !lbClosedByClick.inert && lbClosedByClick.restoredFocus,
    `F01 real mouse click Close/focus restore failed: ${JSON.stringify(lbClosedByClick)}`);

  // Real mouse click on backdrop + Escape check
  await realClick(`#room-${room7Id} [data-tf-lightbox-trigger]`);
  await clickPoint(12, 12);
  assert(await cdp.evalExpr(`document.getElementById('tf-admin-lightbox').hidden && !document.querySelector('.tf-workspace').inert && document.activeElement === document.querySelector('#room-${room7Id} [data-tf-lightbox-trigger]')`),
    'F01 backdrop click failed to close modal or restore focus');

  await realClick(`#room-${room7Id} [data-tf-lightbox-trigger]`);
  await cdp.dispatchKey('ArrowRight', 'ArrowRight', 0, 39);
  assert(await cdp.evalExpr(`document.querySelector('[data-tf-lightbox-counter]').textContent.trim() === 'Ảnh 2 / 2'`),
    'Lightbox ArrowRight failed');
  await cdp.dispatchKey('Escape', 'Escape', 0, 27);
  await cdp.sleep(100);
  assert(await cdp.evalExpr(`document.getElementById('tf-admin-lightbox').hidden && document.activeElement === document.querySelector('#room-${room7Id} [data-tf-lightbox-trigger]')`),
    'F01 Escape failed to close modal or restore focus');

  // F01 Regression 2 (Desktop, single-image album QA012 Room 6)
  await realClick(`#room-${room6Id} [data-tf-lightbox-trigger]`);
  const lbSingleOpen = await cdp.evalExpr(`(() => {
    const lb = document.getElementById('tf-admin-lightbox');
    return {
      open: !lb.hidden,
      noInertAncestor: !lb.closest('[inert]'),
      counter: lb.querySelector('[data-tf-lightbox-counter]').textContent.trim(),
      prevDisabled: lb.querySelector('[data-tf-lightbox-prev]').disabled,
      nextDisabled: lb.querySelector('[data-tf-lightbox-next]').disabled,
      activeIsClose: document.activeElement === lb.querySelector('[data-tf-lightbox-close]'),
    };
  })()`);
  assert(lbSingleOpen.open && lbSingleOpen.noInertAncestor && lbSingleOpen.counter === 'Ảnh 1 / 1'
    && lbSingleOpen.prevDisabled && lbSingleOpen.nextDisabled && lbSingleOpen.activeIsClose,
  `F01 single-image Lightbox open failed: ${JSON.stringify(lbSingleOpen)}`);
  await cdp.dispatchKey('Tab', 'Tab', 0, 9);
  assert(await cdp.evalExpr(`document.activeElement === document.querySelector('[data-tf-lightbox-raw]')`),
    'F01 single-image Tab must skip disabled nav and focus Mở ảnh gốc');
  await cdp.dispatchKey('Tab', 'Tab', 0, 9);
  assert(await cdp.evalExpr(`document.activeElement === document.querySelector('[data-tf-lightbox-close]')`),
    'F01 single-image Tab wrap back to Close failed');
  await cdp.dispatchKey('Escape', 'Escape', 0, 27);
  await cdp.sleep(100);
  assert(await cdp.evalExpr(`document.getElementById('tf-admin-lightbox').hidden && document.activeElement === document.querySelector('#room-${room6Id} [data-tf-lightbox-trigger]')`),
    'F01 single-image focus restore failed');

  // F01 Regression 3 (Mobile 390x844 Lightbox interaction)
  await cdp.setViewport(390, 844);
  await realClick(`#room-${room7Id} [data-tf-lightbox-trigger]`);
  const lbMobileState = await cdp.evalExpr(`(() => {
    const lb = document.getElementById('tf-admin-lightbox');
    return {
      open: !lb.hidden,
      noInertAncestor: !lb.closest('[inert]'),
      noOverflow: document.documentElement.scrollWidth <= window.innerWidth,
      activeIsClose: document.activeElement === lb.querySelector('[data-tf-lightbox-close]'),
    };
  })()`);
  assert(lbMobileState.open && lbMobileState.noInertAncestor && lbMobileState.noOverflow && lbMobileState.activeIsClose,
    `F01 mobile Lightbox failed: ${JSON.stringify(lbMobileState)}`);
  await realClick('[data-tf-lightbox-next]');
  assert(await cdp.evalExpr(`document.querySelector('[data-tf-lightbox-counter]').textContent.trim() === 'Ảnh 2 / 2'`),
    'F01 mobile Next click failed');
  await cdp.screenshot(path.join(outDir, 'after-rooms-lightbox-mobile.png'), false);
  await cdp.dispatchKey('Tab', 'Tab', 8, 9);
  assert(await cdp.evalExpr(`document.getElementById('tf-admin-lightbox').contains(document.activeElement)`),
    'F01 mobile Shift+Tab escaped modal');
  await realClick('[data-tf-lightbox-close]');
  assert(await cdp.evalExpr(`document.getElementById('tf-admin-lightbox').hidden && document.activeElement === document.querySelector('#room-${room7Id} [data-tf-lightbox-trigger]')`),
    'F01 mobile Close/focus restore failed');
  await cdp.setViewport(1440, 900);

  // Approve QA012 Room 7 -> verify APPROVED
  await submitAndWaitLoad(`document.querySelector('#room-${room7Id} form[action*="/admin/rooms/approve"] button').click()`);
  assert(runSql(`SELECT approval_status FROM rooms WHERE id=${room7Id}`) === 'APPROVED', 'Approve Room 7 failed');

  // Open Reject form on QA012 Room 6 -> test blank 400 validation, screenshot, then valid reject
  await cdp.evalExpr(`document.querySelector('#room-${room6Id} form[action*="/admin/rooms/reject"]').closest('details').querySelector('summary').click()`);
  await cdp.evalExpr(`window.scrollTo(0, 0)`);
  await cdp.sleep(150);
  await cdp.screenshot(path.join(outDir, 'after-rooms-reject-desktop.png'));

  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`document.querySelector('#room-${room6Id} form[action*="/admin/rooms/reject"] button[type="submit"]').click()`);
  allowExpectedHttpErrors = false;
  assert(await cdp.evalExpr(`!!document.querySelector('[data-tf-field-error="reason"]')`), 'Blank reject reason must display server error');
  assert(lastDocStatus === 400, 'Reject validation must preserve HTTP 400');
  assert(await cdp.evalExpr(`!!document.querySelector('#room-${room6Id} details[open] form[action*="/admin/rooms/reject"] [data-tf-field-error="reason"]')`),
    'F03 must reopen the original reject form and show the error inline');

  const rejectReason = 'Ảnh cần bổ sung góc nhìn ban công';
  await cdp.evalExpr(`(() => {
    const det = document.querySelector('#room-${room6Id} form[action*="/admin/rooms/reject"]').closest('details');
    det.open = true;
    const ta = det.querySelector('textarea[name="reason"]');
    ta.value = ${JSON.stringify(rejectReason)};
    ta.dispatchEvent(new Event('input', { bubbles: true }));
  })()`);
  await cdp.sleep(100);
  const counterText = await cdp.evalExpr(`document.querySelector('#room-${room6Id} [data-tf-char-count]').textContent`);
  const expectedCount = Array.from(rejectReason).length;
  assert(counterText.startsWith(`${expectedCount} / 500`), `Reject char counter mismatch: ${counterText}`);
  await submitAndWaitLoad(`document.querySelector('#room-${room6Id} form[action*="/admin/rooms/reject"] button[type="submit"]').click()`);
  assert(runSql(`SELECT approval_status FROM rooms WHERE id=${room6Id}`) === 'REJECTED', 'Reject Room 6 failed');

  // Stale contentRevision -> HTTP 409 (never auto-retry; verify DB unchanged)
  const room5Id = runSql("SELECT id FROM rooms WHERE title='QA012 Room 5'");
  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('#room-${room5Id} form[action*="/admin/rooms/approve"]');
    f.querySelector('input[name="contentRevision"]').value = '99';
    f.submit();
  })()`);
  allowExpectedHttpErrors = false;
  assert(lastDocStatus === 409, `Expected HTTP 409 for stale contentRevision, got ${lastDocStatus}`);
  assert(runSql(`SELECT approval_status FROM rooms WHERE id=${room5Id}`) === 'PENDING', 'Stale 409 must not mutate room status');
  const hasStyled409 = await cdp.evalExpr(`document.body.getAttribute('data-tf-error') === '409'`);
  assert(hasStyled409, 'F02 must render the TroFinder 409 marker');

  // Delete confirmation naming room & permanent warning -> delete QA012 Room 5
  await cdp.goto(`${baseUrl}/admin/rooms?status=PENDING`);
  await cdp.evalExpr(`document.querySelector('#room-${room5Id} form[action*="/admin/rooms/delete"]').closest('details').querySelector('summary').click()`);
  const delWarn = await cdp.evalExpr(`document.querySelector('#room-${room5Id} form[action*="/admin/rooms/delete"]').closest('.tf-confirm-disclosure__panel').innerText`);
  assert(delWarn.includes('QA012 Room 5') && delWarn.includes('Xóa vĩnh viễn'), 'Delete warning must include room title & permanent note');
  await submitAndWaitLoad(`document.querySelector('#room-${room5Id} form[action*="/admin/rooms/delete"] button[type="submit"]').click()`);
  assert(Number(runSql(`SELECT COUNT(*) FROM rooms WHERE id=${room5Id}`)) === 0, 'Room 5 was not deleted');
  pass('E2E-C04', 'Room moderation: tabs, preview album, Lightbox A11y, approve, reject 400+valid, stale 409, permanent delete');

  // 5. Public & User reflections after Admin actions
  await cdp.goto(`${baseUrl}/rooms?keyword=QA012+Room+7`);
  assert(await cdp.evalExpr(`document.body.innerText.includes('QA012 Room 7')`), 'Approved Room 7 must appear on Public Search');
  await cdp.goto(`${baseUrl}/room?id=${room7Id}`);
  assert(await cdp.evalExpr(`document.querySelectorAll('img[src*="/media?id="]').length >= 2`), 'Public Room detail must show Room 7 images');
  // Verify Module A public gallery lightbox remains unaffected
  const pubHasGalleryTrigger = await cdp.evalExpr(`!!document.querySelector('[data-tf-gallery-open]')`);
  if (pubHasGalleryTrigger) {
    await realClick('[data-tf-gallery-open]');
    const pubLbOpen = await cdp.evalExpr(`(() => {
      const lb = document.getElementById('tf-gallery-lightbox');
      return !!lb && !lb.hidden;
    })()`);
    assert(pubLbOpen, 'Module A public room gallery lightbox must still open');
    await cdp.dispatchKey('Escape', 'Escape', 0, 27);
    await cdp.sleep(100);
  }

  await cdp.goto(`${baseUrl}/admin/dashboard`);
  await loginAs('an@example.test');
  await cdp.goto(`${baseUrl}/user/rooms`);
  const ownerViewText = await cdp.evalExpr(`document.body.innerText`);
  assert(ownerViewText.includes('QA012 Room 7') && ownerViewText.includes('Ảnh cần bổ sung góc nhìn ban công'),
    'User /user/rooms must reflect Admin approve & reject');
  pass('E2E-C05', 'Public Search/Detail & User /user/rooms accurately reflect Admin moderation without regression');

  // 6. Catalog Areas & Amenities CRUD + duplicate 409 + FK RESTRICT 409
  await cdp.goto(`${baseUrl}/user/account`);
  await loginAs('admin@example.test');
  await cdp.goto(`${baseUrl}/admin/catalog/areas`);
  await cdp.screenshot(path.join(outDir, 'after-catalog-areas-desktop.png'));
  for (const vp of [360, 390, 768, 1024, 1280, 1440]) {
    await checkViewportOverflow('/admin/catalog/areas', vp);
  }
  await cdp.setViewport(1440, 900);

  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('form[action*="/admin/catalog/areas/create"]');
    f.querySelector('input[name="name"]').value = 'Hòa Vang QA';
    f.submit();
  })()`);
  assert(runSql("SELECT COUNT(*) FROM areas WHERE name='Hòa Vang QA'") === '1', 'Area create failed');

  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('form[action*="/admin/catalog/areas/create"]');
    f.querySelector('input[name="name"]').value = 'hòa vang qa';
    f.submit();
  })()`);
  allowExpectedHttpErrors = false;
  assert(await cdp.evalExpr(`!!document.querySelector('[data-tf-field-error="name"]')`), 'Duplicate Area 409 error missing');

  const newAreaId = runSql("SELECT id FROM areas WHERE name='Hòa Vang QA'");
  await submitAndWaitLoad(`(() => {
    const row = document.querySelector('[data-tf-catalog-item="${newAreaId}"] form[action*="/update"]');
    row.querySelector('input[name="name"]').value = 'Hòa Vang QA Đã Sửa';
    row.submit();
  })()`);
  assert(runSql(`SELECT name FROM areas WHERE id=${newAreaId}`) === 'Hòa Vang QA Đã Sửa', 'Area update failed');

  await submitAndWaitLoad(`document.querySelector('[data-tf-catalog-item="${newAreaId}"] form[action*="/delete"] button').click()`);
  assert(runSql(`SELECT COUNT(*) FROM areas WHERE id=${newAreaId}`) === '0', 'Unused Area delete failed');

  const usedAreaId = runSql("SELECT id FROM areas WHERE name='QA012 Area in use'");
  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`document.querySelector('[data-tf-catalog-item="${usedAreaId}"] form[action*="/delete"] button').click()`);
  allowExpectedHttpErrors = false;
  assert(await cdp.evalExpr(`!!document.querySelector('[data-tf-field-error="id"]')`), 'Area FK RESTRICT 409 error missing');

  await cdp.goto(`${baseUrl}/admin/catalog/amenities`);
  await cdp.screenshot(path.join(outDir, 'after-catalog-amenities-desktop.png'));
  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('form[action*="/admin/catalog/amenities/create"]');
    f.querySelector('input[name="name"]').value = 'Máy nước nóng QA';
    f.submit();
  })()`);
  const newAmenId = runSql("SELECT id FROM amenities WHERE name='Máy nước nóng QA'");
  assert(Number(newAmenId) > 0, 'Amenity create failed');
  await submitAndWaitLoad(`document.querySelector('[data-tf-catalog-item="${newAmenId}"] form[action*="/delete"] button').click()`);
  const usedAmenId = runSql("SELECT id FROM amenities WHERE name='QA012 Amenity in use'");
  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`document.querySelector('[data-tf-catalog-item="${usedAmenId}"] form[action*="/delete"] button').click()`);
  allowExpectedHttpErrors = false;
  assert(await cdp.evalExpr(`!!document.querySelector('[data-tf-field-error="id"]')`), 'Amenity FK RESTRICT 409 error missing');
  pass('E2E-C06', 'Catalog Areas & Amenities CRUD, duplicate 409, FK RESTRICT 409 and zero overflow');

  // 7. No-JS Progressive Enhancement Check (direct /media?id=... link & reject POST without JS)
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: true });
  await cdp.goto(`${baseUrl}/admin/rooms?status=APPROVED`);
  const mediaHref = await cdp.evalExpr(`null`).catch(() => null); // Runtime.evaluate works even when page JS disabled! Wait: test DOM without Runtime? Actually Runtime.evaluate still runs if Page JS disabled in CDP? Let's test!
  // Re-verify: in CDP, Runtime.evaluate bypasses setScriptExecutionDisabled, OR native navigation verifies!
  const imgHrefNoJs = await cdp.evalExpr(`(() => {
    const det = document.querySelector('#room-${room7Id} [data-tf-admin-preview]');
    det.setAttribute('open', '');
    return document.querySelector('#room-${room7Id} a[data-tf-admin-image]')?.getAttribute('href') || '';
  })()`);
  assert(imgHrefNoJs.includes('/media?id='), `No-JS image link missing: ${imgHrefNoJs}`);
  await cdp.goto(`http://127.0.0.1:18082${imgHrefNoJs}`);
  const imgRendered = await cdp.evalExpr(`document.querySelector('img')?.naturalWidth > 0`);
  assert(imgRendered, 'Direct /media?id=... link did not display real image when JS disabled');

  const room4Id = runSql("SELECT id FROM rooms WHERE title='QA012 Room 4'");
  await cdp.goto(`${baseUrl}/admin/rooms?status=PENDING`);
  allowExpectedHttpErrors = true;
  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('#room-${room4Id} form[action*="/admin/rooms/reject"]');
    f.closest('details').open = true;
    f.querySelector('textarea[name="reason"]').value = '   ';
    f.querySelector('button[type="submit"]').click();
  })()`);
  allowExpectedHttpErrors = false;
  assert(lastDocStatus === 400 && await cdp.evalExpr(`(() => {
    const f = document.querySelector('#room-${room4Id} details[open] form[action*="/admin/rooms/reject"]');
    return !!f && f.querySelector('textarea[name="reason"]').value === '   ' && !!f.querySelector('[data-tf-field-error="reason"]');
  })()`), 'F03 must preserve the textarea value and inline error without JS');
  await submitAndWaitLoad(`(() => {
    const f = document.querySelector('#room-${room4Id} form[action*="/admin/rooms/reject"]');
    f.closest('details').setAttribute('open', '');
    f.querySelector('textarea[name="reason"]').value = 'Từ chối thành công khi tắt JavaScript';
    f.querySelector('button[type="submit"]').click();
  })()`);
  assert(runSql(`SELECT approval_status FROM rooms WHERE id=${room4Id}`) === 'REJECTED', 'No-JS Reject POST failed');
  await cdp.send('Emulation.setScriptExecutionDisabled', { value: false });
  pass('E2E-C07', 'No-JS progressive enhancement: gallery opens direct /media?id=... and reject POST works natively');

  assert(pageErrors.length === 0, `Runtime JS errors: ${pageErrors.join(' | ')}`);
  assert(consoleErrors.length === 0, `Console errors: ${consoleErrors.join(' | ')}`);
  console.log('ALL_TASK012B_E2E_PASS');
} finally {
  await browser.close();
}
