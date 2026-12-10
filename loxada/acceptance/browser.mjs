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
   for(const [width,height] of [[320,720],[390,844],[768,1024],[1024,768],[1440,900],[844,390]]){
    await page.setViewportSize({width,height});
    for(const path of role.pages){
     try{
      const res=await page.goto(system.base+path,{waitUntil:"domcontentloaded"});
      await page.locator("h1").first().waitFor({state:"visible"});
      const u=new URL(page.url());
      await page.evaluate(()=>document.fonts.ready);
      const scroll=await page.evaluate(()=>Math.max(document.documentElement.scrollWidth,document.body.scrollWidth)-window.innerWidth);
      const primary = a.system==="hq"?".hq-rev-nav":a.role==="dept_admin"?({manga:".ink-rev-nav",anime:".an-studio-nav",merch:".store-operations-nav"}[a.system]):["reader","subscriber","buyer"].includes(a.role)?({manga:".reader-navigation",anime:".anime-customer-nav",merch:".retail-shop .sp-nav"}[a.system]):null;
      let navOk=true,smallTargets=0,crossRole=false;
      if(primary){
       const nav=page.locator(primary).first();
       const mustShow=a.system==="hq"||a.role==="dept_admin"||path==="/portal"||(a.role==="reader"&&["/portal/library","/portal/orders"].includes(path))||(a.role==="subscriber"&&path==="/portal/plan")||(a.role==="buyer"&&path==="/portal/bag");
       if(mustShow){
        navOk=await nav.isVisible();
        if(navOk){
         const check=await nav.evaluate(el=>{const links=[...el.querySelectorAll(":scope > a,:scope > details > summary")].filter(x=>x.getClientRects().length);return {count:links.length,small:links.filter(x=>{const r=x.getBoundingClientRect();return r.height<43||r.width<24}).length,cross:links.some(x=>/supplier workspace/i.test(x.textContent??""))};});
         navOk=check.count>0;smallTargets=check.small;crossRole=["reader","subscriber","buyer"].includes(a.role)&&check.cross;
        }
       }
      }
      results.push({identity:label,width,height,route:path,pass:!!res?.ok()&&u.origin===system.base&&u.pathname===path&&scroll<=2&&navOk&&smallTargets===0&&!crossRole,overflow:Math.max(0,scroll),navOk,smallTargets,crossRole});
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
