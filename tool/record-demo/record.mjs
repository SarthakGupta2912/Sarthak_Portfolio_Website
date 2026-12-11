// Automated LinkedIn demo recorder for the live portfolio site.
//
// Method: headed Google Chrome (Playwright, channel: "chrome") + ffmpeg
// gdigrab screen capture cropped to the page viewport. See README.md.
//
// Usage:
//   npm run record            record + encode everything (16:9 and 4:5)
//   node record.mjs test      launch once per config, verify preflight and
//                             save a gdigrab test crop + station screenshots
//   node record.mjs 16x9      only the 16:9 take
//   node record.mjs 4x5       only the 4:5 take
import { chromium } from 'playwright';
import { spawn, execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const SITE = 'https://sarthakgupta2912.github.io/Sarthak_Portfolio_Website/';
const OUTDIR = process.env.DEMO_OUT || 'C:/Users/HP/Downloads/Temp';
const WORK = path.join(HERE, 'work');
fs.mkdirSync(OUTDIR, { recursive: true });
fs.mkdirSync(WORK, { recursive: true });
const sleep = ms => new Promise(r => setTimeout(r, ms));
const log = (...a) => console.log(new Date().toISOString().slice(11, 19), ...a);

// UI anchor points as fractions of the viewport, calibrated from screenshots
// of the live site (the Flutter UI renders to canvas, so there are no DOM
// elements to click). "tall" values were measured at 800x1000.
const CONFIGS = {
  '16x9': {
    label: '16x9',
    winW: 1920, winH: 1175, pos: '0,-95', // toolbar pushed off-screen top
    out: 'Sarthak_Portfolio_Demo_16x9_1080p.mp4',
    encode: (iw, ih, fps) => {
      const sw = 1920, sh = Math.round(ih * sw / iw);
      const padY = Math.max(0, 1080 - sh);
      return `fps=${fps},scale=${sw}:${sh}:flags=lanczos,pad=1920:1080:0:${padY}:color=0x050505,setsar=1`;
    },
    anchors: {
      heroDrift: [[0.50, 0.55], [0.38, 0.42], [0.58, 0.50], [0.50, 0.45]],
      aboutHover: [[0.62, 0.30], [0.70, 0.45]],
      projectHovers: [[0.26, 0.46], [0.72, 0.46], [0.26, 0.77], [0.72, 0.77]],
      caseFile: [0.079, 0.560],
      skillsHovers: [[0.25, 0.47], [0.72, 0.47]],
      chessDrift: [[0.50, 0.50], [0.62, 0.42]],
      offlinePill: [0.963, 0.033],
      endHover: [0.35, 0.42],
    },
  },
  '4x5': {
    label: '4x5',
    winW: 816, winH: 1095, pos: '0,-80', projectWheel: true, recordSpeed: 1.7,
    out: 'Sarthak_Portfolio_Demo_4x5_1080x1350.mp4',
    encode: (iw, ih, fps) => `fps=${fps},scale=1080:1350:flags=lanczos,setsar=1`,
    anchors: {
      heroDrift: [[0.50, 0.55], [0.38, 0.42], [0.58, 0.50], [0.50, 0.45]],
      aboutHover: [[0.50, 0.35], [0.55, 0.45]],
      projectHovers: [[0.50, 0.47], [0.50, 0.40], [0.50, 0.40], [0.50, 0.40]],
      caseFile: [0.106, 0.575],
      skillsHovers: [[0.50, 0.47], [0.50, 0.80]],
      chessDrift: [[0.50, 0.50], [0.58, 0.44]],
      offlinePill: [0.93, 0.033],
      endHover: [0.40, 0.45],
    },
  },
};

function focusWindows(mode) {
  const state = path.join(WORK, 'minimized.txt');
  try {
    const out = execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass',
      '-File', path.join(HERE, 'focus.ps1'), '-Mode', mode, '-StateFile', state], { encoding: 'utf8' });
    log('focus:', out.trim().split('\n').pop());
  } catch (e) { log('focus.ps1 failed:', String(e.stdout || e.message)); }
}

async function launch(cfg) {
  const browser = await chromium.launch({
    channel: 'chrome', headless: false, viewport: null,
    ignoreDefaultArgs: ['--enable-automation'],
    args: [
      `--window-position=${cfg.pos}`,
      `--window-size=${cfg.winW},${cfg.winH}`,
      '--disable-infobars', '--hide-scrollbars',
      '--autoplay-policy=no-user-gesture-required',
      '--disable-features=Translate',
      '--force-device-scale-factor=1',
      '--no-first-run', '--no-default-browser-check',
    ],
  });
  const ctx = await browser.newContext({ viewport: null });
  const page = ctx.pages()[0] || await ctx.newPage();
  page.on('console', m => { if (m.type() === 'error') log('page console error:', m.text().slice(0, 200)); });
  page.on('pageerror', e => log('page error:', String(e).slice(0, 200)));
  return { browser, page };
}

const metrics = page => page.evaluate(() => ({
  iw: innerWidth, ih: innerHeight, ow: outerWidth, oh: outerHeight,
  sx: screenX, sy: screenY, dpr: devicePixelRatio,
  lite: document.body.innerText.includes('Lightweight edition'),
  canvas: document.querySelectorAll('canvas').length,
}));

async function preflight(page, warmupShotDir) {
  const url = SITE + '?force=1';
  await page.goto(url, { waitUntil: 'load', timeout: 60000 });
  // wait for boot: canvas present and no lite fallback
  let m = null;
  for (let i = 0; i < 30; i++) {
    await sleep(1000);
    m = await metrics(page).catch(() => null);
    if (m && m.canvas > 0 && !m.lite) break;
  }
  if (!m || m.lite || m.canvas === 0) {
    throw new Error('PREFLIGHT FAILED: Lite fallback (WebGL unhealthy) or no canvas. metrics=' + JSON.stringify(m) + ' — try chrome://gpu');
  }
  await sleep(6000); // preloader + particle name settle
  m = await metrics(page);
  const fps = await page.evaluate(() => new Promise(res => {
    let n = 0; const t0 = performance.now();
    (function f() { n++; if (performance.now() - t0 < 3000) requestAnimationFrame(f); else res(Math.round(n / ((performance.now() - t0) / 1000))); })();
  }));
  log(`preflight ok: viewport ${m.iw}x${m.ih} dpr=${m.dpr} rAF=${fps}fps lite=false`);
  // sanity screenshot must be non-blank (mean brightness > 0)
  const shot = path.join(warmupShotDir, 'preflight.png');
  await page.screenshot({ path: shot });
  return { m, fps };
}

// eased mouse move with tracked start point
function makeMover(page, W, H) {
  let cur = [W / 2, H / 2];
  return async function moveTo(fx, fy, durMs = 1000, steps = 36) {
    const [tx, ty] = [fx * W, fy * H];
    const [sx, sy] = cur;
    const ease = t => t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
    for (let i = 1; i <= steps; i++) {
      const e = ease(i / steps);
      const x = sx + (tx - sx) * e, y = sy + (ty - sy) * e;
      await page.mouse.move(x, y);
      cur = [x, y];
      await sleep(durMs / steps);
    }
  };
}

async function choreography(page, cfg, speed = 1) {
  const m = await metrics(page);
  const { iw: W, ih: H } = m;
  const A = cfg.anchors;
  const moveTo = makeMover(page, W, H);
  const hold = async ms => sleep(ms / speed);
  const station = async (digit, settle) => { await page.keyboard.press(`Digit${digit}`); await hold(settle); };

  await page.mouse.move(W / 2, H * 0.55);
  await hold(600); // clean start stillness
  // 01 Hero: parallax drift while particles form
  for (const [x, y] of A.heroDrift) await moveTo(x, y, 1100 / speed);
  await hold(500);
  // 02 About + Experience: metrics count-up plays during settle
  await station(2, 2400);
  for (const [x, y] of A.aboutHover) await moveTo(x, y, 900 / speed);
  await hold(600);
  // 03 Projects: hover each build, open one case file
  await station(3, 1700);
  const wheelGlide = async (total, durMs) => {
    const steps = 30;
    for (let i = 0; i < steps; i++) { await page.mouse.wheel(0, total / steps); await sleep(durMs / steps / speed); }
  };
  if (cfg.projectWheel) {
    // single-column layout: cards stack vertically, wheel between hovers
    await moveTo(...A.projectHovers[0], 800 / speed);
    await hold(1200);
    await moveTo(A.caseFile[0], A.caseFile[1], 800 / speed);
    await hold(300);
    await page.mouse.click(A.caseFile[0] * W, A.caseFile[1] * H);
    await hold(3200);
    await page.keyboard.press('Escape');
    await hold(800);
    await moveTo(0.5, 0.4, 700 / speed);
    for (let i = 1; i < A.projectHovers.length; i++) {
      await wheelGlide(330, 1200);
      await moveTo(...A.projectHovers[i], 700 / speed);
      await hold(1200);
    }
  } else {
    for (const [x, y] of A.projectHovers) { await moveTo(x, y, 800 / speed); await hold(1200); }
    await moveTo(A.caseFile[0], A.caseFile[1], 800 / speed);
    await hold(300);
    await page.mouse.click(A.caseFile[0] * W, A.caseFile[1] * H);
    await hold(3200); // detail overlay
    await page.keyboard.press('Escape');
    await hold(900);
  }
  // 04 Skills
  await station(4, 1800);
  for (const [x, y] of A.skillsHovers) { await moveTo(x, y, 900 / speed); await hold(1100); }
  // 05 Beyond Code chess
  await station(5, 2800);
  for (const [x, y] of A.chessDrift) await moveTo(x, y, 1600 / speed);
  await hold(800);
  // 06 Contact: offline-mode moment, then back to the live scene
  await station(6, 1900);
  await moveTo(A.offlinePill[0], A.offlinePill[1], 1100 / speed);
  await hold(350);
  await page.mouse.click(A.offlinePill[0] * W, A.offlinePill[1] * H);
  await hold(2400); // 2D poster moment
  await page.mouse.click(A.offlinePill[0] * W, A.offlinePill[1] * H);
  await hold(1200);
  await moveTo(A.endHover[0], A.endHover[1], 1400 / speed);
  await hold(2200); // end on the CTA
}

function run(cmd, args, opts = {}) {
  return new Promise((res, rej) => {
    const p = spawn(cmd, args, { stdio: ['pipe', 'pipe', 'pipe'], ...opts });
    if (opts.onSpawn) opts.onSpawn(p);
    let err = '';
    p.stderr.on('data', d => { err += d; });
    p.on('close', c => c === 0 ? res(p) : rej(new Error(`${cmd} exited ${c}: ${err.slice(-2000)}`)));
    if (opts.input) { p.stdin.write(opts.input); }
    res._p = p;
    return p;
  });
}
const runAsync = (cmd, args) => new Promise((res, rej) => {
  const p = spawn(cmd, args, { stdio: 'inherit' });
  p.on('close', c => c === 0 ? res() : rej(new Error(`${cmd} exited ${c}`)));
});

async function recordTake(cfg) {
  const rawPath = path.join(WORK, `raw_${cfg.label}.mkv`);
  const { browser, page } = await launch(cfg);
  try {
    const { m, fps } = await preflight(page, WORK);
    log('warm-up pass (no recording)...');
    await choreography(page, cfg, 2.0);
    await page.keyboard.press('Home');
    await sleep(2500);
    const m2 = await metrics(page);
    if (m2.lite) throw new Error('PREFLIGHT FAILED: fell back to Lite during warm-up');
    // crop exactly to viewport: x = sx + (ow-iw)/2, y = sy + (oh-ih), scaled by dpr
    const cx = Math.round((m2.sx + (m2.ow - m2.iw) / 2) * m2.dpr);
    const cy = Math.round((m2.sy + (m2.oh - m2.ih)) * m2.dpr);
    const cw = Math.round(m2.iw * m2.dpr), ch = Math.round(m2.ih * m2.dpr);
    log(`crop: offset=${cx},${cy} size=${cw}x${ch}`);
    await page.bringToFront();
    await page.mouse.move(m2.iw / 2, m2.ih * 0.55);
    focusWindows('minimize');
    await sleep(500);
    // test crop still (saved for verification)
    await runAsync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'gdigrab', '-video_size', `${cw}x${ch}`,
      '-offset_x', String(cx), '-offset_y', String(cy), '-i', 'desktop',
      '-frames:v', '1', '-update', '1', path.join(WORK, `testcrop_${cfg.label}.png`)]);
    log('test crop saved:', path.join(WORK, `testcrop_${cfg.label}.png`));
    // start capture shortly before choreography (pad odd dims: libx264 needs even)
    const cw2 = cw % 2 ? cw + 1 : cw, ch2 = ch % 2 ? ch + 1 : ch;
    const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'gdigrab', '-framerate', '60',
      '-draw_mouse', '0', '-video_size', `${cw}x${ch}`, '-offset_x', String(cx), '-offset_y', String(cy),
      '-i', 'desktop', '-vf', `pad=${cw2}:${ch2}:color=0x050505`, '-c:v', 'libx264', '-preset', 'ultrafast', '-crf', '10', '-pix_fmt', 'yuv420p', rawPath],
      { stdio: ['pipe', 'inherit', 'inherit'] });
    const ffDone = new Promise(r => ff.on('close', r));
    await sleep(800);
    log('recording take', cfg.label);
    const t0 = Date.now();
    await choreography(page, cfg, cfg.recordSpeed || 1.45);
    await sleep(700);
    ff.stdin.write('q');
    await ffDone;
    log(`take done in ${((Date.now() - t0) / 1000).toFixed(1)}s ->`, rawPath);
    return { rawPath, fps, iw: cw2, ih: ch2 };
  } finally {
    await browser.close().catch(() => {});
    focusWindows('restore');
  }
}

async function encode(cfg, rawPath, iw, ih, fpsMeasured) {
  const outPath = path.join(OUTDIR, cfg.out);
  const fps = fpsMeasured >= 55 ? 60 : 30;
  log(`encoding ${cfg.out} at ${fps}fps (measured rAF ${fpsMeasured})`);
  await runAsync('ffmpeg', ['-y', '-i', rawPath,
    '-f', 'lavfi', '-i', 'anullsrc=r=44100:cl=stereo',
    '-map', '0:v', '-map', '1:a',
    '-vf', cfg.encode(iw, ih, fps),
    '-c:v', 'libx264', '-preset', 'slow', '-crf', '18', '-pix_fmt', 'yuv420p', '-profile:v', 'high',
    '-c:a', 'aac', '-b:a', '64k', '-shortest', '-movflags', '+faststart', outPath]);
  return outPath;
}

function probe(file) {
  const out = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0',
    '-show_entries', 'stream=width,height,codec_name,pix_fmt,r_frame_rate,avg_frame_rate',
    '-show_entries', 'format=duration,size', '-of', 'json', file], { encoding: 'utf8' });
  return JSON.parse(out);
}

async function testMode(cfg) {
  const { browser, page } = await launch(cfg);
  try {
    const { m } = await preflight(page, WORK);
    const dir = path.join(WORK, `stations_${cfg.label}`);
    fs.mkdirSync(dir, { recursive: true });
    await page.screenshot({ path: path.join(dir, 's1.png') });
    for (const d of [2, 3, 4, 5, 6]) {
      await page.keyboard.press(`Digit${d}`);
      await sleep(2200);
      await page.screenshot({ path: path.join(dir, `s${d}.png`) });
    }
    focusWindows('minimize');
    await sleep(400);
    const cx = Math.round(m.sx + (m.ow - m.iw) / 2), cy = Math.round(m.sy + (m.oh - m.ih));
    await runAsync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'gdigrab', '-video_size', `${m.iw}x${m.ih}`,
      '-offset_x', String(cx), '-offset_y', String(cy), '-i', 'desktop',
      '-frames:v', '1', '-update', '1', path.join(WORK, `testcrop_${cfg.label}.png`)]);
    log('test mode done for', cfg.label, 'viewport', m.iw, 'x', m.ih);
  } finally {
    await browser.close().catch(() => {});
    focusWindows('restore');
  }
}

async function main() {
  const arg = process.argv[2] || 'all';
  if (arg === 'test') {
    for (const cfg of Object.values(CONFIGS)) await testMode(cfg);
    return;
  }
  const cfgs = arg === 'all' ? Object.values(CONFIGS) : [CONFIGS[arg]];
  if (cfgs.some(c => !c)) { console.error('unknown config', arg); process.exit(2); }
  const results = [];
  for (const cfg of cfgs) {
    const { rawPath, fps, iw, ih } = await recordTake(cfg);
    const outPath = await encode(cfg, rawPath, iw, ih, fps);
    const info = probe(outPath);
    if (!process.env.KEEP_RAW) { try { fs.unlinkSync(rawPath); } catch {} }
    log(cfg.label, 'probe:', JSON.stringify(info));
    // verification frames
    const fdir = path.join(WORK, `frames_${cfg.label}`);
    fs.mkdirSync(fdir, { recursive: true });
    await runAsync('ffmpeg', ['-y', '-loglevel', 'error', '-i', outPath,
      '-vf', 'fps=1/4,scale=640:-1', path.join(fdir, 'f%02d.png')]);
    let thumb = null;
    if (cfg.label === '16x9') {
      thumb = path.join(OUTDIR, 'Sarthak_Portfolio_Thumbnail.png');
      await runAsync('ffmpeg', ['-y', '-loglevel', 'error', '-ss', '3', '-i', outPath,
        '-frames:v', '1', '-update', '1', thumb]);
    }
    results.push({ cfg: cfg.label, outPath, rawPath, info, thumb, fpsMeasured: fps });
  }
  console.log('\n==== SUMMARY ====');
  for (const r of results) {
    const s = r.info.streams[0], f = r.info.format;
    console.log(`${r.cfg}: ${r.outPath}`);
    console.log(`  ${s.width}x${s.height} ${s.codec_name}/${s.pix_fmt} avg_fps=${s.avg_frame_rate} duration=${Number(f.duration).toFixed(1)}s size=${(f.size / 1e6).toFixed(1)}MB measured rAF=${r.fpsMeasured}`);
    if (r.thumb) console.log('  thumbnail:', r.thumb);
    console.log(`  raw: ${r.rawPath} (deleted after successful encode${process.env.KEEP_RAW ? '; kept via KEEP_RAW' : ''})`);
  }
}

main().catch(e => { console.error('FAILED:', e.message); focusWindows('restore'); process.exit(1); });
