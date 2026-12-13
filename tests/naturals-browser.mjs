import {chromium,devices} from 'playwright';
import fs from 'node:fs/promises';
const out='captures';await fs.mkdir(out,{recursive:true});
const browser=await chromium.launch({args:['--enable-webgl','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const errors=[];const page=await browser.newPage({...devices['iPhone 13'],defaultTimeout:90000});
page.on('pageerror',e=>errors.push(String(e)));page.on('console',m=>{if(m.type()==='error')errors.push(m.text())});
const state=()=>page.evaluate(()=>window.__naturalsState?.());
try {
 await page.goto(process.env.TEST_URL||'http://127.0.0.1:8000/naturals.html');
 await page.waitForFunction(()=>window.__naturalsState?.().ready,{},{timeout:90000});
 await page.screenshot({path:out+'/01-spawn.png'});
 const initial=await state();
 if(initial.stations.filter(s=>s.visible).length!==4)throw Error('Missing discovery stations');
 let moved=false;for(const id of ['up','right','down','left']){
  const b=page.locator('#'+id);const rect=await b.boundingBox();await page.mouse.move(rect.x+rect.width/2,rect.y+rect.height/2);await page.mouse.down();await page.waitForTimeout(1000);await page.mouse.up();
  const after=await state();if(Math.hypot(after.position[0]-initial.position[0],after.position[2]-initial.position[2])>.2){moved=true;break;}
 }
 await page.screenshot({path:out+'/02-movement.png'});
 if(!moved)throw Error('Character could not move from spawn');
 await page.locator('#reset').click();await page.waitForTimeout(250);const reset=await state();
 if(Math.hypot(reset.position[0]-initial.spawn[0],reset.position[2]-initial.spawn[2])>.05)throw Error('Reset failed');
 await fs.writeFile(out+'/state.json',JSON.stringify({initial,reset,errors},null,2));
 if(errors.length)throw Error(errors.join('\n'));
} finally {await fs.writeFile(out+'/errors.json',JSON.stringify(errors,null,2));await browser.close();}
