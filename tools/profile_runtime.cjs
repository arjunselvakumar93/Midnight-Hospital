'use strict';
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {createServer}=require('./serve_web.cjs');
const root=path.resolve(__dirname,'..');
const {chromium}=require(path.join(root,'.tools/browser/node_modules/playwright-core'));
(async()=>{
 let browser,server;
 const report={note:'Rendered engine frames per wall-clock second in a stationary reception view. Headless Chromium, not a full human-play or sustained hardware benchmark.',samples:[]};
 try{
  server=createServer(path.join(root,'build/web-test'));await new Promise(r=>server.listen(0,'127.0.0.1',r));
  const executablePath=process.env.CHROME_PATH||(process.platform==='win32'?'C:/Program Files/Google/Chrome/Application/chrome.exe':undefined);
  browser=await chromium.launch({headless:true,channel:executablePath?undefined:'chromium',executablePath,args:['--enable-webgl','--ignore-gpu-blocklist']});
  const page=await browser.newPage({viewport:{width:1280,height:720}});const errors=[];
  page.on('pageerror',e=>errors.push(String(e)));page.on('console',m=>{if(m.type()==='error')errors.push(m.text())});
  await page.goto(`http://127.0.0.1:${server.address().port}/Midnight-Hospital/`);await page.locator('#play').click();
  await page.waitForFunction(()=>window.midnightEngineStarted&&window.midnightRuntimeReady,null,{timeout:180000});
  const snapshot=()=>page.evaluate(()=>JSON.parse(window.midnightProbeSnapshot||'{}'));
  async function wait(predicate){const end=Date.now()+20000;while(Date.now()<end){const s=await snapshot();if(predicate(s))return s;await page.waitForTimeout(100);}throw Error('Runtime state timeout');}
  async function click(text){const s=await snapshot(),b=s.buttons.find(b=>b.text===text||b.text.includes(text));assert(b,text);await page.mouse.click(b.x+b.width/2,b.y+b.height/2);await page.waitForTimeout(250);}
  await click('New Game');await wait(s=>s.menu_page==='new');await click('Begin new shift');await wait(s=>s.intro_active);
  const state=await snapshot();await click(state.buttons.some(b=>b.text.includes('Skip intro'))?'Skip intro':'Enter hospital');await wait(s=>s.active);
  let id=0;
  async function command(action,value){const current=++id;await page.evaluate(json=>window.midnightProbeCommand(json),JSON.stringify({id:current,action,value}));return wait(s=>s.last_id===current);}
  async function sample(label){const initial=(await snapshot()).frames_drawn;await wait(s=>s.frames_drawn>=initial+5);await page.waitForTimeout(1500);let s=await snapshot(),frames=s.frames_drawn,t=performance.now(),last=t,lastFrame=frames;const readings=[];
   for(let i=0;i<20;i++){await page.waitForTimeout(1000);s=await snapshot();const now=performance.now();readings.push({fps:(s.frames_drawn-lastFrame)*1000/(now-last),drawCalls:s.draw_calls});last=now;lastFrame=s.frames_drawn;}
   report.samples.push({label,seconds:(last-t)/1000,frames:s.frames_drawn-frames,fps:(s.frames_drawn-frames)*1000/(last-t),meanDrawCalls:readings.reduce((a,r)=>a+r.drawCalls,0)/readings.length,readings});
   console.log(JSON.stringify(report.samples.at(-1)));assert(!errors.length,errors.join('\n'));
  }
  await command('quality','Medium');await command('batching',false);await sample('Medium / original furniture');
  await command('batching',true);await sample('Medium / local batches');
  await command('quality','Low');await sample('Low / local batches');
  await command('quality','High');await sample('High / local batches');
  report.browser=await browser.version();report.renderer=await page.evaluate(()=>{const gl=document.querySelector('canvas').getContext('webgl2'),ext=gl.getExtension('WEBGL_debug_renderer_info');return ext?gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER)});
  report.viewport={width:1280,height:720};report.errors=errors;report.geometry=await snapshot();
  fs.mkdirSync(path.join(root,'.tools/runtime-profiles'),{recursive:true});
  await page.screenshot({path:path.join(root,'.tools/runtime-profiles/high.png')});
  fs.writeFileSync(path.join(root,'.tools/runtime-profiles/summary.json'),JSON.stringify(report,null,2));
 }finally{if(browser)await browser.close();if(server)await new Promise(r=>server.close(r));}
})().catch(e=>{console.error(e);process.exitCode=1});
