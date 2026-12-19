// Renders the Zaeelink logo set from logo.html. Usage: node tool/logo/render.js <outdir>
const {chromium}=require('playwright');const path=require('path');
(async()=>{const out=process.argv[2]||path.join(__dirname,'..','..','store');const b=await chromium.launch();const p=await b.newPage({viewport:{width:2000,height:1000}});
await p.goto('file://'+path.join(__dirname,'logo.html'));await p.waitForTimeout(800);
for(const [id,name] of [['main','zaeelink-logo-dark.png'],['light','zaeelink-logo-light.png'],['square','zaeelink-logo-square.png'],['feature','zaeelink-feature-graphic-1024x500.png']]){
 await p.locator('#'+id).screenshot({path:path.join(out,name)});}
await b.close();console.log('done');})();
