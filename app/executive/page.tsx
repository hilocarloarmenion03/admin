import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeDirectory,summarizeCases,pathName,type Release,type Decision} from "@/lib/reporting/hq-overview";
import {directory} from "./_reports/directory";
import "./overview.css";
const departments=["Manga & Light Novel","Anime","Merchandise"];
const date=(v:string)=>Number.isFinite(Date.parse(v))?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeZone:"Asia/Manila"}).format(new Date(v)):"Unavailable";
export default async function Page(){
 await requireRole("executive");const db=await createClient();
 const [reports,cases,owner]=await Promise.all([db.rpc("hq_report_directory"),db.rpc("hq_opportunities_for_review"),db.rpc("hq_owner_access")]);
 const summary=summarizeDirectory(!reports.error&&Array.isArray(reports.data)?reports.data as Release[]:null);
 const rows=!cases.error&&Array.isArray(cases.data)?cases.data as Decision[]:null;
 const review=summarizeCases(rows);
 const pending=review&&rows?rows.filter(p=>p.outcome===null).sort((a,b)=>(Date.parse(a.submitted_at)||0)-(Date.parse(b.submitted_at)||0)||a.id.localeCompare(b.id)).slice(0,5):[];
 return <main className="hq-dashboard hq-command"><header className="hq-command-head"><div><p>HEADQUARTERS / EXECUTIVE</p><h1>Company overview</h1></div><Link href="/executive/intelligence">Open intelligence →</Link></header>
 <div className="hq-kpis"><Link href="/executive/opportunities?state=pending"><span>Pending feasibility reviews</span><strong>{review?.pending??"—"}</strong></Link><Link href="/executive/departments"><span>Published datasets</span><strong>{summary?summary.published+" / "+summary.authorized:"—"}</strong><small>Authorized reports</small></Link><Link href="/executive/departments"><span>Awaiting publication</span><strong>{summary?summary.authorized-summary.published:"—"}</strong></Link></div>
 <div className="hq-command-grid"><section className="hq-panel hq-command-cases"><header><h2>Decision queue</h2><Link href="/executive/opportunities?state=pending">All decisions →</Link></header>{!review?<p role="alert">Decision queue unavailable.</p>:!pending.length?<p>No pending feasibility reviews.</p>:pending.map(p=><Link className="hq-command-case" key={p.id} href={"/executive/opportunities?state=pending&case="+encodeURIComponent(p.id)}><strong>{p.subject_ref}</strong><small>{pathName(p.path)} · Rev {p.revision}</small><span>{date(p.submitted_at)}</span></Link>)}<div className="hq-command-actions"><Link href="/executive/disclosure-review">Disclosure review</Link>{!owner.error&&owner.data===true&&<Link href="/executive/financial-decisions">Financial decisions</Link>}</div></section>
 <section className="hq-panel hq-command-reports"><header><h2>Department report coverage</h2><Link href="/executive/departments">All reports →</Link></header>{!summary?<p role="alert">Report directory unavailable.</p>:!summary.authorized?<p>No authorized reports.</p>:departments.map(dept=>{const entries=Object.values(directory).filter(x=>x.department===dept&&summary.groups.has(x.dataset));if(!entries.length)return null;return <article key={dept}><h3>{dept}</h3>{entries.map(x=>{const r=summary.groups.get(x.dataset)!;const published=!!r.latest_period&&["released","no_data"].includes(r.coverage??"");return <Link key={x.dataset} href={x.href}><span>{x.title}</span><small>{published?(r.coverage==="no_data"?"Verified empty · ":"Published · ")+r.latest_period:"Awaiting publication"}</small></Link>})}</article>})}</section></div>
 <section className="hq-panel"><header><h2>Organization</h2><Link href="/executive/accounts">Open staff reports →</Link></header><div className="hq-command-actions"><Link href="/executive/staff-changes">Staff changes</Link><Link href="/executive/permissions">Department permissions</Link></div></section></main>;
}
