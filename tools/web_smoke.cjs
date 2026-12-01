'use strict';
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { createServer } = require('./serve_web.cjs');
const root = path.resolve(__dirname, '..');
const { chromium } = require(path.join(root, '.tools/browser/node_modules/playwright-core'));
const reportDir = path.join(root, '.tools/web-reports');
fs.mkdirSync(reportDir, { recursive: true });
const report = { checks: [], console: [], failures: [], missing: [], note: 'Headless Chromium. Diagnostic scenarios position actors; keyboard, mouse, UI, physics and game rules run in WebAssembly. Not a natural full human playthrough.' };
const servers = [];
let browser;
function pass(name) { report.checks.push(name); console.log('PASS: ' + name); }
async function serve(dir) {
  const server = createServer(path.resolve(root, dir));
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  servers.push(server);
  return `http://127.0.0.1:${server.address().port}/Midnight-Hospital/`;
}
async function loadGame(context, dir, diagnostic) {
  for (const file of ['index.html', 'index.js', 'index.wasm', 'index.pck']) assert(fs.statSync(path.join(root, dir, file)).size > 0, file + ' exists');
  const url = await serve(dir);
  const page = await context.newPage();
  page.on('pageerror', error => report.failures.push(String(error)));
  page.on('console', msg => { if (['error', 'warning'].includes(msg.type())) { if(!report.console.includes(msg.text())) report.console.push(msg.text()); if(msg.type() === 'error' && !report.failures.includes(msg.text())) report.failures.push(msg.text()); } });
  page.on('response', response => { if (response.status() >= 400) report.missing.push(`${response.status()} ${response.url()}`); });
  await page.addInitScript(() => {
    window.__renderViewports={};const viewport=WebGL2RenderingContext.prototype.viewport;WebGL2RenderingContext.prototype.viewport=function(x,y,w,h){window.__renderViewports[w+'x'+h]=(window.__renderViewports[w+'x'+h]||0)+1;return viewport.call(this,x,y,w,h)};
    window.__observedAudio = [];
    const Native = window.AudioContext || window.webkitAudioContext;
    if (Native) window.AudioContext = new Proxy(Native, { construct(target, args) { const ctx = Reflect.construct(target, args); window.__observedAudio.push(ctx); return ctx; } });
  });
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  assert(await page.locator('#launcher').isVisible());
  assert(!(await page.locator('#play').isDisabled()), await page.locator('#unsupported').textContent());
  assert(await page.locator('#progress').isVisible());
  await page.screenshot({ path: path.join(reportDir, diagnostic ? 'diagnostic-launcher.png' : 'launcher.png') });
  const began = Date.now();
  await page.locator('#play').click();
  await page.waitForFunction(() => window.midnightEngineStarted && window.midnightRuntimeReady, null, { timeout: 180000 });
  await page.waitForTimeout(1200);
  assert(!(await page.locator('#launcher').isVisible()));
  const graphics = await page.evaluate(() => { const gl = document.querySelector('#canvas').getContext('webgl2'); const info = gl?.getExtension('WEBGL_debug_renderer_info'); return { webgl2: !!gl, renderer: info ? gl.getParameter(info.UNMASKED_RENDERER_WEBGL) : gl?.getParameter(gl.RENDERER), crossOriginIsolated, diagnosticExposed: typeof window.midnightProbeCommand === 'function' }; });
  assert(graphics.webgl2 && !graphics.crossOriginIsolated, 'Single-threaded build boots without isolation headers');
  assert.equal(graphics.diagnosticExposed, diagnostic, 'Production must not expose diagnostic controls');
  report[diagnostic ? 'diagnosticBoot' : 'releaseBoot'] = { milliseconds: Date.now() - began, ...graphics };
  pass(diagnostic ? 'Diagnostic build boots with WebGL 2 and baked navigation' : 'Production release boots on a project subpath without COOP/COEP or diagnostic hooks');
  await page.screenshot({ path: path.join(reportDir, diagnostic ? 'diagnostic-menu.png' : 'release-menu.png') });
  return page;
}
(async () => {
  const systemBrowser = process.env.CHROME_PATH || (process.platform === 'win32' ? 'C:/Program Files/Google/Chrome/Application/chrome.exe' : undefined);
  const args = ['--enable-webgl', '--ignore-gpu-blocklist', '--autoplay-policy=user-gesture-required'];
  if(process.env.CI || process.env.WEB_SMOKE_SOFTWARE === '1') args.push('--use-angle=swiftshader','--enable-unsafe-swiftshader');
  // Full Chromium avoids pointer-lock/event-loop stalls seen in the reduced
  // Linux headless shell. Windows continues to use the installed Chrome binary.
  browser = await chromium.launch({ headless: true, channel:systemBrowser?undefined:'chromium', executablePath: systemBrowser, args });
  report.browser = await browser.version();
  const context = await browser.newContext({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
  let page = await loadGame(context, process.argv[2] || 'build/web', false);
  const fullscreenEnabled = await page.evaluate(() => document.fullscreenEnabled);
  if(fullscreenEnabled) { await page.locator('#fullscreen').click(); await page.waitForFunction(() => !!document.fullscreenElement); await page.evaluate(() => document.exitFullscreen()); pass('Browser fullscreen enters and exits through a user gesture'); }
  else report.fullscreen = 'Unavailable in this test environment';
  await page.close();
  if(process.argv.includes('--boot-only')) {
    assert.equal(report.missing.length,0,'No failed resources');
    assert.equal(report.failures.length,0,'No boot errors: '+report.failures.join('\n'));
    return;
  }
  page = await loadGame(context, process.argv[3] || 'build/web-test', true);
  const defaultWebQuality=await page.evaluate(()=>JSON.parse(window.midnightProbeSnapshot||'{}').quality);
  assert.equal(defaultWebQuality,'Low','Fresh browser session starts with the performance-oriented Low preset');
  pass('Fresh browser session defaults to Low graphics quality');
  await page.setViewportSize({width:960,height:540}); await page.waitForTimeout(250);
  await page.screenshot({path:path.join(reportDir,'responsive-menu.png')});
  const snapshot = async () => page.evaluate(() => JSON.parse(window.midnightProbeSnapshot || '{}'));
  const waitState = async (predicate, label, timeout = 20000) => { const end=Date.now()+timeout; let state; while(Date.now()<end) { if(report.failures.length) throw Error(report.failures.slice(0,8).join("\n")); state=await snapshot(); if(predicate(state)) return state; await page.waitForTimeout(80); } throw Error(label+'; last state '+JSON.stringify(state)); };
  let sequence = 0;
  const command = async (action, values = {}) => { const id=++sequence; await page.evaluate(json => window.midnightProbeCommand(json), JSON.stringify({ id, action, ...values })); const state=await waitState(s=>s.last_id===id,action); assert(!state.error,state.error); return state; };
  const clickRect = async rect => { assert(rect,'UI rectangle exists'); const state=await snapshot(),box=await page.locator('#canvas').boundingBox(),logical=state.viewport||[1280,720]; await page.mouse.click(box.x+(rect.x+rect.width/2)*box.width/logical[0],box.y+(rect.y+rect.height/2)*box.height/logical[1]); await page.waitForTimeout(180); };
  const clickButton = async text => {
    let state=await snapshot();
    const find=text=>(state.buttons||[]).find(b=>b.text===text || b.text.includes(text));
    if(text==='Enter / Resume'&&!find(text)) {
      if(find('Resume')) {await clickRect(find('Resume'));return;}
      await clickRect(find('New Game')); await waitState(s=>s.menu_page==='new','new game notice');
      state=await snapshot(); await clickRect(find('Begin new shift')); await waitState(s=>s.intro_active,'opening');
      state=await snapshot(); await clickRect(find('Skip intro')||find('Enter hospital')); return;
    }
    if(text==='Restart from reception'&&!find(text)) text='Restart game';
    if(text==='Skip intro'||text==='Enter hospital') {const skip=find('Skip intro')||find('Enter hospital');assert(skip,'Opening skip/enter button');await clickRect(skip);return;}
    await waitState(s=>(s.buttons||[]).some(b=>b.text===text||b.text.includes(text)),'button available '+text); state=await snapshot(); let button=find(text);assert(button,'Button '+text+' in '+JSON.stringify(state.buttons));
    for(let i=0;i<20;i++) {
      const clip=button.clip||{x:0,y:60,width:1280,height:600},cy=button.y+button.height/2;
      if(cy>=clip.y+5&&cy<=clip.y+clip.height-5)break;
      const box=await page.locator('#canvas').boundingBox(),logical=state.viewport||[1280,720];
      await page.mouse.move(box.x+(clip.x+clip.width/2)*box.width/logical[0],box.y+(clip.y+clip.height/2)*box.height/logical[1]);
      await page.mouse.wheel(0,cy<clip.y?-140:140);await page.waitForTimeout(250);state=await snapshot();button=find(text);assert(button,text);
    }
    await clickRect(button);
  };
  const resumeIfPaused = async () => { const state=await snapshot(); if(state.menu_page==='home'&&!state.active&&!state.ended&&!state.ui_mode) { await clickButton('Enter / Resume'); await waitState(s=>s.active,'resume'); } };
  const closeModal = async () => { if((await snapshot()).ui_mode) { await page.keyboard.press('Escape'); await waitState(s=>!s.ui_mode,'close modal'); } await resumeIfPaused(); };
  const approach = async (id, kind) => { await resumeIfPaused(); await command('approach',{ item:id, ...(kind?{kind}:{}) }); await waitState(s=>s.target_id===id && s.active,'ray target '+id); };
  const collect = async (id, kind) => { const before=(await snapshot()).inventory?.[id] || 0; await approach(id,kind); if(['drawer','cabinet'].includes(kind)) { await page.keyboard.press('KeyE'); await waitState(s=>s.target_opened,'container opening'); await page.waitForTimeout(350); } await page.keyboard.press('KeyE'); await waitState(s=>(s.inventory?.[id] || 0)>before,'collect '+id); await closeModal(); };
  await waitState(s=>s.nav_ready && s.nav_polygons>0,'baked navigation synchronization');
  assert.equal((await command('navigation')).path_count,9);
  pass('Baked browser navigation reaches all nine corridor and room patrol destinations');
  await clickButton('Enter / Resume');
  await waitState(s=>s.active,'begin gameplay');
  await page.waitForFunction(() => !!document.pointerLockElement, null, { timeout:10000 });
  pass('Native game menu captures the mouse'); pass('Responsive 960x540 menu accepts real New Game and opening input');
  await waitState(s=>s.guide_marker_visible&&s.guide_route_points>1,'objective marker and baked route data');
  assert((await snapshot()).guide_target_id==='Mainentrance','Initial objective directs the player to the actual main entrance');
  await page.screenshot({path:path.join(reportDir,'navigation-objective.png')});
  pass('Objective marker names the real first destination');
  for(let i=0;i<3;i++) await page.keyboard.press('KeyJ');
  const progressiveHint=await snapshot();
  assert(progressiveHint.objective_text.includes('[Hint:')&&!progressiveHint.objective_text.includes('0317'),'J presents progressive guidance without exposing the exact solution early');
  pass('J advances progressive hints without revealing the keypad solution early');
  await page.keyboard.press('KeyJ');
  const exactHint=await waitState(s=>s.objective_text.includes('0317'),'explicit strongest hint');
  assert(exactHint.objective_text.includes('Exact solution requested:'),'Strongest explicit J hint discloses the Chapter 1 solution');
  pass('Explicit strongest J hint reveals the exact Chapter 1 solution');
  await page.keyboard.press('KeyH');
  const routeOn=await waitState(s=>s.guide_route_requested&&s.guide_route_visible,'H enables the pooled navigation route');
  assert(routeOn.guide_route_points>1,'Route follows the baked navigation mesh');
  await page.screenshot({path:path.join(reportDir,'navigation-route.png')});
  const fpsSample=async()=>{const start=(await snapshot()).frames_drawn;await page.waitForTimeout(1200);const end=(await snapshot()).frames_drawn;return (end-start)/1.2;};
  const routeFps=await fpsSample(); await page.keyboard.press('KeyH'); await waitState(s=>!s.guide_route_visible,'H hides the navigation route');
  const noRouteFps=await fpsSample(); report.navigationPerformance={routeVisibleFps:routeFps,routeHiddenFps:noRouteFps,note:'Short, uncontrolled headless Chromium frame samples; not a sustained or hardware benchmark.'};
  pass('H hides the route; short frame samples recorded with route visible and hidden');
  await page.keyboard.press('KeyM');
  const mapState=await waitState(s=>s.guide_map_open&&s.guide_map_rooms>0&&s.guide_map_doors>0,'M opens the authored hospital map');
  await page.screenshot({path:path.join(reportDir,'navigation-map.png')});
  pass('Chapter map displays authored rooms, door states, player and objective');
  await page.keyboard.press('KeyM'); await waitState(s=>!s.guide_map_open&&s.active,'M closes map and resumes the player');
  await page.bringToFront();
  // Some headless platforms discard the first locked motion as a pointer warp.
  await page.waitForTimeout(200);
  const oldYaw=(await snapshot()).yaw;
  await page.evaluate(() => { window.__mouseEvents=[]; document.addEventListener('mousemove', e => window.__mouseEvents.push({x:e.movementX,y:e.movementY,trusted:e.isTrusted,locked:!!document.pointerLockElement})); });
  await page.mouse.move(740,260,{steps:6});
  await page.waitForTimeout(100);
  await page.mouse.move(850,300,{steps:6});
  await page.waitForTimeout(300);
  report.mouseInput = { events: await page.evaluate(()=>window.__mouseEvents), source:'browser automation' };
  if(Math.abs((await snapshot()).yaw-oldYaw)<=0.005) {
    // Linux headless CDP can deliver each locked motion followed by an equal
    // opposite pointer warp. Zero net motion correctly leaves the camera still.
    // Only that recorded cancellation permits explicit DOM relative input.
    report.mouseInput.net = report.mouseInput.events.reduce((sum,e)=>({x:sum.x+e.x,y:sum.y+e.y}),{x:0,y:0});
    assert(Math.abs(report.mouseInput.net.x)<1 && Math.abs(report.mouseInput.net.y)<1,'Nonzero net browser motion failed to reach the camera');
    report.mouseInput.source='synthetic DOM relative motion (headless CDP zero-net pointer warps)';
    await page.evaluate(()=>document.querySelector('#canvas').dispatchEvent(new MouseEvent('mousemove',{bubbles:true,movementX:40,movementY:0})));
  }
  await waitState(s=>Math.abs(s.yaw-oldYaw)>0.005,'mouse look'); pass('Captured relative mouse input turns the camera ('+report.mouseInput.source+')');
  await page.keyboard.down('KeyC'); await waitState(s=>s.crouched,'web crouch alias'); await page.keyboard.up('KeyC'); await waitState(s=>!s.crouched,'stand'); pass('Browser-safe C crouch alias works without reserved Ctrl+W');
  const initial = await snapshot();
  await page.keyboard.down('KeyW'); await page.keyboard.down('Shift');
  try { await waitState(s=>s.stamina<99 && Math.hypot(s.position[0]-initial.position[0],s.position[2]-initial.position[2])>0.5,'movement',10000); } finally { await page.keyboard.up('Shift'); await page.keyboard.up('KeyW'); }
  const moved=await snapshot(); assert(Math.hypot(moved.position[0]-initial.position[0],moved.position[2]-initial.position[2])>0.4); pass('WASD and sprint movement respond in WebAssembly');
  const horror=await command('horror_event'); assert(horror.horror_accepted); const once=horror.horror_count; const repeated=await command('horror_event'); assert(!repeated.horror_accepted&&repeated.horror_count===once); pass('Seeded horror director presents a one-time event without repeating it');
  assert((await command('audio_volume',{value:0})).audio_muted); assert(!(await command('audio_volume',{value:0.7})).audio_muted); assert.equal((await snapshot()).audio_pool,12); pass('Spatial ambience bus mutes/restores with a bounded voice pool');
  await page.keyboard.press('Escape'); await waitState(s=>!s.active,'settings pause'); await page.waitForFunction(()=>!document.pointerLockElement); await clickButton('Settings'); await waitState(s=>s.menu_page==='settings','settings navigation');
  await clickButton('Invert mouse Y'); await waitState(s=>s.invert_y,'invert setting'); await clickButton('Subtitles'); await waitState(s=>!s.subtitles,'subtitles setting');
  await page.keyboard.press('Escape'); await waitState(s=>s.menu_page==='home','settings back'); await resumeIfPaused();
  await command('audio_volume',{value:0.35,persist:true}); await collect('battery'); const stored=await command('save_checkpoint'); assert(stored.checkpoint_accepted&&stored.checkpoint); assert.equal(stored.inventory.battery,1); assert.equal(stored.saved_inventory.battery,1); report.persistence={before:stored};
  await page.waitForTimeout(1800); await page.reload({waitUntil:'domcontentloaded'}); await page.locator('#play').click(); await page.waitForFunction(()=>window.midnightEngineStarted&&window.midnightRuntimeReady,null,{timeout:180000});
  await waitState(s=>s.checkpoint,'persistent checkpoint discovery'); report.persistence.after=await snapshot(); assert((await snapshot()).invert_y&&!(await snapshot()).subtitles); assert(Math.abs((await snapshot()).ambience_gain-0.35)<0.01,'Persisted mixer value: '+JSON.stringify(report.persistence.after)); await clickButton('Continue'); await waitState(s=>s.active&&s.inventory.battery===1,'continue persistent inventory'); pass('Checkpoint inventory and accessibility settings survive an actual browser reload');
  await page.keyboard.press('Escape'); await waitState(s=>!s.active,'reset preferences pause'); await clickButton('Settings'); await clickButton('Invert mouse Y'); await clickButton('Subtitles'); await page.keyboard.press('Escape'); await waitState(s=>s.menu_page==='home','home before new run');
  await clickButton('New Game'); await waitState(s=>s.menu_page==='new','new run notice'); await clickButton('Begin new shift'); await waitState(s=>s.intro_active,'new opening'); await waitState(s=>s.opening_caption?.length>20,'opening subtitle'); await page.screenshot({path:path.join(reportDir,'opening-cinematic.png')}); await clickButton('Skip intro'); await waitState(s=>s.active&&!s.inventory.battery,'new game clears inventory'); await page.screenshot({path:path.join(reportDir,'objective-hud.png')}); pass('Content notice, captioned opening, skip and New Game use real menu input'); await command('audio_volume',{value:0.7,persist:true});
  assert.equal((await snapshot()).ghost_manifestations,0,'New shift resets prior ghost encounters'); const ghostStart=Date.now(); let naturalGhost; await page.keyboard.down('KeyW'); try { naturalGhost=await waitState(s=>s.ghost_visible&&s.ghost_manifestations===1&&s.ghost_alpha>0.2,'natural first Hollow Nurse encounter',12000); } finally { await page.keyboard.up('KeyW'); } await page.waitForTimeout(80); await page.screenshot({path:path.join(reportDir,'early-ghost-natural.png')}); report.naturalGhost={chapter:naturalGhost.chapter_id,elapsedMs:Date.now()-ghostStart,manifestations:naturalGhost.ghost_manifestations,alpha:naturalGhost.ghost_alpha,position:naturalGhost.position}; pass('The first Hollow Nurse manifestation triggers during ordinary Chapter 1 movement');
  await command('ghost_manifest'); const renderedGhost=await waitState(s=>s.ghost_visible&&s.ghost_alpha>0.65,'centered rendered ghost fixture'); await page.waitForTimeout(250); await page.screenshot({path:path.join(reportDir,'ghost-manifestation-fixture.png')}); report.renderedGhost={fixture:true,alpha:renderedGhost.ghost_alpha,position:renderedGhost.position}; pass('A centered Hollow Nurse fixture renders with translucent material in Chromium');
  await command('storage_failure',{value:true}); const failedSave=await command('save_checkpoint'); assert(!failedSave.checkpoint_accepted&&failedSave.checkpoint&&failedSave.save_error); await command('storage_failure',{value:false}); assert((await command('save_checkpoint')).checkpoint_accepted); pass('Simulated unavailable checkpoint storage retains a session copy and reports failure');
  await page.evaluate(()=>window.__renderViewports={});await command('quality',{value:'Low'});await page.waitForFunction(()=>Object.keys(window.__renderViewports).some(k=>{const [w,h]=k.split('x').map(Number),c=document.querySelector('#canvas');return Math.abs(w-c.width*.65)<=1&&Math.abs(h-c.height*.65)<=1})); assert(Math.abs((await snapshot()).render_scale-0.65)<0.01); await page.evaluate(()=>window.__renderViewports={});await command('quality',{value:'Medium'});await page.waitForFunction(()=>Object.keys(window.__renderViewports).some(k=>{const [w,h]=k.split('x').map(Number),c=document.querySelector('#canvas');return Math.abs(w-c.width*.85)<=1&&Math.abs(h-c.height*.85)<=1})); pass('Low and Medium quality presets apply without reloading or changing progression');
  if(process.argv.includes('--platform-only')) {const audio=await page.evaluate(()=>window.__observedAudio.map(c=>c.state)); assert(audio.includes('running')); assert(!report.failures.length&&!report.missing.length);pass('Platform input, persistent storage and Web Audio checks pass');return;}
  const mediumQualityState=await snapshot();assert(mediumQualityState.shadows_enabled&&mediumQualityState.fog_enabled,'Medium keeps flashlight shadows and regular fog');
  const light=(await snapshot()).flashlight_on; await page.keyboard.press('KeyF'); await waitState(s=>s.flashlight_on!==light,'flashlight toggle'); await page.screenshot({path:path.join(reportDir,'flashlight-off.png')}); await page.keyboard.press('KeyF'); await page.waitForTimeout(180); await page.screenshot({path:path.join(reportDir,'flashlight-on.png')}); pass('Flashlight toggles; shadows and regular fog are configured');
  await page.keyboard.press('Tab'); await waitState(s=>s.ui_mode==='inventory'&&!s.active,'inventory'); await page.keyboard.press('Tab'); await waitState(s=>!s.ui_mode,'close inventory'); await resumeIfPaused(); pass('Tab inventory opens and closes with simulation paused');
  await page.keyboard.press('Escape'); await waitState(s=>!s.active&&!s.ui_mode,'pause'); await page.waitForFunction(()=>!document.pointerLockElement); await resumeIfPaused(); pass('Escape releases pointer lock and pauses safely');
  await collect('evacuation');
  await collect('security_key','drawer');
  await command('door',{door:'Securityoffice'}); await waitState(s=>s.target_name==='Security office','security door ray'); await page.keyboard.press('KeyE'); await waitState(s=>s.flags.security_open,'key unlock'); pass('Real E input collects a key from an animated drawer and unlocks security');
  for(const id of ['incident','restricted','admission','nurse','maintenance']) await collect(id);
  await collect('battery'); await collect('medkit');
  await command('drain'); await page.keyboard.press('Tab'); await waitState(s=>s.ui_mode==='inventory','inventory supply'); await clickButton('Flashlight battery'); await clickButton('Use supply'); await waitState(s=>s.battery===100,'battery use'); await page.keyboard.press('Tab'); await waitState(s=>!s.ui_mode,'supply close'); await resumeIfPaused();
  await command('damage',{amount:45}); await page.keyboard.press('Tab'); await waitState(s=>s.ui_mode==='inventory','medkit inventory'); await clickButton('Medical kit'); await clickButton('Use supply'); await waitState(s=>s.health===100,'medkit healing'); await clickButton('Patient 013 admission'); await waitState(s=>s.ui_mode==='document','review document'); await clickButton('Back to inventory'); await closeModal(); pass('Inventory supplies heal/recharge and collected documents reopen');
  await approach('','keypad'); await page.keyboard.press('KeyE'); await waitState(s=>s.ui_mode==='keypad','keypad');
  for(let i=0;i<4;i++) await clickButton('9'); await clickButton('Confirm'); await waitState(s=>s.keypad_status?.includes('DENIED'),'wrong keypad'); await clickButton('Clear'); await clickRect((await snapshot()).code_entry); await page.keyboard.type('0317'); await page.keyboard.press('Enter'); await waitState(s=>s.flags.ward_unlocked&&s.keypad_status?.includes('GRANTED'),'correct code'); await closeModal(); pass('Keypad pointer buttons reject wrong code and keyboard input unlocks ward 103');
  await approach('access_card'); await page.keyboard.press('KeyE'); await page.waitForTimeout(300); assert(!(await snapshot()).inventory.access_card); await collect('experiment'); await collect('access_card'); await collect('director');
  await page.keyboard.press('Escape'); await waitState(s=>!s.active,'pause for Story So Far'); await clickButton('Story So Far'); const journalState=await waitState(s=>s.journal_visible&&s.journal_documents>0,'journal with discovered evidence'); const jr=journalState.journal_rect; assert(jr.x>=0&&jr.y>=0&&jr.x+jr.width<=journalState.viewport[0]+1&&jr.y+jr.height<=journalState.viewport[1]+1,'Story journal remains inside viewport: '+JSON.stringify(jr)); await page.screenshot({path:path.join(reportDir,'story-journal.png')}); await page.keyboard.press('Escape'); await waitState(s=>!s.journal_visible,'close Story So Far'); report.journal={documents:journalState.journal_documents,rect:jr}; pass('Collected document appears in a viewport-fitted Story So Far panel opened through the pause menu'); await resumeIfPaused();
  const records=await snapshot(); assert.equal(records.documents,8); assert.notEqual(records.enemy_state,'Dormant'); pass('All eight records collect and classified report triggers the enemy before the director card');
  await command('enemy_chase'); await waitState(s=>s.enemy_detection>0,'gradual detection'); await waitState(s=>s.enemy_state==='Chase'&&s.enemy_position[2]>-14.5,'enemy chase',60000); await command('break_sight'); await waitState(s=>s.enemy_state==='Search','lost sight search',60000); pass('Enemy sees, navigates toward the player and searches after occlusion');
  await command('park_enemy');
  for(const spot of [0,5]) {
    await command('hiding',{spot}); await page.waitForTimeout(250); await page.keyboard.press('KeyE');
    const hidden=await waitState(s=>s.hidden&&!s.hiding_transition,'completed hiding entry');
    assert(!hidden.enemy_can_see);
    await page.keyboard.down('KeyW');
    let still;
    try { still=await waitState(s=>s.physics_frame>=hidden.physics_frame+5,'hidden movement physics'); }
    finally { await page.keyboard.up('KeyW'); }
    assert(still.hidden&&!still.hiding_transition);
    assert(Math.hypot(...still.position.map((v,i)=>v-hidden.position[i]))<0.02,'Completed hiding blocks displacement');
    await page.keyboard.press('KeyE'); await waitState(s=>!s.hidden&&!s.hiding_transition,'completed hiding exit');
  }
  pass('Locker and under-bed hiding conceal, block movement and allow safe exit');
  await command('enemy_attack'); await waitState(s=>s.health===68,'enemy damage'); await page.waitForTimeout(800); assert.equal((await snapshot()).health,68); await command('damage',{amount:100}); await waitState(s=>s.ended&&s.ui_mode==='outcome','death'); await page.screenshot({path:path.join(reportDir,'death.png')}); await clickButton('Restart from reception'); await waitState(s=>!s.ended&&s.health===100&&s.enemy_state==='Dormant','death restart'); pass('Enemy attack cooldown, death screen and native restart work');
  await collect('security_key','drawer'); await command('door',{door:'Securityoffice'}); await page.waitForTimeout(150); await page.keyboard.press('KeyE'); await waitState(s=>s.flags.security_open,'replay security'); await collect('incident'); await collect('admission');
  await approach('','keypad'); await page.keyboard.press('KeyE'); await waitState(s=>s.ui_mode==='keypad','replay keypad'); await page.keyboard.type('0317'); await page.keyboard.press('Enter'); await waitState(s=>s.flags.ward_unlocked,'replay code'); await closeModal(); await collect('experiment'); await collect('access_card'); await command('park_enemy'); await collect('fuse','cabinet');
  await approach('','power'); await page.keyboard.press('KeyE'); await waitState(s=>s.flags.fuse_inserted&&!s.flags.power,'fuse installation'); await page.keyboard.press('KeyE'); await waitState(s=>s.flags.power&&s.powered_lights>0,'emergency power');
  await approach('','exit'); await page.keyboard.press('KeyE'); await waitState(s=>s.flags.exit_authorized,'card authorization'); await command('exit_approach'); await page.waitForTimeout(200); await page.keyboard.press('KeyE'); await waitState(s=>Math.abs(s.doors.Emergencyexit.angle)>1.5,'exit door'); await page.keyboard.down('KeyW'); try {await waitState(s=>s.ended&&s.health>0&&s.position[2]<-26.6,'escape completion',12000);} finally {await page.keyboard.up('KeyW');}
  await page.screenshot({path:path.join(reportDir,'escape.png')}); pass('Fuse installation, emergency lighting, card authorization and physical exit completion work');
  const audio = await page.evaluate(()=>window.__observedAudio.map(ctx=>ctx.state)); report.audioContexts=audio; assert(audio.includes('running'),'Web Audio context running after interaction'); pass('Web Audio initializes and runs after user input');
  report.finalState=await snapshot();
  await clickButton('Return to menu'); await waitState(s=>!s.active&&!s.ended,'return to menu'); await page.waitForFunction(()=>!document.pointerLockElement); await page.waitForTimeout(400); await clickButton('Back to browser'); await page.locator('#launcher').waitFor({state:'visible',timeout:10000}); await page.locator('#play').click(); await page.waitForFunction(()=>window.midnightEngineStarted&&window.midnightRuntimeReady,null,{timeout:180000}); await waitState(s=>s.nav_ready,'browser return loads gameplay scene',90000); await resumeIfPaused(); await waitState(s=>s.active,'return from browser launcher'); pass('Return to menu and browser launcher resume without terminating the engine');
  await command('campaign_unlock_all'); let campaignState=await waitState(s=>s.campaign_mode==='campaign','campaign diagnostics enabled');
  for(const [chapter,expected] of [[2,'SURGICAL DEPARTMENT'],[3,'UNDERGROUND MORGUE'],[4,'PROJECT MIDNIGHT'],[5,'BEFORE SUNRISE']]) {
    // Loading a chapter replaces the main scene and its diagnostic bridge. Do
    // not wait for an acknowledgement from the bridge that is being freed.
    const id=++sequence; await page.evaluate(j=>window.midnightProbeCommand(j),JSON.stringify({id,action:'campaign_load_chapter',chapter}));
    let scene=await waitState(s=>s.chapter_id===chapter&&s.campaign_current===chapter&&s.nav_ready,'Chapter '+chapter+' scene and navigation ready',90000);
    scene=await waitState(s=>s.intro_active&&s.opening_caption.includes(expected),'Chapter '+chapter+' cinematic title',15000);
    await page.screenshot({path:path.join(reportDir,'chapter-'+chapter+'-cinematic.png')});
    await page.keyboard.press('Space');
    scene=await waitState(s=>s.active&&!s.intro_active,'Chapter '+chapter+' real skip input');
    const before=scene.position; await page.keyboard.down('KeyW'); let movedChapter; try {movedChapter=await waitState(s=>s.chapter_id===chapter&&Math.hypot(s.position[0]-before[0],s.position[2]-before[2])>0.15,'Chapter '+chapter+' normal movement',10000);} finally {await page.keyboard.up('KeyW');}
    assert(movedChapter.objective_text.includes('HEALTH'),'Chapter '+chapter+' renders objective HUD');
    report.chapters=report.chapters||{}; report.chapters[chapter]={loaded:true,navigation:scene.nav_polygons,cinematic:scene.opening_caption,movement:true};
    pass('Chapter '+chapter+' loads, shows its skippable introduction and responds to keyboard movement');
  }
  const endings=await command('campaign_ending_screens'); assert.equal(endings.ending_presentations.length,4); assert(endings.ending_presentations.every(e=>e.shown&&e.page==='chapter_complete'),JSON.stringify(endings.ending_presentations)); report.endings=endings.ending_presentations; pass('All four ending variants render their distinct Chapter 5 presentation');
  await clickButton('Campaign menu'); await waitState(s=>s.menu_page==='home','final ending returns to campaign menu'); pass('Ending presentation returns to the campaign menu');
  assert.equal(report.missing.length,0,'No failed resources'); assert.equal(report.failures.length,0,'No JavaScript or engine console errors: '+report.failures.join('\n'));
  pass('No critical console errors or missing resources during browser scenarios');
})().catch(error=>{ report.failed=String(error.stack||error); console.error(report.failed); process.exitCode=1; }).finally(async()=>{ if(browser) await browser.close(); for(const server of servers) await new Promise(resolve=>server.close(resolve)); fs.writeFileSync(path.join(reportDir,'summary.json'),JSON.stringify(report,null,2)); console.log('Browser report: '+path.join(reportDir,'summary.json')); });
