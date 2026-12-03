export type Release = {dataset:string;latest_period:string|null;coverage:"released"|"no_data"|null};
export type Decision = {id:string;path:"manga_to_anime"|"anime_to_merch";subject_ref:string;revision:number;period_start:string;period_end:string;rationale:string;rights_inquiry:string;product_category:string|null;outcome:"investigate"|"return"|"decline"|null;reason:string|null;evidence_ref:string;evidence_revision:number;approval_ref:string;submitted_at:string;source_case:string};
export function summarizeDirectory(rows:Release[]|null){
 if(!rows)return null;
 const groups=new Map<string,Release>();
 for(const row of rows){if(!row||typeof row.dataset!=="string"||groups.has(row.dataset))return null;groups.set(row.dataset,row);}
 return {authorized:groups.size,published:[...groups.values()].filter(r=>r.latest_period&&(r.coverage==="released"||r.coverage==="no_data")).length,groups};
}
export function summarizeCases(rows:Decision[]|null){
 if(!rows)return null;
 const seen=new Set<string>();
 for(const row of rows){if(!row||typeof row.id!=="string"||seen.has(row.id)||![null,"investigate","return","decline"].includes(row.outcome))return null;seen.add(row.id);}
 return {pending:rows.filter(r=>r.outcome===null).length,resolved:rows.filter(r=>r.outcome!==null).length};
}
export const pathName=(path:Decision["path"])=>path==="manga_to_anime"?"Manga → Anime":"Anime → Merchandise";
export const outcomeName=(outcome:Decision["outcome"])=>outcome==="investigate"?"Investigation approved":outcome==="return"?"Returned for information":outcome==="decline"?"Declined":"Pending";
