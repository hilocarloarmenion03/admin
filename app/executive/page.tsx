import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeDirectory,summarizeCases,pathName,type Release,type Decision} from "@/lib/reporting/hq-overview";
import {directory} from "./_reports/directory";
import "./overview.css";
const departments=["Manga & Light Novel","Anime","Merchandise"];
const date=(v:string)=>Number.isFinite(Date.parse(v))?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeZone:"Asia/Manila"}).format(new Date(v)):"Unavailable";
export default async function Page(){
 await requireRole("executive");const db=await createClient();
 const [reports,cases,owner,disclosures]=await Promise.all([db.rpc("hq_report_directory"),db.rpc("hq_opportunities_for_review"),db.rpc("hq_owner_access"),db.rpc("disclosure_review_queue")]);
 const summary=summarizeDirectory(!reports.error&&Array.isArray(reports.data)?reports.data as Release[]:null);
 const rows=!cases.error&&Array.isArray(cases.data)?cases.data as Decision[]:null;
 const review=summarizeCases(rows);
 const pending=review&&rows?rows.filter(p=>p.outcome===null).sort((a,b)=>(Date.parse(a.submitted_at)||0)-(Date.parse(b.submitted_at)||0)||a.id.localeCompare(b.id)).slice(0,5):[];
 const canDisclose=!disclosures.error&&Array.isArray(disclosures.data);
 const pendingDisclosure=canDisclose?disclosures.data.filter((x:{can_approve?:boolean})=>x.can_approve===true).length:null;
 const canOwner=!owner.error&&owner.data===true;
 return <main className="hq-dashboard hq-command"><header className="hq-command-head"><div><h1>Company overview</h1><small>Decisions, departmental performance and follow-up</small></div></header>
 <section className="hq-panel hq-command-cases"><header><h2>Needs your decision</h2><Link href="/executive/opportunities">Open decisions →</Link></header>
 <Link className="hq-dept-row" href="/executive/opportunities?state=pending"><span>Business opportunities awaiting review</span><strong>{review?.pending??"Unavailable"} →</strong></Link>
 {canDisclose&&<Link className="hq-dept-row" href="/executive/disclosure-review"><span>Disclosures awaiting your approval</span><strong>{pendingDisclosure} →</strong></Link>}
 {canOwner&&<Link className="hq-dept-row" href="/executive/financial-decisions"><span>Owner financial decisions</span><strong>Review →</strong></Link>}
 {!review?<p role="alert">Opportunity queue unavailable.</p>:pending.length>0&&<div><h3 className="hq-command-note">Oldest pending opportunities</h3>{pending.map(p=><Link className="hq-command-case" key={p.id} href={"/executive/opportunities?state=pending&case="+encodeURIComponent(p.id)}><strong>{p.subject_ref}</strong><small>{pathName(p.path)} · Revision {p.revision}</small><span>{date(p.submitted_at)}</span></Link>)}</div>}</section>
 <section className="hq-panel"><header><h2>Department performance</h2><Link href="/executive/intelligence">All performance →</Link></header>{!summary?<p role="alert">Report availability could not be verified.</p>:<div className="hq-performance-metrics">{departments.map(dept=>{const entries=Object.values(directory).filter(x=>x.department===dept);const available=entries.filter(x=>summary.groups.has(x.dataset));const released=available.filter(x=>{const r=summary.groups.get(x.dataset);return r?.latest_period&&["released","no_data"].includes(r.coverage??"");}).length;return <Link className="hq-work-card" key={dept} href={"/executive/intelligence?"+new URLSearchParams({department:dept})}><strong>{dept}</strong><span>{released} / {available.length} authorized reports with figures or verified empty coverage</span><small>{available.length?available.map(x=>x.title).join(" · "):"No authorized reports"}</small><span>View performance →</span></Link>})}</div>}</section>
 <div className="hq-command-grid"><section className="hq-panel"><header><h2>Decision follow-up</h2></header>{review?<Link className="hq-dept-row" href="/executive/opportunities?state=investigations"><span>Approved feasibility investigations</span><strong>{review.investigations} →</strong></Link>:<p role="alert">Investigation records unavailable.</p>}{review&&<p className="hq-command-note">Approval is not confirmation of execution. Open a case for its latest confirmed milestones.</p>}<div className="hq-command-actions"><Link href="/executive/opportunities?state=resolved">Review decision history →</Link></div></section>
 <section className="hq-panel"><header><h2>Organization</h2></header><div className="hq-command-actions"><Link href="/executive/accounts">Staff overview</Link><Link href="/executive/staff-changes">Staff authorizations</Link><Link href="/executive/permissions">Department permissions</Link><Link href="/executive/demo-catalog">Classroom catalog</Link></div></section></div></main>;
}
