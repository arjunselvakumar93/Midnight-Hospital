'use strict';
const fs=require('node:fs'),path=require('node:path');
const {createServer}=require('./serve_web.cjs');
const root=path.resolve(__dirname,'..');
const {chromium}=require(path.join(root,'.tools/browser/node_modules/playwright-core'));
(async()=>{
 const argv=process.argv.slice(2),option=(name,fallback)=>{const i=argv.indexOf(name);return i<0?fallback:argv[i+1]};
 let server,browser;
 try{
  let url=option('--url','');
  if(!url){server=createServer(path.join(root,'build/web'));await new Promise(r=>server.listen(0,'127.0.0.1',r));url=`http://127.0.0.1:${server.address().port}/Midnight-Hospital/`;}
  const args=['--enable-webgl','--ignore-gpu-blocklist','--autoplay-policy=user-gesture-required'];
  if(argv.includes('--software'))args.push('--use-angle=swiftshader','--enable-unsafe-swiftshader');
  browser=await chromium.launch({headless:true,executablePath:process.platform==='win32'?'C:/Program Files/Google/Chrome/Application/chrome.exe':undefined,args});
  const page=await browser.newPage({viewport:{width:1280,height:720}});const errors=[];
  page.on('pageerror',e=>errors.push(String(e)));page.on('console',m=>{if(m.type()==='error')errors.push(m.text())});
  const cdp=await page.context().newCDPSession(page);await cdp.send('Network.enable');await cdp.send('Network.setCacheDisabled',{cacheDisabled:true});
  await page.goto(url+(url.includes('?')?'&':'?')+'profile=1');await page.locator('#play').click();
  await page.waitForFunction(()=>window.midnightTimings?.first_frame&&window.midnightEngineStarted,null,{timeout:180000});
  const data=await page.evaluate(()=>({marks:window.midnightTimings,graphics:window.midnightProfile,resources:performance.getEntriesByType('resource').filter(e=>/\.wasm|\.pck/.test(e.name)).map(e=>({name:e.name.split('/').pop(),start:e.startTime,end:e.responseEnd,duration:e.duration,bytes:e.transferSize})),renderer:(()=>{const g=document.querySelector('canvas').getContext('webgl2');const d=g.getExtension('WEBGL_debug_renderer_info');return d?g.getParameter(d.UNMASKED_RENDERER_WEBGL):g.getParameter(g.RENDERER)})()}));
  data.browser=await browser.version();data.errors=errors;data.totalMs=data.marks.first_frame-data.marks.click;
  fs.mkdirSync(path.join(root,'.tools/startup'),{recursive:true});const label=option('--label','profile');fs.writeFileSync(path.join(root,'.tools/startup',label+'.json'),JSON.stringify(data,null,2));
  await page.screenshot({path:path.join(root,'.tools/startup',label+'.png')});console.log(JSON.stringify(data,null,2));if(errors.length)process.exitCode=1;
 }finally{if(browser)await browser.close();if(server)await new Promise(r=>server.close(r));}
})().catch(e=>{console.error(e);process.exitCode=1});
