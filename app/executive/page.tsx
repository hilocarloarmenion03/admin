import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeDirectory,summarizeCases,type Release,type Decision} from "@/lib/reporting/hq-overview";
import {directory} from "./_reports/directory";
export default async function Page(){
 await requireRole("executive");const db=await createClient();
 const [reports,cases]=await Promise.all([db.rpc("hq_report_directory"),db.rpc("hq_opportunities_for_review")]);
 const summary=summarizeDirectory(!reports.error&&Array.isArray(reports.data)?reports.data as Release[]:null);
 const review=summarizeCases(!cases.error&&Array.isArray(cases.data)?cases.data as Decision[]:null);
 return <main className="hq-dashboard"><h1>Overview</h1><div className="hq-kpis"><Link href="/executive/opportunities"><span>Pending decisions</span><strong>{review?.pending??"—"}</strong></Link><Link href="/executive/departments"><span>Published datasets</span><strong>{summary?summary.published+" / "+summary.authorized:"—"}</strong><small>Authorized report scope</small></Link></div>
 <section className="hq-panel"><header><h2>Departments</h2><Link href="/executive/departments">View all</Link></header>{!summary?<p role="alert">Report directory unavailable.</p>:!summary.authorized?<p>No authorized reports.</p>:["Manga & Light Novel","Anime","Merchandise"].map(dept=>{const entries=Object.values(directory).filter(x=>x.department===dept&&summary.groups.has(x.dataset));return entries.length?<div className="hq-dept-row" key={dept}><strong>{dept}</strong><div>{entries.map(x=><Link key={x.dataset} href={x.href}>{x.title}</Link>)}</div></div>:null;})}</section>
 <section className="hq-panel"><header><h2>Needs attention</h2></header><div className="hq-dept-row"><Link href="/executive/opportunities">Pending feasibility reviews</Link><strong>{review?.pending??"Unavailable"}</strong></div><div className="hq-dept-row"><Link href="/executive/departments">Authorized datasets without publication</Link><strong>{summary?summary.authorized-summary.published:"Unavailable"}</strong></div></section></main>;
}
