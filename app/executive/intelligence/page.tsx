import ExportCsv from "@/app/components/export-csv";
import Link from "next/link";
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
 return <main><h1>Business intelligence</h1><p>Use approved department aggregates. Missing or withheld coverage is never treated as zero.</p><nav className="hq-tabs" aria-label="Department scope">{departments.map(d=><Link key={d} href={"/executive/intelligence?"+new URLSearchParams({department:d})} aria-current={d===chosen?"page":undefined}>{d}</Link>)}</nav><section className="hq-panel"><h2>Evidence readiness</h2>{coverage&&<ExportCsv filename="loxada-evidence-readiness.csv" label="Export evidence readiness" rows={[["Department","Dataset","Status","Latest period"],...selected.map(r=>{const v=coverage.groups.get(r.dataset);return [r.department,r.title,!v?"Access required":!v.latest_period?"Awaiting publication":v.coverage??"Unavailable",v?.latest_period??null];})]}/>}{!coverage?<p role="alert">Coverage unavailable. <Link href="/executive/intelligence">Retry</Link></p>:<><p>{selected.filter(r=>allowed.has(r.dataset)).length} of {selected.length} datasets authorized in this scope.</p>{selected.map(r=>{const v=coverage.groups.get(r.dataset);return <div key={r.dataset} className="hq-dept-row"><span>{r.title}</span><strong>{!v?"Access required":!v.latest_period?"Awaiting publication":v.coverage==="withheld"?"Figures withheld":v.coverage==="no_data"?"Verified empty":v.coverage==="released"?"Published":"Coverage unavailable"}{v?.latest_period?" · "+v.latest_period:""}</strong><Link href={v?r.href:"/executive/permissions"}>{v?"Inspect report":"Review access"}</Link></div>})}</>}</section><h2>OLAP explorer</h2>{error?<p role="alert">Report permissions could not be loaded.</p>:!allowed.size?<p>No approved reports are available to your account.</p>:<div className="hq-launch">{selected.filter(r=>allowed.has(r.dataset)).map(r=><Link key={r.dataset} href={r.href}><strong>{r.title}</strong><span>{r.department} · explore published data</span></Link>)}</div>}{series.length>0&&<ExportCsv filename="loxada-approved-monthly-series.csv" label="Export current monthly analysis" rows={[["Department","Metric","Manila month","Value","Availability"],...series.flatMap(s=>s.history.map(h=>[directory[s.subject].department,s.metric,h.month,h.value,h.value===null?"Unavailable or withheld":"Verified"]))]}/>} {series.map(s=><InsightSeries key={s.subject} title={s.title} history={s.history} explore={directory[s.subject].href}/>)}{!series.length&&<section className="hq-note">Forecasts and recommendations require authorized, reconciled monthly measures. No results are invented.</section>}</main>;
}
