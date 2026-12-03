import Link from "next/link";
import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import { closedMonths } from "@/lib/insights";
import InsightSeries from "@/app/components/insight-series";
import {directory} from "../_reports/directory";
import type {ReportRow} from "../_reports/model";
const metrics=[{subject:"books",metric:"units_delivered",title:"Manga · delivered volumes"},{subject:"subscriptions",metric:"paid_period_starts",title:"Anime · paid periods started"},{subject:"sales",metric:"sold_units",title:"Merchandise · delivered units"}] as const;
export default async function Page(){
 await requireRole("executive");
 const db=await createClient();
 const {data,error}=await db.rpc("hq_report_directory");
 const allowed=new Set<string>((Array.isArray(data)?data:[]).map((r:{dataset:string})=>r.dataset));
 const months=closedMonths();
 const series=await Promise.all(metrics.filter(m=>allowed.has(directory[m.subject].dataset)).map(async m=>{
  const r=await db.rpc("hq_department_report",{dataset_name:directory[m.subject].dataset});
  const rows:ReportRow[]=!r.error&&Array.isArray(r.data)?r.data:[];
  return {...m,history:months.map(month=>{const part=rows.filter(row=>row.period===month);if(!part.length||part.some(row=>row.coverage!=="released"&&row.coverage!=="no_data")||new Set(part.map(row=>row.revision)).size!==1||new Set(part.map(row=>row.coverage)).size!==1)return {month,value:null};if(part.every(row=>row.coverage==="no_data"))return {month,value:part.some(row=>row.volume_id||row.offer_id||row.sku_id)?null:0};const facts=part.filter(row=>m.subject==="books"?row.volume_id:m.subject==="subscriptions"?row.offer_id:row.sku_id);const keys=facts.map(row=>m.subject==="books"?JSON.stringify([row.volume_id,row.format]):m.subject==="subscriptions"?row.offer_id:row.sku_id);if(new Set(keys).size!==keys.length)return {month,value:null};const vals=facts.map(row=>{const v=row[m.metric];return typeof v==="number"||typeof v==="string"&&/^\d+$/.test(v)?Number(v):NaN;});const sum=vals.reduce((a,b)=>a+b,0);return {month,value:vals.length&&vals.every(v=>Number.isSafeInteger(v)&&v>=0)&&Number.isSafeInteger(sum)?sum:null};})};
 }));
 return <main><h1>Business intelligence</h1><p>Use approved department aggregates. Missing or withheld coverage is never treated as zero.</p><h2>OLAP explorer</h2>{error?<p role="alert">Report permissions could not be loaded.</p>:!allowed.size?<p>No approved reports are available to your account.</p>:<div className="hq-launch">{Object.values(directory).filter(r=>allowed.has(r.dataset)).map(r=><Link key={r.dataset} href={r.href}><strong>{r.title}</strong><span>{r.department} · explore published data</span></Link>)}</div>}{series.map(s=><InsightSeries key={s.subject} title={s.title} history={s.history} explore={directory[s.subject].href}/>)}{!series.length&&<section className="hq-note">Forecasts and recommendations require authorized, reconciled monthly measures. No results are invented.</section>}</main>;
}
