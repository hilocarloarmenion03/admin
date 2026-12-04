import Link from "next/link";
import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import { closedMonths } from "@/lib/insights";
import InsightSeries from "@/app/components/insight-series";
import {directory} from "../_reports/directory";
import {monthlyHistory,type ReportRow} from "../_reports/model";
import {readingHistory,type ReadingRow} from "../reading/reading-model";
const metrics=[{subject:"reading",metric:"read_starts",title:"Manga · reading starts"},{subject:"viewing",metric:"watch_starts",title:"Anime · watch starts"},{subject:"books",metric:"units_delivered",title:"Manga · delivered volumes"},{subject:"subscriptions",metric:"paid_period_starts",title:"Anime · paid periods started"},{subject:"sales",metric:"sold_units",title:"Merchandise · delivered units"}] as const;
export default async function Page(){
 await requireRole("executive");
 const db=await createClient();
 const {data,error}=await db.rpc("hq_report_directory");
 const allowed=new Set<string>((Array.isArray(data)?data:[]).map((r:{dataset:string})=>r.dataset));
 const months=closedMonths();
 const series=await Promise.all(metrics.filter(m=>allowed.has(directory[m.subject].dataset)).map(async m=>{
  if(m.subject==="reading"){
   const r=await db.rpc("hq_reading_report");
   return {...m,history:readingHistory(!r.error&&Array.isArray(r.data)?r.data as ReadingRow[]:[],months)};
  }
  const r=await db.rpc("hq_department_report",{dataset_name:directory[m.subject].dataset});
  const rows:ReportRow[]=!r.error&&Array.isArray(r.data)?r.data:[];
  return {...m,history:monthlyHistory(rows,m.subject,m.metric,months)};
 }));
 return <main><h1>Business intelligence</h1><p>Use approved department aggregates. Missing or withheld coverage is never treated as zero.</p><h2>OLAP explorer</h2>{error?<p role="alert">Report permissions could not be loaded.</p>:!allowed.size?<p>No approved reports are available to your account.</p>:<div className="hq-launch">{Object.values(directory).filter(r=>allowed.has(r.dataset)).map(r=><Link key={r.dataset} href={r.href}><strong>{r.title}</strong><span>{r.department} · explore published data</span></Link>)}</div>}{series.map(s=><InsightSeries key={s.subject} title={s.title} history={s.history} explore={directory[s.subject].href}/>)}{!series.length&&<section className="hq-note">Forecasts and recommendations require authorized, reconciled monthly measures. No results are invented.</section>}</main>;
}
