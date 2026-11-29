import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { randomUUID } from 'node:crypto';

const { TF_BASE_URL: base, TF_DB_PORT: port, TF_MYSQL_BIN: mysql, TF_MEDIA_ROOT: media, TF_RUN_DIR: run } = process.env;
assert(base === 'http://127.0.0.1:18082/trofinder' && port === '13307' && mysql && run
  && path.dirname(media || '') === run && /^run-[0-9a-f]{8}$/.test(path.basename(run)), 'Run via the disposable QA harness');
const mode = process.argv[2];
assert(['integration', 'before-fixes'].includes(mode), 'Unknown suite');

function sql(statement) {
  return execFileSync(mysql, ['--no-defaults', '--protocol=TCP', '--host=127.0.0.1', '--port=13307',
    '--user=root', '--default-character-set=utf8mb4', '--skip-column-names', '--batch', 'trofinder'],
  { input: statement + '\n', encoding: 'utf8', timeout: 8000 }).replaceAll('\r\n', '\n').trim();
}

class Session {
  cookie = '';

  async request(route, body) {
    const headers = this.cookie ? { Cookie: this.cookie } : {};
    const response = await fetch(base + route, { method: body === undefined ? 'GET' : 'POST', headers, body,
      redirect: 'manual', signal: AbortSignal.timeout(12000) });
    for (const cookie of response.headers.getSetCookie()) {
      if (cookie.startsWith('JSESSIONID=')) this.cookie = cookie.split(';', 1)[0];
    }
    const bytes = Buffer.from(await response.arrayBuffer());
    return { status: response.status, headers: response.headers, body: bytes.toString('utf8'), bytes };
  }

  async post(route, fields, token) {
    const form = new URLSearchParams(fields);
    if (token) form.append('csrfToken', token);
    return this.request(route, form);
  }
}

const pass = (id, message) => console.log('PASS ' + id + ' ' + message);
const query = (route, params) => route + '?' + new URLSearchParams(params);
const page = (status, number) => query('/admin/rooms', { status, page: number });
const markers = (html, attribute) => Array.from(html.matchAll(new RegExp(attribute + '="([0-9]+)"', 'g')), m => m[1]);
const detail = id => query('/room', { id });
const image = id => query('/media', { id });
const search = params => query('/rooms', params);

function status(reply, expected, label) {
  assert.equal(reply.status, expected, label);
  return reply.body;
}

function redirect(reply, expected, label) {
  status(reply, 303, label);
  const actual = new URL(reply.headers.get('location'), base);
  assert.equal(actual.origin + actual.pathname, base + expected, label + ' redirect');
  return actual.searchParams;
}

function field(html, name) {
  const match = html.match(new RegExp('name="' + name + '"\\s+value="([^"]*)"'));
  assert(match, 'Missing form field ' + name);
  return match[1];
}

function form(html, action, idField, id) {
  const found = Array.from(html.matchAll(/<form\b[^>]*>([\s\S]*?)<\/form>/g), m => m[0])
    .find(candidate => candidate.includes('action="/trofinder' + action + '"')
      && (idField === undefined || candidate.includes('name="' + idField + '" value="' + id + '"')));
  assert(found, 'Missing form for ' + action);
  return found;
}

async function signIn(session, email, password, landing) {
  const html = status(await session.request('/login'), 200, 'Login form');
  redirect(await session.post('/login', { email, password }, field(html, 'csrfToken')), landing, 'Login');
}

function conflict(reply, link) {
  const html = status(reply, 409, 'Conflict');
  assert.equal(reply.headers.get('location'), null, '409 has no redirect');
  assert(html.includes('data-tf-error="409"') && html.includes('href="/trofinder' + link + '"')
    && !/<form\b|Exception|Stacktrace|jdbc:mariadb/i.test(html), '409 uses safe TroFinder template and a GET recovery link');
}

async function findings(admin, before) {
  const id = Number(sql("SELECT id FROM rooms WHERE title='QA012 Room 2'"));
  assert(id > 0, 'QA room missing');
  sql("UPDATE rooms SET created_at=DATE_SUB(CURRENT_DATE, INTERVAL 10 MONTH) WHERE id=" + id);
  const html = status(await admin.request(page('ALL', 2)), 200, 'Moderation page 2');
  assert(markers(html, 'data-tf-admin-page').includes('2'), 'Fixture must be on page 2');
  const rejectForm = form(html, '/admin/rooms/reject', 'id', id);
  const previous = field(rejectForm, 'contentRevision');
  const token = field(rejectForm, 'csrfToken');
  const stale = await admin.post('/admin/rooms/approve', { id, contentRevision: Number(previous) + 1 }, token);
  const reason = '<b>Lý do QA</b>' + 'đ'.repeat(500);
  const fields = { id, contentRevision: previous, reason, listStatus: 'ALL', listPage: '2' };
  const invalid = await admin.post('/admin/rooms/reject', fields, token);
  const rendered = status(invalid, 400, 'Reject validation');
  if (before) {
    status(stale, 409, 'Baseline stale approval');
    assert(!stale.body.includes('data-tf-error="409"'), 'Baseline expected the container error page');
    assert(markers(rendered, 'data-tf-admin-page').includes('1') && !rendered.includes('Lý do QA'),
      'Baseline expected a reset to page 1 with reason lost');
    console.log('BEFORE F02 stale approval returned HTTP 409 without data-tf-error="409"');
    console.log('BEFORE F03 invalid reject returned HTTP 400 on page 1; submitted reason lost');
    return;
  }
  conflict(stale, '/admin/rooms');
  const opened = rendered.match(/<details\b[^>]*\bopen\s*>[\s\S]*?<\/details>/g) || [];
  const pending = form(opened.join('\n'), '/admin/rooms/reject', 'id', id);
  assert(markers(rendered, 'data-tf-admin-page').includes('2') && field(pending, 'listStatus') === 'ALL'
    && field(pending, 'listPage') === '2' && field(pending, 'contentRevision') === previous
    && pending.includes('data-tf-field-error="reason"') && pending.includes('aria-describedby="reject-error-' + id + '"'),
  '400 keeps filter, page, original revision, open form and inline error');
  const escaped = pending.match(/&lt;b&gt;Lý do QA&lt;\/b&gt;(đ+)<\/textarea>/)?.[1];
  assert(escaped?.length === 500 - '<b>Lý do QA</b>'.length && !pending.includes('<b>Lý do QA</b>'),
    'Reason is escaped and bounded');
  status(await admin.post('/admin/rooms/reject', fields), 403, 'Reject still requires CSRF');
  const duplicate = new URLSearchParams({ ...fields, csrfToken: token });
  duplicate.append('listPage', '1');
  status(await admin.request('/admin/rooms/reject', duplicate), 400, 'Duplicate reject context');
  conflict(await admin.post('/admin/rooms/reject', { ...fields, contentRevision: Number(previous) + 1 }, token),
    '/admin/rooms');
  assert.equal(sql('SELECT CONCAT(approval_status,":",content_revision) FROM rooms WHERE id=' + id), 'PENDING:' + previous);
  pass('F02-ADMIN', 'Stale approve/reject retains HTTP 409 and TroFinder marker, with a GET recovery link');
  pass('F03-REJECT', 'HTTP 400 retains ALL page 2, escaped and bounded reason, submitted revision, CSRF and open inline form');
}

const admin = new Session();
await signIn(admin, 'admin@example.test', 'TroFinder-Demo-001!', '/admin/dashboard');
await findings(admin, mode === 'before-fixes');
if (mode === 'integration') await integration();

async function integration() {
  const guest = new Session();
  let owner = new Session();
  const other = new Session();
  const email = 'qa013-owner@example.test';
  const password = 'QA013-' + randomUUID();
  const updated = 'QA013-' + randomUUID();
  const profileName = 'QA013 Thành viên';
  const phone = '0900000313';
  const listing = 'QA013 Phòng tích hợp';
  const reason = 'Bổ sung ảnh mặt tiền';

  async function send(session, route, fields, from, idField, id) {
    const html = status(await session.request(from), 200, 'Open form page ' + from);
    const picked = form(html, route, idField, id);
    return session.post(route, fields, field(picked, 'csrfToken'));
  }

  const register = status(await owner.request('/register'), 200, 'Registration form');
  redirect(await owner.post('/register', { fullName: 'QA013 Người dùng', email, password, confirmation: password },
    field(register, 'csrfToken')), '/login', 'Registration');
  const ownerId = Number(sql("SELECT id FROM users WHERE email='qa013-owner@example.test' AND role='USER' AND status='ACTIVE'"));
  assert(ownerId > 0, 'Registered account exists in MariaDB');
  const loginCookie = owner.cookie;
  await signIn(owner, email, password, '/user/account');
  assert(owner.cookie && owner.cookie !== loginCookie, 'Login must rotate the session');
  const oldSession = new Session();
  oldSession.cookie = loginCookie;
  status(await oldSession.request('/user/profile'), 302, 'Pre-login session denied');
  redirect(await send(owner, '/user/profile', { fullName: profileName, phone, currentPassword: password,
    newPassword: updated, confirmation: updated }, '/user/profile'), '/user/profile', 'Profile and password change');
  assert.equal(sql('SELECT full_name FROM users WHERE id=' + ownerId), profileName);
  redirect(await send(owner, '/logout', {}, '/user/profile'), '/home', 'Logout');
  status(await owner.request('/user/profile'), 302, 'Logged-out session denied');
  const login = status(await owner.request('/login'), 200, 'Login again');
  status(await owner.post('/login', { email, password }, field(login, 'csrfToken')), 400, 'Previous password rejected');
  await signIn(owner, email, updated, '/user/account');
  await signIn(other, 'qa012-member-2@example.test', 'TroFinder-Demo-001!', '/user/account');
  status(await guest.request('/admin/rooms'), 302, 'Guest cannot enter Admin');
  for (const [route, code] of [['/admin/users', 403], ['/qa013-missing', 404]]) {
    assert(status(await owner.request(route), code, route).includes('data-tf-error="' + code + '"'));
  }
  assert(status(await admin.request('/admin/rooms/approve'), 405, 'GET approve forbidden')
    .includes('data-tf-error="405"'));
  pass('E01', 'Registration, session rotation, profile/password, logout and Guest/USER authorization');

  const catalogRoutes = ['/admin/catalog/areas', '/admin/catalog/amenities'];
  const catalogNames = ['QA013 Khu vực', 'QA013 Tiện nghi'];
  for (const [i, route] of catalogRoutes.entries()) {
    redirect(await send(admin, route + '/create', { name: catalogNames[i] }, route), route, 'Create catalog item');
  }
  const areaId = Number(sql("SELECT id FROM areas WHERE name='QA013 Khu vực'"));
  const amenityId = Number(sql("SELECT id FROM amenities WHERE name='QA013 Tiện nghi'"));
  assert(areaId > 0 && amenityId > 0);
  const originalFile = fs.readdirSync(media).find(file => file.endsWith('.png'));
  assert(originalFile, 'Missing synthetic QA PNG');
  const png = fs.readFileSync(path.join(media, originalFile));
  const roomFields = { title: listing, description: 'Phòng có ban công và tiện nghi QA', areaId,
    price: '2468000', areaM2: '27.5', address: 'Số 31 Đường kiểm thử', contactPhone: phone, amenityId };

  async function roomPost(fields, applicationUrl, files = 0, savedForm) {
    const html = savedForm || form(status(await owner.request(applicationUrl), 200, 'Open room form'),
      applicationUrl.split('?')[0]);
    const request = new FormData();
    for (const [name, value] of Object.entries(fields)) request.append(name, value);
    request.append('csrfToken', field(html, 'csrfToken'));
    for (let i = 1; i <= files; i++) request.append('images', new Blob([png], { type: 'image/png' }), 'qa-' + i + '.png');
    return owner.request(applicationUrl.split('?')[0], request);
  }

  redirect(await roomPost(roomFields, '/user/rooms/create', 3), '/user/rooms', 'Create room with three images');
  const id = Number(sql('SELECT MAX(id) FROM rooms WHERE owner_id=' + ownerId));
  const snapshot = () => sql('SELECT CONCAT_WS(":",approval_status,availability,content_revision,IFNULL(reject_reason,"")) FROM rooms WHERE id=' + id);
  const filesFor = room => sql('SELECT id, file_name FROM room_images WHERE room_id=' + room + ' ORDER BY sort_order,id')
    .split('\n').filter(Boolean).map(row => row.split('\t'));
  const files = filesFor(id);
  assert(id > 0 && files.length === 3 && files.every(([, basename]) => /^[0-9a-f-]{36}\.png$/.test(basename)));
  const publicSearch = search({ keyword: listing });
  const visibility = async (visible, checkMedia = true) => {
    assert.equal(markers(status(await guest.request(publicSearch), 200, 'Public search'), 'data-tf-room-id').includes(String(id)), visible);
    status(await guest.request(detail(id)), visible ? 200 : 404, 'Guest public Detail');
    status(await other.request(detail(id)), visible ? 200 : 404, 'Other USER public Detail');
    if (checkMedia) status(await guest.request(image(files[0][0])), visible ? 200 : 404, 'Guest Media');
  };

  async function moderation(action, revision, text, room = id) {
    const fields = { id: room };
    if (revision !== undefined) fields.contentRevision = revision;
    if (text !== undefined) fields.reason = text;
    return send(admin, '/admin/rooms/' + action, fields, page('ALL', 1), 'id', room);
  }

  assert.equal(snapshot(), 'PENDING:AVAILABLE:1:');
  await verifyDashboard(admin);
  await visibility(false);
  const preview = status(await admin.request(page('PENDING', 1)), 200, 'Admin pending preview');
  assert([listing, catalogNames[0], catalogNames[1], '27,5'].every(value => preview.includes(value)));
  for (const [imageId] of files) {
    assert(markers(preview, 'data-tf-admin-image').includes(imageId));
    const reply = await admin.request(image(imageId));
    assert.equal(reply.status, 200);
    assert.equal(reply.headers.get('content-type'), 'image/png');
    assert.equal(reply.headers.get('cache-control'), 'private, no-store');
    assert(reply.bytes.equals(png));
  }
  redirect(await moderation('approve', 1), '/admin/rooms', 'Approve room');
  await visibility(true);
  assert(markers(status(await guest.request('/home'), 200, 'Home'), 'data-tf-room-id').includes(String(id)));
  const publicDetail = status(await guest.request(detail(id)), 200, 'Public detail values');
  assert([listing, catalogNames[0], catalogNames[1], '2.468.000', '27,5']
    .every(v => publicDetail.includes(v)), 'Public Detail matches listing data');
  pass('E02', 'Multipart create, PENDING visibility, Admin album, approval and public content/Media');

  const allFilters = { keyword: 'QA013', areaId, minPrice: 2400000, maxPrice: 2500000, minArea: 27, maxArea: 28,
    amenityId, sort: 'price_asc', page: 1 };
  const searchResult = status(await other.request(search(allFilters)), 200, 'Combined search filters');
  assert.deepEqual(markers(searchResult, 'data-tf-room-id'), [String(id)]);
  assert(status(await guest.request(search({ ...allFilters, minPrice: 2480000 })), 200, 'Empty search')
    .includes('Không tìm thấy phòng trọ phù hợp'));
  await verifyPublicPagination(guest, id);
  for (const [session, full] of [[guest, false], [other, true], [admin, false]]) {
    const html = status(await session.request(detail(id)), 200, 'Public phone visibility');
    assert.equal(html.includes(phone), full);
    assert(html.includes('data-tf-contact-phone="' + (full ? 'full' : 'masked') + '"'));
  }
  const home = status(await other.request('/home'), 200, 'Favorite Home');
  const favorite = '/user/favorites/toggle';
  assert(form(home, favorite, 'roomId', id).includes('value="home"'));
  status(await other.post(favorite, { roomId: id, returnTo: 'home' }), 403, 'Favorite requires CSRF');
  redirect(await send(other, favorite, { roomId: id, returnTo: 'home' }, '/home', 'roomId', id), '/home', 'Save from Home');
  for (const route of ['/home', search(allFilters), detail(id), '/user/favorites']) {
    assert(formatSaved(status(await other.request(route), 200, 'Favorite consistency'), favorite, id));
  }
  redirect(await send(other, favorite, { roomId: id, returnTo: 'favorites' }, '/user/favorites', 'roomId', id),
    '/user/favorites', 'Unsave from Favorites');
  assert(!formatSaved(status(await other.request(detail(id)), 200, 'Favorite removed'), favorite, id));
  const preserved = redirect(await send(other, favorite, { roomId: id, returnTo: 'search', ...allFilters }, search(allFilters), 'roomId', id),
    '/rooms', 'Save from Search');
  for (const [key, value] of Object.entries(allFilters)) assert.equal(preserved.get(key), String(value), 'Preserved ' + key);
  pass('E03', 'Combined filters, sort/pagination/empty, role-based phone privacy, save/unsave, CSRF and 303 filters');

  const editRoute = query('/user/rooms/edit', { id });
  const outdated = form(status(await owner.request(editRoute), 200, 'Initial edit'), '/user/rooms/edit');
  redirect(await roomPost({ ...roomFields, id, contentRevision: 1, description: 'Đã cập nhật nội dung QA' }, editRoute),
    '/user/rooms', 'Edit approved room');
  assert.equal(snapshot(), 'PENDING:AVAILABLE:2:');
  await visibility(false);
  conflict(await roomPost({ ...roomFields, id, contentRevision: 1 }, editRoute, 0, outdated), '/user/rooms');
  pass('F02-USER', 'Stale owner edit retains HTTP 409 and the TroFinder page');
  conflict(await moderation('approve', 1), '/admin/rooms');
  const invalid = status(await moderation('reject', 2, '   '), 400, 'Invalid rejection');
  assert(invalid.includes('data-tf-field-error="reason"') && invalid.includes('aria-invalid="true"'));
  redirect(await moderation('reject', 2, reason), '/admin/rooms', 'Reject with reason');
  assert.equal(snapshot(), 'REJECTED:AVAILABLE:2:' + reason);
  const adminPage = status(await admin.request('/admin/rooms'), 200, 'Moderation token');
  conflict(await admin.post('/admin/rooms/reject', { id, contentRevision: 2, reason: '   ' },
    field(adminPage, 'csrfToken')), '/admin/rooms');
  assert(status(await owner.request('/user/rooms'), 200, 'Owner rejected list').includes(reason));
  await visibility(false);
  redirect(await roomPost({ ...roomFields, id, contentRevision: 2, description: 'Đã bổ sung mặt tiền' }, editRoute),
    '/user/rooms', 'Resubmit rejected room');
  redirect(await moderation('approve', 3), '/admin/rooms', 'Approve revised room');
  assert.equal(snapshot(), 'APPROVED:AVAILABLE:3:');
  await visibility(true);
  pass('E04', 'Edit resets approval, stale owner/Admin forms 409, invalid reject 400, rejection reason and reapproval');

  for (const availability of ['RENTED', 'AVAILABLE']) {
    redirect(await send(owner, '/user/rooms/availability', { id, availability }, '/user/rooms', 'id', id),
      '/user/rooms', 'Toggle availability');
    assert.equal(snapshot(), 'APPROVED:' + availability + ':3:');
    assert.equal(markers(status(await guest.request(publicSearch), 200, 'Default Search'), 'data-tf-room-id').includes(String(id)),
      availability === 'AVAILABLE');
    assert(markers(status(await guest.request(search({ keyword: listing, includeRented: 'true' })), 200, 'Include rented'),
      'data-tf-room-id').includes(String(id)));
    status(await guest.request(detail(id)), 200, 'Available/Rented Detail remains public');
  }
  pass('E05', 'RENTED excluded by default, includeRented and Detail preserved, AVAILABLE restored without revision change');

  await verifyDashboard(admin);
  const adminId = Number(sql("SELECT id FROM users WHERE email='admin@example.test'"));
  const userList = query('/admin/users', { keyword: email });
  const anyAdminList = query('/admin/users', { keyword: 'admin@example.test' });
  const fallbackToken = field(status(await admin.request(anyAdminList), 200, 'Admin user list'), 'csrfToken');
  status(await admin.post('/admin/users/lock', { id: adminId }, fallbackToken), 403, 'Cannot lock ADMIN');
  redirect(await send(admin, '/admin/users/lock', { id: ownerId }, userList, 'id', ownerId), '/admin/users', 'Lock owner');
  status(await owner.request('/user/rooms'), 302, 'Locked session revoked');
  await visibility(false);
  assert(status(await other.request('/user/favorites'), 200, 'Hidden Favorite').includes('data-tf-hidden-favorite="' + id + '"'));
  await verifyDashboard(admin);
  redirect(await send(admin, '/admin/users/unlock', { id: ownerId }, userList, 'id', ownerId), '/admin/users', 'Unlock owner');
  status(await owner.request('/user/rooms'), 302, 'Revoked session stays invalid after unlock');
  owner = new Session();
  await signIn(owner, email, updated, '/user/account');
  await visibility(true);
  assert(formatSaved(status(await other.request('/user/favorites'), 200, 'Favorite after unlock'), favorite, id));
  await verifyDashboard(admin);
  pass('E06', 'Lock hides public room, media and favorite, revokes old session; unlock requires new login; ADMIN protected');

  for (const [i, route] of catalogRoutes.entries()) {
    const itemId = [areaId, amenityId][i];
    const name = catalogNames[i] + ' Mới';
    redirect(await send(admin, route + '/update', { id: itemId, name }, route, 'id', itemId), route, 'Rename catalog item');
    assert(status(await send(admin, route + '/create', { name }, route), 409, 'Duplicate name')
      .includes('data-tf-field-error="name"'));
    assert(status(await send(admin, route + '/delete', { id: itemId }, route, 'id', itemId), 409, 'Referenced catalog')
      .includes('data-tf-field-error="id"'));
    for (const sameRoute of [search({}), '/user/rooms/create']) {
      const session = sameRoute.startsWith('/user') ? owner : guest;
      assert(status(await session.request(sameRoute), 200, 'Updated catalog').includes(name));
    }
  }
  assert(status(await guest.request('/home'), 200, 'Home catalog').includes(catalogNames[0] + ' Mới'));
  assert.equal(sql('SELECT area_id FROM rooms WHERE id=' + id), String(areaId));
  assert.equal(sql('SELECT amenity_id FROM room_amenities WHERE room_id=' + id), String(amenityId));
  assert.equal(snapshot(), 'APPROVED:AVAILABLE:3:');
  pass('E07', 'Catalog create/update propagated to A/B, duplicate/RESTRICT 409 and room references preserved');

  const secondTitle = 'QA013 Phòng để Admin xóa';
  redirect(await roomPost({ ...roomFields, title: secondTitle }, '/user/rooms/create', 3), '/user/rooms', 'Create second room');
  const secondId = Number(sql('SELECT MAX(id) FROM rooms WHERE owner_id=' + ownerId));
  assert(secondId > id);
  const secondFiles = filesFor(secondId);
  redirect(await moderation('approve', 1, undefined, secondId), '/admin/rooms', 'Approve second room');
  redirect(await send(other, favorite, { roomId: secondId, returnTo: 'detail' }, detail(secondId), 'roomId', secondId),
    '/room', 'Other User saves second room');
  const sentinel = path.join(run, 'not-a-media-file.txt');
  fs.writeFileSync(sentinel, 'QA013 outside media root');
  const preservedFile = path.join(media, originalFile);
  assert(files.every(([, name]) => fs.existsSync(path.join(media, name))));
  redirect(await send(owner, '/user/rooms/delete', { id }, '/user/rooms', 'id', id), '/user/rooms', 'Owner deletes room');
  assert(secondFiles.every(([, name]) => fs.existsSync(path.join(media, name))), 'Owner delete must leave second album');
  await verifyDashboard(admin);
  redirect(await moderation('delete', undefined, undefined, secondId), '/admin/rooms', 'Admin deletes second room');
  for (const [deleted, removedFiles] of [[id, files], [secondId, secondFiles]]) {
    for (const table of ['rooms', 'room_images', 'favorites', 'room_amenities']) {
      assert.equal(sql('SELECT COUNT(*) FROM ' + table + ' WHERE ' + (table === 'rooms' ? 'id' : 'room_id') + '=' + deleted), '0');
    }
    for (const [imageId, name] of removedFiles) {
      assert(!fs.existsSync(path.join(media, name)), 'Deleted room file should be cleaned up');
      status(await admin.request(image(imageId)), 404, 'Deleted Media 404');
    }
  }
  assert.equal(fs.readFileSync(sentinel, 'utf8'), 'QA013 outside media root');
  assert(fs.readFileSync(preservedFile).equals(png), 'Unrelated photo remains byte-for-byte');
  pass('E08', 'Owner/Admin deletion, DB cascades, post-commit file cleanup and unrelated files preserved');
  await verifyDashboard(admin);
  pass('E09', 'Seven KPIs, both ordered series and pending IDs match SQL after approval, lock, unlock and deletion');
}

function formatSaved(html, favorite, id) {
  return form(html, favorite, 'roomId', id).includes('aria-pressed="true"');
}

async function verifyPublicPagination(guest, sourceId) {
  // Create deterministic old rooms only in the disposable database for the two-page sort check.
  sql("INSERT INTO rooms (owner_id, area_id, title, description, price, area_m2, address, contact_phone, approval_status, availability, created_at) "
    + "SELECT owner_id, area_id, CONCAT('QA013 Pagination ', n), description, 1000000+n*1000, area_m2, address, contact_phone, "
    + "'APPROVED', 'AVAILABLE', DATE_SUB(CURRENT_DATE, INTERVAL 1 MONTH) FROM rooms "
    + 'CROSS JOIN (SELECT 1 AS n' + Array.from({ length: 10 }, (_, i) => ' UNION ALL SELECT ' + (i + 2)).join('')
    + ') fixture WHERE id=' + sourceId);
  const expected = sql("SELECT id FROM rooms WHERE title LIKE 'QA013 Pagination %' ORDER BY price DESC, id DESC").split('\n');
  assert.equal(expected.length, 11);
  for (const [index, bounds] of [[1, [0, 9]], [2, [9, 11]]]) {
    const html = status(await guest.request(search({ keyword: 'QA013 Pagination', sort: 'price_desc', page: index })), 200, 'Search page');
    assert.deepEqual(markers(html, 'data-tf-room-id'), expected.slice(...bounds));
  }
}

async function verifyDashboard(admin) {
  const html = status(await admin.request('/admin/dashboard'), 200, 'Dashboard');
  const queries = {
    userCount: "SELECT COUNT(*) FROM users WHERE role='USER'",
    activeUserCount: "SELECT COUNT(*) FROM users WHERE role='USER' AND status='ACTIVE'",
    lockedUserCount: "SELECT COUNT(*) FROM users WHERE role='USER' AND status='LOCKED'",
    pendingRoomCount: "SELECT COUNT(*) FROM rooms WHERE approval_status='PENDING'",
    approvedRoomCount: "SELECT COUNT(*) FROM rooms WHERE approval_status='APPROVED'",
    areaCount: 'SELECT COUNT(*) FROM areas',
    amenityCount: 'SELECT COUNT(*) FROM amenities',
  };
  const expectedKpis = sql(Object.values(queries).join(';\n')).split('\n');
  for (const [i, key] of Object.keys(queries).entries()) {
    assert.equal(html.match(new RegExp('data-tf-stat="' + key + '">\\s*([0-9]+)'))?.[1], expectedKpis[i], key);
  }
  const areaPairs = sql('SELECT a.name, (SELECT COUNT(*) FROM rooms r WHERE r.area_id=a.id) '
    + 'FROM areas a ORDER BY a.name,a.id').split('\n');
  const charts = kind => Array.from(html.matchAll(new RegExp('data-tf-stat-' + kind
    + '="([^"]+)"\\s+data-tf-stat-count="([0-9]+)"', 'g')), m => m[1] + '\t' + m[2]);
  assert.deepEqual(charts('area'), areaPairs);
  const months = sql("SELECT DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL n MONTH), '%Y-%m') AS label, "
    + " (SELECT COUNT(*) FROM rooms r WHERE DATE_FORMAT(r.created_at,'%Y-%m') = "
    + "DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL n MONTH),'%Y-%m')) AS total"
    + ' FROM (SELECT 5 AS n UNION ALL SELECT 4 UNION ALL SELECT 3 UNION ALL SELECT 2 UNION ALL SELECT 1 UNION ALL SELECT 0) months'
    + ' ORDER BY label').split('\n');
  assert.equal(months.length, 6);
  assert(months.some(row => row.endsWith('\t0')));
  assert.deepEqual(charts('month'), months);
  const pending = sql("SELECT id FROM rooms WHERE approval_status='PENDING' ORDER BY created_at DESC,id DESC LIMIT 5").split('\n');
  assert.deepEqual(markers(html, 'data-tf-pending-room'), pending);
}
