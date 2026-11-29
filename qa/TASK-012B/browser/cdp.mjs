import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

export class CdpClient {
  constructor(ws) {
    this.ws = ws;
    this.id = 0;
    this.pending = new Map();
    this.listeners = [];
    ws.addEventListener('message', (ev) => {
      const msg = JSON.parse(ev.data);
      if (msg.id) {
        const entry = this.pending.get(msg.id);
        if (entry) {
          this.pending.delete(msg.id);
          if (msg.error) entry.reject(new Error(`${entry.method}: ${msg.error.message}`));
          else entry.resolve(msg.result);
        }
      } else {
        for (const fn of this.listeners) fn(msg);
      }
    });
  }

  send(method, params = {}) {
    const id = ++this.id;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject, method });
      this.ws.send(JSON.stringify({ id, method, params }));
    });
  }

  waitForEvent(method, predicate = () => true, timeoutMs = 12000) {
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.listeners = this.listeners.filter((f) => f !== handler);
        reject(new Error(`Timeout waiting for ${method}`));
      }, timeoutMs);
      const handler = (msg) => {
        if (msg.method === method && predicate(msg.params)) {
          clearTimeout(timer);
          this.listeners = this.listeners.filter((f) => f !== handler);
          resolve(msg.params);
        }
      };
      this.listeners.push(handler);
    });
  }

  async goto(url) {
    const loadPromise = this.waitForEvent('Page.loadEventFired');
    await this.send('Page.navigate', { url });
    await loadPromise;
    await this.sleep(150);
  }

  async evalExpr(expression) {
    const res = await this.send('Runtime.evaluate', {
      expression,
      returnByValue: true,
      awaitPromise: true,
    });
    if (res.exceptionDetails) {
      throw new Error(res.exceptionDetails.text || JSON.stringify(res.exceptionDetails));
    }
    return res.result ? res.result.value : undefined;
  }

  async dispatchKey(key, code = key, modifiers = 0, windowsVirtualKeyCode = 0) {
    const base = { key, code, modifiers, windowsVirtualKeyCode };
    await this.send('Input.dispatchKeyEvent', { ...base, type: 'rawKeyDown' });
    await this.send('Input.dispatchKeyEvent', { ...base, type: 'keyUp' });
    await this.sleep(60);
  }

  async setViewport(width, height) {
    await this.send('Emulation.setDeviceMetricsOverride', {
      width,
      height,
      deviceScaleFactor: 1,
      mobile: width < 768,
    });
    await this.sleep(100);
  }

  async screenshot(filePath, fullPage = true) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
    const params = { format: 'png', captureBeyondViewport: Boolean(fullPage) };
    if (fullPage) {
      const metrics = await this.send('Page.getLayoutMetrics');
      const h = Math.ceil(metrics.cssContentSize?.height || metrics.contentSize.height);
      const w = Math.ceil(metrics.cssContentSize?.width || metrics.contentSize.width);
      params.clip = { x: 0, y: 0, width: w, height: h, scale: 1 };
    }
    const { data } = await this.send('Page.captureScreenshot', params);
    fs.writeFileSync(filePath, Buffer.from(data, 'base64'));
  }

  sleep(ms) {
    return new Promise((r) => setTimeout(r, ms));
  }
}

export async function launchChrome(runDir, chromePath) {
  const userDataDir = path.join(runDir, 'chrome-profile-' + Date.now());
  fs.mkdirSync(userDataDir, { recursive: true });
  const args = [
    '--headless=new',
    '--disable-gpu',
    '--no-first-run',
    '--no-default-browser-check',
    '--remote-debugging-port=19222',
    '--window-size=1440,900',
    `--user-data-dir=${userDataDir}`,
    'about:blank',
  ];
  const proc = spawn(chromePath, args, { stdio: ['ignore', 'pipe', 'pipe'] });
  let targets = null;
  for (let i = 0; i < 60; i++) {
    try {
      const res = await fetch('http://127.0.0.1:19222/json/list');
      if (res.ok) {
        const list = await res.json();
        const page = list.find((t) => t.type === 'page' && t.webSocketDebuggerUrl);
        if (page) {
          targets = page;
          break;
        }
      }
    } catch {}
    await new Promise((r) => setTimeout(r, 200));
  }
  if (!targets) {
    proc.kill();
    throw new Error('Failed to connect to headless Chrome CDP on port 19222');
  }
  const ws = new WebSocket(targets.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve, { once: true });
    ws.addEventListener('error', reject, { once: true });
  });
  const client = new CdpClient(ws);
  await client.send('Page.enable');
  await client.send('Runtime.enable');
  await client.send('DOM.enable');
  await client.send('Network.enable');
  return {
    client,
    async close() {
      try { ws.close(); } catch {}
      try { proc.kill(); } catch {}
    },
  };
}
