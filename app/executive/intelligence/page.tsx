import ExportCsv from "@/app/components/export-csv";
import Link from "@/app/components/workspace-link";
import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import { closedMonths } from "@/lib/insights";
import InsightSeries from "@/app/components/insight-series";
import {summarizeDirectory,type Release} from "@/lib/reporting/hq-overview";
import {directory} from "../_reports/directory";
import {monthlyHistory,type ReportRow} from "../_reports/model";
import {readingHistory,type ReadingRow} from "../reading/reading-model";
const metrics=[{subject:"reading",metric:"read_starts",title:"Manga · reading starts"},{subject:"viewing",metric:"watch_starts",title:"Anime · watch starts"},{subject:"books",metric:"units_delivered",title:"Manga · delivered volumes"},{subject:"subscriptions",metric:"paid_period_starts",title:"Anime · paid periods started"},{subject:"sales",metric:"sold_units",title:"Merchandise · delivered units"}] as const;
export default async function Page({searchParams}:{searchParams:Promise<{department?:string}>}){
 await requireRole("executive");
 const db=await createClient();
 const {data,error}=await db.rpc("hq_report_directory");
 const coverage=summarizeDirectory(!error&&Array.isArray(data)?data as Release[]:null);
 const allowed=new Set<string>(coverage?.groups.keys()??[]);
 const q=await searchParams;const departments=["All departments","Manga & Light Novel","Anime","Merchandise"];const chosen=departments.includes(q.department??"")?q.department!:"All departments";const selected=Object.values(directory).filter(r=>chosen==="All departments"||r.department===chosen);const selectedIds=new Set<string>(selected.map(r=>r.dataset));
 const months=closedMonths();
 const series=await Promise.all(metrics.filter(m=>allowed.has(directory[m.subject].dataset)&&selectedIds.has(directory[m.subject].dataset)).map(async m=>{
  if(m.subject==="reading"){
   const r=await db.rpc("hq_reading_report");
   return {...m,history:readingHistory(!r.error&&Array.isArray(r.data)?r.data as ReadingRow[]:[],months)};
  }
  const r=await db.rpc("hq_department_report",{dataset_name:directory[m.subject].dataset});
  const rows:ReportRow[]=!r.error&&Array.isArray(r.data)?r.data:[];
  return {...m,history:monthlyHistory(rows,m.subject,m.metric,months)};
 }));
 return <main className="hq-dashboard"><header><h1>Performance</h1><p className="hq-command-note">Approved reports and trends · last six closed months, Manila time</p></header>
 <nav className="hq-tabs" aria-label="Department scope">{departments.map(d=><Link key={d} scroll={false} href={"/executive/intelligence?"+new URLSearchParams({department:d})} aria-current={d===chosen?"page":undefined}>{d}</Link>)}</nav>
 {!coverage?<section className="hq-panel" role="alert">Performance unavailable. <Link href="/executive/intelligence">Retry</Link></section>:<>
 <section className="hq-panel"><header><h2>Latest verified performance</h2></header>{!series.length?<p>No authorized monthly series for this scope.</p>:<div className="hq-performance-metrics">{series.map(s=>{const latest=s.history.at(-1);const previous=s.history.at(-2);return <Link key={s.subject} href={directory[s.subject].href} className="hq-work-card"><span>{s.title}</span><strong>{latest?.value==null?"Unavailable":latest.value.toLocaleString("en-PH")}</strong><small>{latest?.month.slice(0,7)}{latest?.value!=null&&previous?.value!=null?" · "+(latest.value-previous.value>0?"+":"")+(latest.value-previous.value).toLocaleString("en-PH")+" vs previous month":""}</small><span>Explore report →</span></Link>})}</div>}</section>
 <section className="hq-panel"><header><h2>Department reports</h2></header>{!selected.length?<p>No reports in this scope.</p>:<div className="hq-performance-metrics">{selected.map(r=>{const v=coverage.groups.get(r.dataset);const status=!v?"Access required":!v.latest_period?"Awaiting publication":v.coverage==="withheld"?"Figures withheld":v.coverage==="no_data"?"Verified empty":v.coverage==="released"?"Published":"Coverage unavailable";return <article className="hq-work-card" key={r.dataset}><strong>{r.title}</strong><small>{r.department}</small><span>{status}{v?.latest_period?" · "+v.latest_period:""}</span>{v?<Link href={r.href}>Open report →</Link>:<Link href="/executive/permissions">Review access →</Link>}</article>})}</div>}</section>
 {series.length>0&&<section className="hq-panel"><header><h2>Trends and analysis</h2></header><p className="hq-command-note">Open a measure to examine changes, forecasts and supporting evidence.</p>{series.map(s=><details className="hq-staff-request" key={s.subject}><summary><strong>{s.title}</strong> · {s.history.filter(h=>h.value!==null).length} / {s.history.length} months verified</summary><InsightSeries title={s.title} history={s.history} explore={directory[s.subject].href}/></details>)}</section>}
 <details className="hq-panel"><summary>Data availability and exports</summary><p>{selected.filter(r=>allowed.has(r.dataset)).length} of {selected.length} reports authorized in this scope. Missing or withheld data is not zero.</p><ExportCsv filename="loxada-evidence-readiness.csv" label="Export report availability" rows={[["Department","Dataset","Status","Latest period"],...selected.map(r=>{const v=coverage.groups.get(r.dataset);return [r.department,r.title,!v?"Access required":!v.latest_period?"Awaiting publication":v.coverage??"Unavailable",v?.latest_period??null];})]}/>{series.length>0&&<ExportCsv filename="loxada-approved-monthly-series.csv" label="Export monthly analysis" rows={[["Department","Metric","Manila month","Value","Availability"],...series.flatMap(s=>s.history.map(h=>[directory[s.subject].department,s.metric,h.month,h.value,h.value===null?"Unavailable or withheld":"Verified"]))]}/>}</details></>}
 </main>;
}
