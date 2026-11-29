import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFileSync, readdirSync } from 'node:fs';
import path from 'node:path';
import { randomUUID } from 'node:crypto';

const { TF_BASE_URL: base, TF_DB_PORT: port, TF_MYSQL_BIN: mysql, TF_MEDIA_ROOT: media, TF_RUN_DIR: run } = process.env;
assert(base === 'http://127.0.0.1:18082/trofinder' && port === '13307' && mysql && run
  && path.dirname(media || '') === run && /^run-[0-9a-f]{8}$/.test(path.basename(run)),
  'Use the disposable delivery harness');

function sql(statement) {
  return execFileSync(mysql, ['--no-defaults', '--protocol=TCP', '--host=127.0.0.1', '--port=13307',
    '--user=root', '--default-character-set=utf8mb4', '--skip-column-names', '--batch', 'trofinder'],
  { input: statement + '\n', encoding: 'utf8', timeout: 8000 }).replaceAll('\r\n', '\n').trim();
}

class BrowserSession {
  cookie = '';

  async request(route, form) {
    const response = await fetch(base + route, {
      method: form === undefined ? 'GET' : 'POST',
      headers: this.cookie ? { Cookie: this.cookie } : {},
      body: form,
      redirect: 'manual',
      signal: AbortSignal.timeout(12000),
    });
    for (const cookie of response.headers.getSetCookie()) {
      if (cookie.startsWith('JSESSIONID=')) this.cookie = cookie.split(';', 1)[0];
    }
    const bytes = Buffer.from(await response.arrayBuffer());
    return { status: response.status, headers: response.headers, body: bytes.toString('utf8'), bytes };
  }

  async page(route) {
    const reply = await this.request(route);
    assert.equal(reply.status, 200, route);
    return reply.body;
  }

  async send(route, params, source) {
    return this.request(route, new URLSearchParams({ ...params, csrfToken: csrf(source) }));
  }

  async login(email, password, location) {
    redirect(await this.send('/login', { email, password }, await this.page('/login')), location);
  }
}

function csrf(html) {
  const token = html.match(/name="csrfToken"\s+value="([A-Za-z0-9_-]{43})"/)?.[1];
  assert(token, 'Expected a CSRF token');
  return token;
}

function redirect(reply, location) {
  assert.equal(reply.status, 303, 'PRG redirect to ' + location);
  const target = new URL(reply.headers.get('location'), base);
  assert.equal(target.origin + target.pathname, base + location);
}

const pass = (id, message) => console.log('PASS ' + id + ' ' + message);
const idMarker = (id, page) => page.includes('data-tf-room-id="' + id + '"');
const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/aOcAAAAASUVORK5CYII=', 'base64');
const guest = new BrowserSession();
const user = new BrowserSession();
const admin = new BrowserSession();
const email = 'rc1-owner@example.test';
const password = 'RC1-' + randomUUID();
const seedPassword = 'TroFinder-Demo-001!';

assert.equal(sql('SELECT COUNT(*) FROM room_images'), '0', 'Packaged seed must have no image metadata');
assert.equal(readdirSync(media).length, 0, 'Disposable media root must start empty');
assert((await guest.page('/')).includes('TroFinder') && !guest.cookie, 'Guest Home must be usable without a session');
assert.equal((await guest.request('/admin/dashboard')).status, 302);
redirect(await user.send('/register', { fullName: 'Người dùng RC1', email, password,
  confirmation: password }, await user.page('/register')), '/login');
await user.login(email, password, '/user/account');
assert((await user.page('/user/profile')).includes('Người dùng RC1'));
assert.equal((await user.request('/admin/dashboard')).status, 403);
await admin.login('admin@example.test', seedPassword, '/admin/dashboard');
assert((await admin.page('/admin/dashboard')).includes('data-tf-stat="pendingRoomCount"'));
pass('RC-02', 'Guest Home, registration, USER profile/403, and seeded ADMIN dashboard');

const areaId = sql('SELECT MIN(id) FROM areas');
const amenityId = sql('SELECT MIN(id) FROM amenities');
const title = 'Phòng trọ kiểm thử RC1';
const search = '/rooms?' + new URLSearchParams({ keyword: title, areaId, amenityId, minPrice: 2000000, maxPrice: 2400000 });
const roomForm = new FormData();
for (const [key, value] of Object.entries({ csrfToken: csrf(await user.page('/user/rooms/create')),
  title, description: 'Mô tả kiểm thử bàn giao có tiếng Việt.', areaId, amenityId, price: '2200000',
  areaM2: '26.5', address: 'Số 23 Đường kiểm thử', contactPhone: '0900000616' })) roomForm.append(key, value);
roomForm.append('images', new Blob([png], { type: 'image/png' }), 'fixture-rc1.png');
redirect(await user.request('/user/rooms/create', roomForm), '/user/rooms');
const id = Number(sql("SELECT id FROM rooms WHERE title='Phòng trọ kiểm thử RC1' AND approval_status='PENDING'"));
assert(id > 0);
const [imageId, filename] = sql('SELECT id,file_name FROM room_images WHERE room_id=' + id).split('\t');
assert(/^[0-9a-f-]{36}\.png$/.test(filename) && readFileSync(path.join(media, filename)).equals(png));
const image = '/media?id=' + imageId;
const detail = '/room?id=' + id;
assert.equal((await guest.request(detail)).status, 404);
assert.equal((await guest.request(image)).status, 404);
assert.equal((await admin.request(image)).status, 200);
assert(!idMarker(id, await guest.page(search)), 'PENDING room excluded from public Search');
pass('RC-03', 'USER multipart upload, linked amenity/image, PENDING, and pre-approval media visibility');

const moderator = await admin.page('/admin/rooms?status=PENDING');
assert(moderator.includes('data-tf-admin-room="' + id + '"') && moderator.includes('data-tf-admin-image="' + imageId + '"'));
redirect(await admin.send('/admin/rooms/approve', { id, contentRevision: 1 }, moderator), '/admin/rooms');
assert.equal(sql('SELECT approval_status FROM rooms WHERE id=' + id), 'APPROVED');
assert(idMarker(id, await guest.page('/home')) && idMarker(id, await guest.page(search)));
const publicDetail = await guest.page(detail);
assert(publicDetail.includes('data-tf-detail-id="' + id + '"') && publicDetail.includes('data-tf-contact-phone="masked"')
  && !publicDetail.includes('0900000616') && publicDetail.includes('26,5'));
pass('RC-04', 'ADMIN approval and combined public Search, Home, Detail and masked phone');

const fullDetail = await user.page(detail);
assert(fullDetail.includes('0900000616') && fullDetail.includes('data-tf-contact-phone="full"'));
const toggle = '/user/favorites/toggle';
const noToken = await user.request(toggle, new URLSearchParams({ roomId: id, returnTo: 'detail' }));
assert.equal(noToken.status, 403);
const favorite = await user.send(toggle, { roomId: id, returnTo: 'detail' }, fullDetail);
redirect(favorite, '/room');
assert.equal(new URL(favorite.headers.get('location'), base).searchParams.get('id'), String(id));
assert(idMarker(id, await user.page('/user/favorites')) && (await user.page(detail)).includes('aria-pressed="true"'));
pass('RC-05', 'Favorite POST + CSRF + 303 and saved state in Detail and User list');

const publicImage = await guest.request(image);
assert.equal(publicImage.status, 200);
assert.equal(publicImage.headers.get('content-type'), 'image/png');
assert.equal(publicImage.headers.get('cache-control'), 'private, no-store');
assert.equal(publicImage.headers.get('x-content-type-options'), 'nosniff');
assert(publicImage.bytes.equals(png));
pass('RC-06', 'Public MediaServlet served the uploaded PNG byte-for-byte from the isolated media root');
