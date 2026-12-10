// Run only against a fresh, isolated demo environment. Node 22+ and psql required.
// Usage: node loxada/demo/seed.mjs manga|anime|merch /path/to/department/repo
import {readFileSync,writeFileSync,mkdtempSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {randomBytes} from "node:crypto";
import {spawnSync} from "node:child_process";
const live=new Set(["zbntqxyjyhnwknjfgucm","tmqtsurxfkbftnijxxot","brwxzsvecdlmnyxpvxdn","tfxsrvmawifmymdhxltw"]);
const roles={manga:["customer","admin","finance","supplier","second-reader"],anime:["customer","admin","finance","supplier"],merch:["customer","admin","finance","supplier"],hq:["executive","technical"]};
const [dept,repo,...packetFiles]=process.argv.slice(2);
function fail(msg){throw new Error(msg);}
if(!Object.hasOwn(roles,dept)||!repo)fail("Specify department and repository directory.");
const ref=process.env.DEMO_PROJECT_REF;
const api=new URL(process.env.DEMO_SUPABASE_URL??"");
const db=new URL(process.env.DEMO_DATABASE_URL??"");
const local=ref==="local";
if(process.env.DEMO_CONFIRM_ISOLATED!=="YES"||!ref||live.has(ref)||[...live].some(r=>api.hostname.includes(r)||db.hostname.includes(r)||decodeURIComponent(db.username).includes(r)))fail("Refusing production or unconfirmed environment.");
if(local){
 if(!["127.0.0.1","localhost"].includes(api.hostname)||!["127.0.0.1","localhost"].includes(db.hostname)||api.protocol!=="http:")fail("Local target must be loopback.");
}else if(!/^[a-z0-9]{20}$/.test(ref)||api.protocol!=="https:"||api.hostname!==ref+".supabase.co"||db.hostname!=="db."+ref+".supabase.co")fail("Demo API and direct database target must match the same dedicated project.");
if(!["postgres:","postgresql:"].includes(db.protocol)||db.pathname!=="/postgres")fail("Expected direct Postgres database.");
const admin=process.env.DEMO_SERVICE_ROLE_KEY,anon=process.env.DEMO_ANON_KEY;
if(!admin||!anon)fail("Supply isolated service-role and anon keys via environment only.");
// SQL is passed on stdin, credentials only in child environment.
function sql(query){
 const env={...process.env,PGHOST:db.hostname,PGPORT:db.port||"5432",PGUSER:decodeURIComponent(db.username),PGPASSWORD:decodeURIComponent(db.password),PGDATABASE:"postgres",PGSSLMODE:local?"disable":"require"};
 delete env.DEMO_SERVICE_ROLE_KEY;delete env.DEMO_ANON_KEY;delete env.DEMO_DATABASE_URL;
 const p=spawnSync("psql",["-X","-qAt","-v","ON_ERROR_STOP=1"],{input:query,encoding:"utf8",env,maxBuffer:16*1024*1024});
 if(p.status!==0)fail("SQL failed; inspect isolated database before retrying. "+(p.stderr??"").slice(0,1500));
 return p.stdout.trim();
}
const guard=dept==="hq"?"(select count(*) from public.staff_roles)+(select count(*) from hq_warehouse.department_batch)+(select count(*) from hq_warehouse.reading_batch)":"(select count(*) from public.staff_roles)+(select count(*) from public.portal_accounts)+(select count(*) from public.supplier_relationships)+"+({manga:"(select count(*) from book_sales.orders)",anime:"(select count(*) from anime_billing.purchases)",merch:"(select count(*) from merch_orders.orders)"})[dept];
if(sql("select (select count(*) from auth.users)+"+guard+";")!=="0")fail("Target is not empty. Use a new isolated database, never erase existing data.");
// No cloned background task may contact a live project during a simulation.
if(sql("select to_regclass('cron.job') is not null;")==="t"&&sql("select count(*) from cron.job where active;")!=="0")fail("Disable all scheduled jobs in the isolated demo database before loading data.");
const script=readFileSync(dept==="hq"?join(repo,"loxada","demo","scenario.rollback.sql"):join(repo,"demo","scenario.rollback.sql"),"utf8");
let packetSetting="";
if(dept==="hq"){
 if(packetFiles.length!==3)fail("HQ requires the three isolated source finance packet files.");
 const files=packetFiles.map(p=>JSON.parse(readFileSync(p,"utf8")));
 if(files.some(f=>f.demo!==true||!["manga","anime","merch"].includes(f.department)||!f.project||live.has(f.project)||!Array.isArray(f.packets)||f.packets.length!==6)||new Set(files.map(f=>f.department)).size!==3)fail("Invalid or non-demo source packet files.");
 const packets=files.flatMap(f=>f.packets);
 packetSetting="set local standard_conforming_strings=on;\nset local loxada.demo.packets=\'"+JSON.stringify(packets).replaceAll("\'","\'\'")+"\';\n";
}
if(!/\brollback;\s*$/i.test(script)||!script.includes("loxada.demo.persist"))fail("Expected reviewed rollback scenario.");
const names=[...roles[dept],...(dept==="hq"?[]:Array.from({length:15},(_,i)=>"history-"+String(i+1).padStart(2,"0")))];
const accounts=[];
const credentialDir=mkdtempSync(join(tmpdir(),"loxada-demo-"));
const credentialPath=join(credentialDir,dept+"-accounts.json");
function save(){writeFileSync(credentialPath,JSON.stringify({project:ref,department:dept,accounts},null,2),{mode:0o600});}
async function apiCall(path,key,body,token){
 const r=await fetch(new URL(path,api),{method:"POST",headers:{apikey:key,Authorization:"Bearer "+(token??key),"Content-Type":"application/json"},body:JSON.stringify(body)});
 if(!r.ok)fail("Demo Auth request failed: "+r.status+" "+path);
 return r.json();
}
try{
 for(const role of names){
  const email="demo-"+dept+"-"+role+"@example.invalid";
  const password=randomBytes(24).toString("base64url")+"Aa1!";
  const user=await apiCall("/auth/v1/admin/users",admin,{email,password,email_confirm:true,app_metadata:{loxada_demo:true}});
  if(!user.id)fail("Auth did not return user ID.");
  accounts.push({role,email,password,id:user.id});save();
  const login=await apiCall("/auth/v1/token?grant_type=password",anon,{email,password});
  if(login.user?.id!==user.id||!login.access_token)fail("Password sign-in verification failed.");
 }
 if(sql("select count(*) from auth.users where raw_app_meta_data->>'loxada_demo'='true';")!==String(names.length))fail("Auth and SQL targets do not match.");
 const seeded=script.replace(/\bbegin;\s*/i,"begin;\nset local loxada.demo.persist='on';\n"+packetSetting).replace(/\brollback;\s*$/i,"commit;\n");
 sql(seeded);
 if(dept!=="hq"){
  const packetText=sql("select coalesce(jsonb_agg(department_transport.finance_month_candidate(m::date,1,statement_timestamp()) order by m),'[]'::jsonb) from generate_series(date_trunc('month',now() at time zone 'Asia/Manila')-interval '6 months',date_trunc('month',now() at time zone 'Asia/Manila')-interval '1 month',interval '1 month') m;");
  const packets=JSON.parse(packetText);
  if(packets.length!==6||packets.some(p=>p?.coverage!=="released"))fail("Seed committed, but source report extraction needs review.");
  writeFileSync(join(credentialDir,dept+"-finance-packets.json"),JSON.stringify({demo:true,department:dept,project:ref,packets},null,2),{mode:0o600});
 }
 console.log("Isolated "+dept+" seeded; verified password sign-in for "+accounts.length+" accounts. Private files: "+credentialDir);
}catch(e){
 console.error("Stopped; no automatic destructive cleanup. Credentials for created accounts, if any: "+credentialPath);
 throw e;
}
