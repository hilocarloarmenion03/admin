// Authenticated, read-only browser acceptance. Install Playwright locally.
// LOXADA_ACCEPTANCE_CREDENTIALS must name a PRIVATE JSON file with the test identities.
// Does not create users or submit business actions. No screenshots, cookies or passwords saved.
import {readFileSync} from "node:fs";
import {chromium} from "playwright";
const config={
 hq:{base:"https://admin-nu-rose.vercel.app",roles:{executive:{home:"/executive",pages:["/executive","/executive/departments","/executive/intelligence","/executive/opportunities","/executive/accounts"],deny:["/admin"]},tech_admin:{home:"/admin",pages:["/admin","/admin/staff","/admin/permissions","/admin/system-status"],deny:["/executive","/executive/financial-decisions"]}}},
 manga:{base:"https://mangalightnovel-da1l.vercel.app",roles:{reader:{home:"/portal",pages:["/portal","/portal/library","/portal/orders","/portal/order-support"],deny:["/admin"]},creator:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/application","/portal/messages"],deny:["/admin"]},publisher:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/supply","/portal/contracts","/portal/settlements"],deny:["/admin"]},dept_admin:{home:"/admin",pages:["/admin","/admin/relations","/admin/orders","/admin/finance-cube"],deny:["/portal"]}}},
 anime:{base:"https://anime-rust-zeta.vercel.app",roles:{subscriber:{home:"/portal",pages:["/portal","/portal/plan"],deny:["/admin"]},licensor:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/supply","/portal/messages","/portal/settlements"],deny:["/admin"]},prime_producer:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/supply","/portal/contracts","/portal/settlements"],deny:["/admin"]},dept_admin:{home:"/admin",pages:["/admin","/admin/rights","/admin/plan-refunds","/admin/finance-cube"],deny:["/portal"]}}},
 merch:{base:"https://merch-three-fawn.vercel.app",roles:{buyer:{home:"/portal",pages:["/portal","/portal/bag","/portal/orders"],deny:["/admin"]},wholesaler:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/supply","/portal/messages","/portal/settlements"],deny:["/admin"]},manufacturer:{home:"/portal",pages:["/portal","/portal/supplier/overview","/portal/supply","/portal/contracts","/portal/settlements"],deny:["/admin"]},dept_admin:{home:"/admin",pages:["/admin","/admin/orders","/admin/inventory","/admin/finance-cube"],deny:["/portal"]}}}
};
const file=process.env.LOXADA_ACCEPTANCE_CREDENTIALS;if(!file)throw Error("Specify a private credential file.");
const accounts=JSON.parse(readFileSync(file,"utf8"));if(!Array.isArray(accounts)||!accounts.length)throw Error("No test accounts provided.");
for(const a of accounts){if(!a||!Object.hasOwn(config,a.system)||!Object.hasOwn(config[a.system].roles,a.role)||typeof a.email!=="string"||typeof a.password!=="string"||!a.email||!a.password)throw Error("Invalid test identity configuration.");}
const browser=await chromium.launch({headless:true});const results=[];
try{
 for(const [i,a] of accounts.entries()){
  const system=config[a.system],role=system.roles[a.role],label=a.system+"/"+a.role+" #"+(i+1);
  const context=await browser.newContext({viewport:{width:1440,height:900}});const page=await context.newPage();page.setDefaultTimeout(15000);
  try{
   await page.goto(system.base+"/login",{waitUntil:"domcontentloaded"});
   await page.locator('input[name="email"]').fill(a.email);await page.locator('input[name="password"]').fill(a.password);
   await page.getByRole("button",{name:"Sign in",exact:true}).click();
   await page.waitForURL(u=>u.origin===system.base&&u.pathname===role.home,{timeout:30000});
   results.push({identity:label,route:"sign-in",pass:true});
   for(const width of [320,768,1440]){
    await page.setViewportSize({width,height:900});
    for(const path of role.pages){
     try{
      const res=await page.goto(system.base+path,{waitUntil:"domcontentloaded"});
      await page.locator("h1").first().waitFor({state:"visible"});
      const u=new URL(page.url());
      const scroll=await page.evaluate(()=>Math.max(document.documentElement.scrollWidth,document.body.scrollWidth)-window.innerWidth);
      results.push({identity:label,width,route:path,pass:!!res?.ok()&&u.origin===system.base&&u.pathname===path&&scroll<=2,overflow:Math.max(0,scroll)});
     }catch{results.push({identity:label,width,route:path,pass:false});}
    }
   }
   for(const path of role.deny){
    try{
     await page.goto(system.base+path,{waitUntil:"domcontentloaded"});
     await page.waitForURL(u=>u.origin===system.base&&u.pathname!==path&&["/login",role.home].includes(u.pathname),{timeout:15000});
     results.push({identity:label,route:"deny "+path,pass:true});
    }catch{results.push({identity:label,route:"deny "+path,pass:false});}
   }
  }catch{results.push({identity:label,route:"sign-in",pass:false});}
  finally{await context.close();}
 }
}finally{await browser.close();}
console.table(results);const passed=results.filter(r=>r.pass).length;console.log(passed+"/"+results.length+" supplied-identity browser checks passed.");if(passed!==results.length)process.exitCode=1;
