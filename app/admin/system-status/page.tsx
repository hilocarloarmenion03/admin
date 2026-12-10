import IncidentWorkspace from "./incident-workspace";
import JobMonitor from "./job-monitor";
import SystemFilters from "./system-filters";
import ExportCsv from "@/app/components/export-csv";
import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
type Route={name:string;dataset:string;last_success:string|null;failures:number;state:string};
const datasetDepartments:Record<string,string>={manga_title_engagement_monthly:"manga",manga_book_sales_monthly:"manga",anime_subscriptions_monthly:"anime",merch_sales_monthly:"merch",anime_title_viewing_monthly:"anime",merch_inventory_daily:"merch"};
const departments:Record<string,string>={manga:"Manga & Light Novel",anime:"Anime",merch:"Merchandise",other:"Other"};
const dep=(r:Route)=>datasetDepartments[r.dataset]??"other";
const date=(x:string|null)=>x?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"medium",timeZone:"Asia/Manila"}).format(new Date(x))+" PHT":"Not recorded";
const status=(x:Route)=>x.state==="checked"?"Recently checked":x.state==="retrying"?"Retrying":x.state==="stale"?"Stale":"Not verified";
const key=(r:Route)=>r.name+":"+r.dataset;
const impact:Record<string,string>={"Investigation delivery":"Approved investigation instructions may be delayed.","Owner financial decisions":"Authorized financial decisions may not reach the department.","Proposal intake":"New departmental proposals may not reach Headquarters.","Staff permissions":"Approved access changes may not reach the department."};
export default async function Page({searchParams}:{searchParams:Promise<{view?:string;dataset?:string;department?:string;section?:string;job?:string;route?:string;incident?:string;result?:string}>}){
 await requireRole("tech_admin");const db=await createClient(),q=await searchParams;const section=q.section==="jobs"?"jobs":q.section==="incidents"?"incidents":"sync";
 const [result,finance]=await Promise.all([section==="sync"?db.rpc("hq_technical_operations"):Promise.resolve(null),db.rpc("hq_finance_operator_access")]);
 const info=result&&!result.error&&Array.isArray(result.data?.routes)?result.data as {checked_at:string;routes:Route[]}:null;
 const view=["attention","checked","retrying","stale","unverified"].includes(q.view??"")?q.view!:"all",department=Object.hasOwn(departments,q.department??"")?q.department!:datasetDepartments[q.dataset??""]??"all";
 const shown=(info?.routes??[]).filter(r=>(department==="all"||dep(r)===department)&&(view==="all"||(view==="attention"?r.state!=="checked":view==="unverified"?!["checked","retrying","stale"].includes(r.state):r.state===view))).sort((a,b)=>Number(a.state==="checked")-Number(b.state==="checked")||a.name.localeCompare(b.name));
 const selected=q.route?shown.find(r=>key(r)===q.route):undefined;
 const href=(route?:string)=>"/admin/system-status?"+new URLSearchParams({view,department,...(route?{route}:{})});
 return <main className="hq-dashboard"><h1>Systems</h1><nav className="hq-tabs" aria-label="System views"><Link href="/admin/system-status" aria-current={section==="sync"?"page":undefined}>Synchronization</Link><Link href="/admin/system-status?section=jobs" aria-current={section==="jobs"?"page":undefined}>Scheduled tasks</Link><Link href="/admin/system-status?section=incidents" aria-current={section==="incidents"?"page":undefined}>Incidents</Link>{!finance.error&&finance.data===true&&<Link href="/admin/report-publication">Report publication</Link>}</nav>
 {section==="incidents"?<IncidentWorkspace view={q.view} incident={q.incident} result={q.result}/>:section==="jobs"?<JobMonitor job={q.job}/>:!info?<p role="alert">Synchronization status unavailable. <Link href={href()}>Retry</Link></p>:<section className="hq-panel hq-record-workspace hq-sync-workspace"><SystemFilters view={view} department={department} departments={Object.entries(departments).filter(([d])=>info.routes.some(r=>dep(r)===d)).map(([value,label])=>({value,label}))}/>
 <div className="hq-record-toolbar"><span aria-live="polite">{shown.length} of {info.routes.length} monitored routes</span><small>Snapshot {date(info.checked_at)}</small></div>
 {selected?<div className="hq-record-detail hq-record-scroll" role="region" aria-label="Selected synchronization route" tabIndex={0}><Link href={href()}>← Back to routes</Link><h3>{selected.name} · {departments[dep(selected)]}</h3><dl className="hq-fields"><dt>Status</dt><dd>{status(selected)}</dd><dt>Last recorded success</dt><dd>{date(selected.last_success)}</dd><dt>Recorded failures</dt><dd>{selected.failures}</dd></dl>{selected.state!=="checked"&&<p>{impact[selected.name]??"This exchange may be delayed. Inspect the source and receiving system before taking action."}</p>}<p className="hq-command-note">A recent check does not establish complete delivery or service availability. This view does not trigger a retry.</p><details><summary>Technical route identifier</summary><p>{selected.dataset}</p></details></div>:shown.length?<div className="hq-table-scroll hq-record-scroll" role="region" aria-label="Synchronization routes" tabIndex={0}><table className="hq-table"><thead><tr><th>Process / department</th><th>Status</th><th>Last recorded success</th><th>Failures</th></tr></thead><tbody>{shown.map(r=><tr key={key(r)}><td><Link href={href(key(r))} scroll={false}>{r.name}<small className="hq-inline-meta">{departments[dep(r)]}</small></Link></td><td>{status(r)}</td><td>{date(r.last_success)}</td><td>{r.failures}</td></tr>)}</tbody></table></div>:<p className="hq-empty">No routes match these filters.</p>}
 {!selected&&<details className="hq-secondary-filters"><summary>Diagnostic export</summary><ExportCsv filename="loxada-sync-status.csv" label="Download filtered CSV" rows={[["Checked at (UTC)","Route","Dataset","State","Last success (UTC)","Failures"],...shown.map(x=>[info.checked_at,x.name,x.dataset,x.state,x.last_success,x.failures])]}/></details>}
 </section>}</main>;
}
