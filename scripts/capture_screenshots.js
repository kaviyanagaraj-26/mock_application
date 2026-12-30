const { spawn } = require('child_process');
const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');

const outDir = process.argv[2] || path.join(__dirname, '..', 'docs', 'screenshots');
const baseUrl = process.argv[3] || 'http://localhost:8080/';
fs.mkdirSync(outDir, { recursive: true });

const chromeCandidates = [
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
];
const chromeExe = chromeCandidates.find((p) => fs.existsSync(p));
if (!chromeExe) throw new Error('Chrome/Edge not found');

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  const port = 9350 + Math.floor(Math.random() * 300);
  const profile = path.join(os.tmpdir(), 'chariva-shots-' + process.pid);
  const proc = spawn(chromeExe, [
    '--headless=new',
    '--remote-debugging-port=' + port,
    '--user-data-dir=' + profile,
    '--no-first-run',
    '--no-default-browser-check',
    '--window-size=430,940',
    '--hide-scrollbars',
    baseUrl,
  ], { stdio: 'ignore' });

  const hashes = [];
  try {
    let target = null;
    for (let i = 0; i < 80 && !target; i++) {
      await sleep(300);
      try {
        target = (await (await fetch('http://127.0.0.1:' + port + '/json/list')).json()).find((t) => t.type === 'page');
      } catch (_) {}
    }
    if (!target) throw new Error('Chrome CDP target not found');

    const ws = new WebSocket(target.webSocketDebuggerUrl);
    await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });

    let seq = 0;
    const pending = new Map();
    ws.onmessage = (ev) => {
      const msg = JSON.parse(ev.data);
      if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg.result); pending.delete(msg.id); }
    };
    const send = (method, params = {}) => new Promise((resolve) => {
      const id = ++seq; pending.set(id, resolve);
      ws.send(JSON.stringify({ id, method, params }));
    });
    const evalJs = async (expr) => (await send('Runtime.evaluate', { expression: expr, returnByValue: true })).result?.value;

    await send('Page.enable');
    await send('Runtime.enable');
    await send('Emulation.setDeviceMetricsOverride', { width: 420, height: 900, deviceScaleFactor: 2, mobile: true });

    const shot = async (name, mustContain) => {
      await sleep(1200);
      const bodyText = await evalJs("document.body.textContent || ''");
      if (mustContain && bodyText) {
        for (const m of mustContain) {
          if (!bodyText.includes(m)) console.log('WARNING: expected text missing on ' + name + ': ' + m);
        }
      }
      const semText = await evalJs("Array.from(document.querySelectorAll('flt-semantics')).map(e=>e.textContent||'').filter(Boolean).slice(0, 14).join(' | ').slice(0, 300)");
      const r = await send('Page.captureScreenshot', { format: 'png' });
      const buf = Buffer.from(r.data, 'base64');
      const hash = crypto.createHash('sha256').update(buf).digest('hex');
      fs.writeFileSync(path.join(outDir, name), buf);
      hashes.push({ name, size: buf.length, sha256: hash.slice(0, 12), preview: semText });
      console.log(`Saved ${name} (${buf.length} bytes, sha ${hash.slice(0, 10)})`);
    };

    const tapAt = async (x, y) => {
      await send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 });
      await sleep(60);
      await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 });
    };

    const clickSmallest = async (matcherJs, label) => {
      for (let i = 0; i < 10; i++) {
        const r = await evalJs(`(() => {
          const els = Array.from(document.querySelectorAll('flt-semantics'));
          const matches = els.filter(e => { const b = e.getBoundingClientRect(); return b.width > 4 && b.height > 4 && (${matcherJs}); });
          matches.sort((a, b) => { const ra = a.getBoundingClientRect(), rb = b.getBoundingClientRect(); return (ra.width * ra.height) - (rb.width * rb.height); });
          const el = matches[0];
          if (!el) return null;
          const b = el.getBoundingClientRect();
          return { x: b.left + b.width / 2, y: b.top + b.height / 2 };
        })()`);
        if (r) {
          console.log('Tapping ' + label + ' at ' + Math.round(r.x) + ',' + Math.round(r.y));
          await tapAt(r.x, r.y);
          await sleep(2200);
          return true;
        }
        await sleep(600);
      }
      console.log('Not found: ' + label);
      return false;
    };

    const back = async () => {
      await evalJs('window.history.back()');
      await sleep(2500);
    };

    await sleep(9000);
    await evalJs("document.querySelector('flt-semantics-placeholder')?.click()");
    await sleep(800);
    await shot('01_welcome.png', ['CHARIVA', 'Continue as Guest']);

    await clickSmallest("e.textContent.trim() === 'Continue as Guest'", 'Continue as Guest');
    await shot('02_home_dashboard.png', ['CHARIVA', 'Discover 39 legendary characters']);

    await clickSmallest("e.textContent.startsWith('Mulan') && e.textContent.includes('Chinese')", 'Mulan card');
    await shot('03_character_detail.png');

    await back();
    await clickSmallest("e.textContent.trim() === 'Culture Quiz'", 'Culture Quiz');
    await shot('04_quiz.png');

    await back();
    await clickSmallest("e.textContent.trim() === 'Saved collection'", 'Saved collection');
    await shot('05_saved_collection.png');

    await back();
    await clickSmallest("e.textContent.trim() === 'Settings'", 'Settings');
    await shot('06_settings.png');

    await back();
    await clickSmallest("e.textContent.trim() === 'Dashboard'", 'Dashboard');
    await send('Emulation.setDeviceMetricsOverride', { width: 1366, height: 900, deviceScaleFactor: 1, mobile: false });
    await sleep(2500);
    const homeOk = await evalJs("(document.body.textContent||'').includes('Discover 39 legendary characters')");
    if (!homeOk) { await clickSmallest("e.textContent.trim() === 'Dashboard'", 'Dashboard retry'); await sleep(1500); }
    await shot('07_desktop_dashboard.png', ['CHARIVA', 'Discover 39 legendary characters']);

    fs.writeFileSync(path.join(outDir, 'manifest.json'), JSON.stringify(hashes, null, 2));
    const uniqueHashes = new Set(hashes.map((h) => h.sha256));
    console.log('Summary: ' + hashes.length + ' screenshots, ' + uniqueHashes.size + ' unique images');
    ws.close();
  } finally {
    proc.kill();
  }
}

main().catch((e) => { console.error(e); process.exit(1); });
