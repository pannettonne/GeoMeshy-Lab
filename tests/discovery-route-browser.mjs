import {chromium,devices} from 'playwright';
import fs from 'node:fs/promises';
const out='captures/route';await fs.mkdir(out,{recursive:true});
const browser=await chromium.launch({args:['--enable-webgl','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const errors=[];const page=await browser.newPage({...devices['iPhone 13'],reducedMotion:'reduce',defaultTimeout:90000});page.on('pageerror',e=>errors.push(String(e)));
try{
 await page.goto(process.env.ROUTE_URL||'http://127.0.0.1:8000/discovery-route.html');
 await page.waitForFunction(()=>window.__routeState?.().ready);
 await page.screenshot({path:out+'/01-world.png'});
 const initial=await page.evaluate(()=>window.__routeState());if(initial.crafted!==5)throw Error('Missing 3Dviz landmarks: '+initial.crafted);
 const pins=page.locator('.pin');if(await pins.count()!==5)throw Error('Missing stages');
 for(let i=1;i<5;i++)if(!(await pins.nth(i).isDisabled()))throw Error('Future stage unlocked');
 const correct=[1,0,1,0,0];
 for(let i=0;i<5;i++){
  await page.locator('#travel').click();await page.locator('#quiz').waitFor({state:'visible'});
  await page.locator('.answer').nth((correct[i]+1)%3).click();
  if(await page.evaluate(()=>window.__routeState().completed)!==i)throw Error('Wrong answer advanced progress');
  await page.locator('.answer').nth(correct[i]).click();
  if(await page.evaluate(()=>window.__routeState().completed)!==i+1)throw Error('Correct answer did not advance');
  if(i===0)await page.screenshot({path:out+'/02-lesson.png'});
  await page.locator('#back').click();await page.waitForFunction(()=>!window.__routeState().traveling);
 }
 await page.reload();await page.waitForFunction(()=>window.__routeState?.().ready);
 const state=await page.evaluate(()=>window.__routeState());if(state.completed!==5)throw Error('Progress not retained');
 await page.screenshot({path:out+'/03-complete.png'});
 await fs.writeFile(out+'/state.json',JSON.stringify({state,errors},null,2));
 if(errors.length)throw Error(errors.join('\n'));
}finally{await browser.close();}
