export type Release = {dataset:string;latest_period:string|null;coverage:"released"|"no_data"|"withheld"|null};
export type Decision = {id:string;path:"manga_to_anime"|"anime_to_merch";subject_ref:string;revision:number;period_start:string;period_end:string;rationale:string;rights_inquiry:string;product_category:string|null;outcome:"investigate"|"return"|"decline"|null;reason:string|null;evidence_ref:string;evidence_revision:number;approval_ref:string;submitted_at:string;source_case:string};
export function summarizeDirectory(rows:Release[]|null){
 if(!rows)return null;
 const groups=new Map<string,Release>();
 for(const row of rows){if(!row||typeof row.dataset!=="string"||groups.has(row.dataset))return null;groups.set(row.dataset,row);}
 return {authorized:groups.size,published:[...groups.values()].filter(r=>r.latest_period&&(r.coverage==="released"||r.coverage==="no_data"||r.coverage==="withheld")).length,withheld:[...groups.values()].filter(r=>r.latest_period&&r.coverage==="withheld").length,groups};
}
export function summarizeCases(rows:Decision[]|null){
 if(!rows)return null;
 const seen=new Set<string>();
 for(const row of rows){if(!row||typeof row.id!=="string"||seen.has(row.id)||![null,"investigate","return","decline"].includes(row.outcome))return null;seen.add(row.id);}
 return {pending:rows.filter(r=>r.outcome===null).length,resolved:rows.filter(r=>r.outcome!==null).length,investigations:rows.filter(r=>r.outcome==="investigate").length};
}
export const pathName=(path:Decision["path"])=>path==="manga_to_anime"?"Manga → Anime":"Anime → Merchandise";
export const outcomeName=(outcome:Decision["outcome"])=>outcome==="investigate"?"Investigation approved":outcome==="return"?"Returned for information":outcome==="decline"?"Declined":"Pending";

export type TechStaff={id:string;role:"executive"|"tech_admin";confirmed:boolean};
export type TechOperations={checked_at:string;routes:{name:string;dataset:string;state:string;failures:number}[];jobs:{name:string;active:boolean}[]};
export function summarizeTechnicalStaff(raw:unknown){
 if(!Array.isArray(raw))return null;
 const ids=new Set<string>();
 for(const row of raw){if(!row||typeof row.id!=="string"||!row.id||ids.has(row.id)||!["executive","tech_admin"].includes(row.role)||typeof row.confirmed!=="boolean")return null;ids.add(row.id);}
 const staff=raw as TechStaff[];
 return {total:staff.length,unconfirmed:staff.filter(s=>!s.confirmed).length,executives:staff.filter(s=>s.role==="executive").length,technical:staff.filter(s=>s.role==="tech_admin").length};
}
export function summarizeTechnicalOperations(raw:unknown){
 if(!raw||typeof raw!=="object"||Array.isArray(raw))return null;
 const x=raw as TechOperations;
 if(typeof x.checked_at!=="string"||!Number.isFinite(Date.parse(x.checked_at))||!Array.isArray(x.routes)||!Array.isArray(x.jobs))return null;
 const routes=new Set<string>(),jobs=new Set<string>();
 for(const r of x.routes){if(!r||typeof r.name!=="string"||typeof r.dataset!=="string"||!["checked","retrying","stale","unverified"].includes(r.state)||!Number.isSafeInteger(r.failures)||r.failures<0)return null;const k=JSON.stringify([r.name,r.dataset]);if(routes.has(k))return null;routes.add(k);}
 for(const j of x.jobs){if(!j||typeof j.name!=="string"||jobs.has(j.name)||typeof j.active!=="boolean")return null;jobs.add(j.name);}
 return {observed:x.checked_at,routes:x.routes.length,checked:x.routes.filter(r=>r.state==="checked").length,attention:x.routes.filter(r=>r.state!=="checked").length,jobs:x.jobs.length,enabled:x.jobs.filter(j=>j.active).length,disabled:x.jobs.filter(j=>!j.active).length};
}
