// Read-only production entry and anonymous access checks. Node 22+.
// No credentials, cookies, writes, or email delivery.
const systems=[
 {name:"HQ",base:"https://admin-nu-rose.vercel.app",entry:"/login",roles:null,protected:["/executive","/admin","/executive/financial-decisions","/admin/permissions"]},
 {name:"Manga",base:"https://mangalightnovel-da1l.vercel.app",entry:"/register",roles:["reader","creator","publisher"],protected:["/admin","/portal","/portal/supplier/overview","/portal/orders","/invitation"]},
 {name:"Anime",base:"https://anime-rust-zeta.vercel.app",entry:"/register",roles:["subscriber","licensor"],protected:["/admin","/portal","/portal/supplier/overview","/portal/plan","/invitation"]},
 {name:"Merch",base:"https://merch-three-fawn.vercel.app",entry:"/register",roles:["buyer","wholesaler","manufacturer"],protected:["/admin","/portal","/portal/supplier/overview","/portal/orders","/invitation"]}
];
const results=[];
for(const s of systems){
 for(const path of [s.entry,...s.protected]){
  try{
   const res=await fetch(s.base+path,{redirect:"manual",signal:AbortSignal.timeout(30000)});
   const html=await res.text(),body=html.split("<body>")[1]?.split("<script")[0]??"";
   let ok=false;
   if(path===s.entry){
    const roles=[...body.matchAll(/<option[^>]*value="([^"]+)"[^>]*>/g)].map(x=>x[1]);
    ok=res.status===200&&/<form\b/.test(body)&&(!s.roles||JSON.stringify(roles)===JSON.stringify(s.roles));
   }else{
    const location=res.headers.get("location");
    const headerRedirect=[301,302,303,307,308].includes(res.status)&&location&&new URL(location,s.base).origin===s.base&&new URL(location,s.base).pathname==="/login";
    const streamRedirect=res.status===200&&(/NEXT_REDIRECT;(?:replace|push);\/login(?:[?;])/.test(html)||/http-equiv="refresh" content="[^"]*url=\/login/.test(html));
    ok=!!(headerRedirect||streamRedirect);
   }
   results.push({system:s.name,path,status:res.status,pass:ok});
  }catch(e){results.push({system:s.name,path,pass:false,error:e?.name??"request failed"});}
 }
}
console.table(results);const passed=results.filter(r=>r.pass).length;console.log(passed+"/"+results.length+" anonymous route checks passed.");if(passed!==results.length)process.exitCode=1;
