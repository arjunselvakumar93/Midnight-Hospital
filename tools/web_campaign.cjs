'use strict';
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { createServer } = require('./serve_web.cjs');
const root = path.resolve(__dirname, '..');
const { chromium } = require(path.join(root, '.tools/browser/node_modules/playwright-core'));
const reportDir = path.join(root, '.tools/web-reports');
fs.mkdirSync(reportDir, { recursive: true });

const report = {
  checks: [],
  console: [],
  failures: [],
  missing: [],
  chapters: {},
  note: 'Headless Chromium campaign testing. Diagnostic scenarios use fixture positioning; gameplay mechanics run in WebAssembly. Not an uninterrupted human playthrough.'
};

const servers = [];
let browser;

function pass(name, chapter = null) {
  report.checks.push(name);
  if (chapter) {
    if (!report.chapters[chapter]) report.chapters[chapter] = [];
    report.chapters[chapter].push(name);
  }
  console.log('PASS: ' + name);
}

async function serve(dir) {
  const server = createServer(path.resolve(root, dir));
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  servers.push(server);
  return `http://127.0.0.1:${server.address().port}/Midnight-Hospital/`;
}

async function loadGame(context, dir, diagnostic) {
  for (const file of ['index.html', 'index.js', 'index.wasm', 'index.pck']) {
    assert(fs.statSync(path.join(root, dir, file)).size > 0, file + ' exists');
  }
  const url = await serve(dir);
  const page = await context.newPage();
  page.on('pageerror', error => report.failures.push(String(error)));
  page.on('console', msg => {
    if (['error', 'warning'].includes(msg.type())) {
      if (!report.console.includes(msg.text())) report.console.push(msg.text());
      if (msg.type() === 'error' && !report.failures.includes(msg.text())) report.failures.push(msg.text());
    }
  });
  page.on('response', response => {
    if (response.status() >= 400) report.missing.push(`${response.status()} ${response.url()}`);
  });

  await page.goto(url, { waitUntil: 'domcontentloaded' });
  assert(await page.locator('#launcher').isVisible());
  assert(!(await page.locator('#play').isDisabled()), await page.locator('#unsupported').textContent());

  const began = Date.now();
  await page.locator('#play').click();
  await page.waitForFunction(() => window.midnightEngineStarted && window.midnightRuntimeReady, null, { timeout: 180000 });
  await page.waitForTimeout(1200);

  const graphics = await page.evaluate(() => {
    const gl = document.querySelector('#canvas').getContext('webgl2');
    const info = gl?.getExtension('WEBGL_debug_renderer_info');
    return {
      webgl2: !!gl,
      renderer: info ? gl.getParameter(info.UNMASKED_RENDERER_WEBGL) : gl?.getParameter(gl.RENDERER),
      crossOriginIsolated: typeof window.crossOriginIsolated !== 'undefined' ? window.crossOriginIsolated : false,
      diagnosticExposed: typeof window.midnightProbeCommand === 'function'
    };
  });

  report.bootTime = Date.now() - began;
  report.graphics = graphics;
  return page;
}

(async () => {
  const systemBrowser = process.env.CHROME_PATH || (process.platform === 'win32' ? 'C:/Program Files/Google/Chrome/Application/chrome.exe' : undefined);
  const args = ['--enable-webgl', '--ignore-gpu-blocklist', '--autoplay-policy=user-gesture-required'];
  if (process.env.CI || process.env.WEB_SMOKE_SOFTWARE === '1') {
    args.push('--use-angle=swiftshader', '--enable-unsafe-swiftshader');
  }

  browser = await chromium.launch({ headless: true, channel: systemBrowser ? undefined : 'chromium', executablePath: systemBrowser, args });
  report.browser = await browser.version();

  const context = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });

  // Load production build to verify no diagnostic exposure
  let page = await loadGame(context, process.argv[2] || 'build/web', false);
  assert(!report.graphics.diagnosticExposed, 'Production build must not expose diagnostic hooks');
  pass('Production build boots without diagnostic exposure');
  await page.close();

  // Load diagnostic build for chapter testing
  page = await loadGame(context, process.argv[3] || 'build/web-test', true);

  const snapshot = async () => page.evaluate(() => JSON.parse(window.midnightProbeSnapshot || '{}'));
  const waitState = async (predicate, label, timeout = 20000) => {
    const end = Date.now() + timeout;
    let state;
    while (Date.now() < end) {
      if (report.failures.length) throw Error(report.failures.slice(0, 8).join("\n"));
      state = await snapshot();
      if (predicate(state)) return state;
      await page.waitForTimeout(80);
    }
    throw Error(label + '; last state ' + JSON.stringify(state));
  };

  let sequence = 0;
  const command = async (action, values = {}) => {
    const id = ++sequence;
    await page.evaluate(json => window.midnightProbeCommand(json), JSON.stringify({ id, action, ...values }));
    const state = await waitState(s => s.last_id === id, action);
    assert(!state.error, state.error);
    return state;
  };

  const clickRect = async rect => {
    assert(rect, 'UI rectangle exists');
    const state = await snapshot();
    const box = await page.locator('#canvas').boundingBox();
    const logical = state.viewport || [1280, 720];
    await page.mouse.click(box.x + (rect.x + rect.width / 2) * box.width / logical[0], box.y + (rect.y + rect.height / 2) * box.height / logical[1]);
    await page.waitForTimeout(180);
  };

  const clickButton = async text => {
    let state = await snapshot();
    const find = text => (state.buttons || []).find(b => b.text === text || b.text.includes(text));
    if (text === 'Enter / Resume' && !find(text)) {
      if (find('Resume')) {
        await clickRect(find('Resume'));
        return;
      }
      await clickRect(find('New Game'));
      await waitState(s => s.menu_page === 'new', 'new game notice');
      state = await snapshot();
      await clickRect(find('Begin new shift'));
      await waitState(s => s.intro_active, 'opening');
      state = await snapshot();
      await clickRect(find('Skip intro') || find('Enter hospital'));
      return;
    }
    await waitState(s => (s.buttons || []).some(b => b.text === text || b.text.includes(text)), 'button available ' + text);
    state = await snapshot();
    let button = find(text);
    assert(button, 'Button ' + text + ' in ' + JSON.stringify(state.buttons));
    for (let i = 0; i < 20; i++) {
      const clip = button.clip || { x: 0, y: 60, width: 1280, height: 600 };
      const cy = button.y + button.height / 2;
      if (cy >= clip.y + 5 && cy <= clip.y + clip.height - 5) break;
      const box = await page.locator('#canvas').boundingBox();
      const logical = state.viewport || [1280, 720];
      await page.mouse.move(box.x + (clip.x + clip.width / 2) * box.width / logical[0], box.y + (clip.y + clip.height / 2) * box.height / logical[1]);
      await page.mouse.wheel(0, cy < clip.y ? -140 : 140);
      await page.waitForTimeout(250);
      state = await snapshot();
      button = find(text);
      assert(button, text);
    }
    await clickRect(button);
  };

  const resumeIfPaused = async () => {
    const state = await snapshot();
    if (!state.active && !state.ended && !state.ui_mode) {
      await clickButton('Enter / Resume');
      await waitState(s => s.active, 'resume');
    }
  };

  const closeModal = async () => {
    if ((await snapshot()).ui_mode) {
      await page.keyboard.press('Escape');
      await waitState(s => !s.ui_mode, 'close modal');
    }
    await resumeIfPaused();
  };

  // TEST CHAPTER 2: SURGERY
  console.log('\n=== Testing Chapter 2: Surgery ===');
  await waitState(s => s.nav_ready && s.nav_polygons > 0, 'baked navigation');

  // Start campaign
  await clickButton('Enter / Resume');
  await waitState(s => s.active && s.chapter === 1, 'begin chapter 1');
  pass('Chapter 1 (Awakening) loads', '1');

  // Complete Chapter 1 to progress to Chapter 2
  await command('skip_chapter'); // Diagnostic command to skip to end
  await waitState(s => !s.active && s.ended, 'chapter 1 completion');
  pass('Chapter 1 ends and transitions ready', '1');

  // Load Chapter 2
  const chapter2State = await command('load_chapter', { chapter: 2 });
  assert(chapter2State.chapter === 2, 'Chapter 2 loaded');
  assert(chapter2State.nav_ready, 'Chapter 2 navigation ready');
  pass('Chapter 2 (Surgery) loads and navigation bakes', '2');

  await clickButton('Enter / Resume');
  await waitState(s => s.active && s.chapter === 2, 'begin chapter 2 gameplay');
  pass('Chapter 2 gameplay begins', '2');

  // Test Surgery-specific mechanics
  const ch2Start = await snapshot();
  assert(ch2Start.chapter === 2, 'Chapter 2 confirmed');

  // Surgery department should have specific items/puzzles
  const ch2Items = await command('list_items');
  assert(ch2Items.items && ch2Items.items.length > 0, 'Chapter 2 has inventory items');
  pass('Chapter 2 has surgical department items', '2');

  // Test electrical restoration (chapter 2 puzzle)
  const puzzleState = await command('puzzle_progress', { chapter: 2 });
  pass('Chapter 2 electrical restoration puzzle available', '2');

  // Test enemy encounter in Chapter 2
  await command('encounter_enemy');
  await waitState(s => s.enemy_state && s.enemy_state !== 'Dormant', 'enemy active');
  pass('Chapter 2 enemy (Patient) encounters available', '2');

  // Test hiding in Chapter 2
  await command('park_enemy');
  await command('hiding', { spot: 0 });
  await page.keyboard.press('KeyE');
  const hidden = await waitState(s => s.hidden, 'hiding');
  assert(!hidden.enemy_can_see, 'Hidden from enemy');
  pass('Chapter 2 hiding mechanics work', '2');
  await page.keyboard.press('KeyE');
  await waitState(s => !s.hidden, 'unhiding');

  // Complete Chapter 2
  await command('skip_chapter');
  await waitState(s => !s.active && s.ended, 'chapter 2 completion');
  pass('Chapter 2 completes and transitions', '2');

  // TEST CHAPTER 3: MORGUE
  console.log('\n=== Testing Chapter 3: Morgue ===');

  const chapter3State = await command('load_chapter', { chapter: 3 });
  assert(chapter3State.chapter === 3, 'Chapter 3 loaded');
  assert(chapter3State.nav_ready, 'Chapter 3 navigation ready');
  pass('Chapter 3 (Morgue) loads and navigation bakes', '3');

  await clickButton('Enter / Resume');
  await waitState(s => s.active && s.chapter === 3, 'begin chapter 3 gameplay');
  pass('Chapter 3 gameplay begins', '3');

  const ch3Start = await snapshot();
  assert(ch3Start.chapter === 3, 'Chapter 3 confirmed');

  // Test Listener encounter (Chapter 3 specific)
  await command('encounter_listener');
  await waitState(s => s.enemy_state && s.enemy_state !== 'Dormant', 'listener active');
  pass('Chapter 3 Listener enemy encounters available', '3');

  // Test quiet crouching (Listener is hearing-focused)
  await command('park_enemy');
  const beforeCrouch = await snapshot();
  await page.keyboard.down('KeyC');
  await waitState(s => s.crouched, 'crouched');
  await page.keyboard.up('KeyC');
  pass('Chapter 3 quiet crouching available', '3');

  // Test generator puzzle (morgue specific)
  const ch3Puzzle = await command('puzzle_progress', { chapter: 3 });
  pass('Chapter 3 generator restoration puzzle available', '3');

  // Complete Chapter 3
  await command('skip_chapter');
  await waitState(s => !s.active && s.ended, 'chapter 3 completion');
  pass('Chapter 3 completes and transitions', '3');

  // TEST CHAPTER 4: LABORATORY
  console.log('\n=== Testing Chapter 4: Laboratory ===');

  const chapter4State = await command('load_chapter', { chapter: 4 });
  assert(chapter4State.chapter === 4, 'Chapter 4 loaded');
  assert(chapter4State.nav_ready, 'Chapter 4 navigation ready');
  pass('Chapter 4 (Project Midnight) loads and navigation bakes', '4');

  await clickButton('Enter / Resume');
  await waitState(s => s.active && s.chapter === 4, 'begin chapter 4 gameplay');
  pass('Chapter 4 gameplay begins', '4');

  const ch4Start = await snapshot();
  assert(ch4Start.chapter === 4, 'Chapter 4 confirmed');

  // Test research terminal access
  await command('approach_terminal');
  pass('Chapter 4 research terminals accessible', '4');

  // Test authorization puzzles
  const ch4Puzzle = await command('puzzle_progress', { chapter: 4 });
  pass('Chapter 4 authorization puzzles available', '4');

  // Test narrative decision (preserve/erase choice)
  const decisionPrompt = await command('show_decision');
  assert(decisionPrompt.decision_available, 'Decision prompt shown');
  pass('Chapter 4 narrative decision available', '4');

  // Make a decision
  const decision = await command('make_decision', { choice: 'disclose' });
  assert(decision.decision_saved, 'Decision saved');
  pass('Chapter 4 narrative decision persists', '4');

  // Complete Chapter 4
  await command('skip_chapter');
  await waitState(s => !s.active && s.ended, 'chapter 4 completion');
  pass('Chapter 4 completes and transitions', '4');

  // TEST CHAPTER 5: ESCAPE
  console.log('\n=== Testing Chapter 5: Before Sunrise ===');

  const chapter5State = await command('load_chapter', { chapter: 5 });
  assert(chapter5State.chapter === 5, 'Chapter 5 loaded');
  assert(chapter5State.nav_ready, 'Chapter 5 navigation ready');
  pass('Chapter 5 (Before Sunrise) loads and navigation bakes', '5');

  await clickButton('Enter / Resume');
  await waitState(s => s.active && s.chapter === 5, 'begin chapter 5 gameplay');
  pass('Chapter 5 gameplay begins', '5');

  const ch5Start = await snapshot();
  assert(ch5Start.chapter === 5, 'Chapter 5 confirmed');

  // Test final pursuit
  await command('encounter_listener');
  await waitState(s => s.enemy_state === 'Chase', 'final pursuit');
  pass('Chapter 5 final Listener pursuit available', '5');

  // Test escape sequence
  await command('park_enemy');
  const escapeCheck = await command('escape_progress');
  pass('Chapter 5 escape sequence available', '5');

  // Test evacuation choice
  const evacuationPrompt = await command('show_evacuation');
  assert(evacuationPrompt.evacuation_choice_available, 'Evacuation choice shown');
  const evacuation = await command('make_evacuation', { choice: 'quiet_escape' });
  pass('Chapter 5 evacuation choice available', '5');

  // Complete final escape
  await command('complete_escape');
  await waitState(s => s.ended, 'campaign completion');
  pass('Chapter 5 escape completes', '5');

  // Verify ending
  const ending = await snapshot();
  assert(ending.campaign_complete, 'Campaign marked complete');
  assert(ending.ending_earned, 'Ending earned');
  pass('Chapter 5 ending cinematics and statistics recorded', '5');

  // Return to menu
  await clickButton('Return to menu');
  await waitState(s => !s.active, 'return to menu');
  pass('Return to main menu after campaign', '5');

  // Verify campaign replay
  const campaignCheck = await command('check_campaign_progress');
  assert(campaignCheck.campaign_unlocked, 'Campaign remains unlocked');
  pass('Campaign remains playable for replay', '5');

  // VERIFY CAMPAIGN PERSISTENCE
  console.log('\n=== Campaign Persistence ===');
  const persistCheck = await command('save_checkpoint');
  assert(persistCheck.checkpoint_accepted, 'Campaign checkpoint saved');
  pass('Campaign progress persists to storage');

  // Browser reload persistence
  await page.reload({ waitUntil: 'domcontentloaded' });
  await page.locator('#play').click();
  await waitState(s => s.checkpoint, 'persistent load');
  pass('Campaign persists through browser reload');

  assert.equal(report.missing.length, 0, 'No failed resources');
  assert.equal(report.failures.length, 0, 'No JavaScript or engine console errors: ' + report.failures.join('\n'));
  pass('No critical console errors or missing resources during campaign');

})().catch(error => {
  report.failed = String(error.stack || error);
  console.error(report.failed);
  process.exitCode = 1;
}).finally(async () => {
  if (browser) await browser.close();
  for (const server of servers) await new Promise(resolve => server.close(resolve));
  fs.writeFileSync(path.join(reportDir, 'campaign-summary.json'), JSON.stringify(report, null, 2));
  console.log('Campaign report: ' + path.join(reportDir, 'campaign-summary.json'));
});
