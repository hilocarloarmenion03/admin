export const manifestDatasets=["manga_book_sales_monthly","anime_subscriptions_monthly","merch_sales_monthly"] as const;
export type ManifestDataset=typeof manifestDatasets[number];
export type Manifest={state:"approved";dataset:ManifestDataset;period:string;nonce:string;revision:number;digest:string;through:string;approved_at:string;expires_at:string;steward_proof:string;reconciliation_proof:string;disclosure_proof:string};
export type Row={dataset:ManifestDataset;period:string;state:"queued"|"requested"|"approved"|"unavailable"|"error";observed_at:string|null;manifest:Manifest|null;permission_id:string|null;lease_until:string|null;revoked_at:string|null;can_register:boolean};
const uuid=(v:unknown):v is string=>typeof v==="string"&&/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i.test(v);
const digest=(v:unknown):v is string=>typeof v==="string"&&/^[a-f0-9]{64}$/.test(v);
const stamp=(v:unknown):v is string=>typeof v==="string"&&Number.isFinite(Date.parse(v));
export function isDataset(v:unknown):v is ManifestDataset{return manifestDatasets.some(x=>x===v);}
export function closedMonths(now:number):string[]{
 if(!Number.isFinite(now))return [];
 const manila=new Date(now+28800000);return Array.from({length:24},(_,i)=>new Date(Date.UTC(manila.getUTCFullYear(),manila.getUTCMonth()-i-1,1)).toISOString().slice(0,10));
}
export function requestSelection(dataset:unknown,period:unknown,now:number){
 return isDataset(dataset)&&typeof period==="string"&&closedMonths(now).includes(period)?{dataset,period}:null;
}
export function parseWorkspace(raw:unknown):{datasets:ManifestDataset[];rows:Row[]}|null{
 if(!raw||typeof raw!=="object"||Array.isArray(raw))return null;
 const o=raw as {datasets:unknown[];rows:Row[]};
 if(!Array.isArray(o.datasets)||!o.datasets.every(isDataset)||!Array.isArray(o.rows)||o.rows.length>72)return null;
 const datasets=[...new Set(o.datasets)] as ManifestDataset[],seen=new Set<string>();
 for(const r of o.rows){
  if(!r||!isDataset(r.dataset)||!datasets.includes(r.dataset)||typeof r.period!=="string"||!/^\d{4}-(0[1-9]|1[0-2])-01$/.test(r.period)||seen.has(r.dataset+"/"+r.period)||!["queued","requested","approved","unavailable","error"].includes(r.state)||typeof r.can_register!=="boolean"||!(r.observed_at===null||stamp(r.observed_at))||!(r.permission_id===null||uuid(r.permission_id))||!(r.lease_until===null||stamp(r.lease_until))||!(r.revoked_at===null||stamp(r.revoked_at)))return null;
  seen.add(r.dataset+"/"+r.period);
  const m=r.manifest;
  if(r.state==="approved"){
   if(!m||m.state!=="approved"||m.dataset!==r.dataset||m.period!==r.period||!uuid(m.nonce)||!Number.isSafeInteger(m.revision)||m.revision<1||m.revision>2147483647||!digest(m.digest)||!digest(m.steward_proof)||!digest(m.reconciliation_proof)||!digest(m.disclosure_proof)||!stamp(m.through)||!stamp(m.approved_at)||!stamp(m.expires_at)||!stamp(r.observed_at))return null;
  }else if(m!==null)return null;
 }
 return {datasets,rows:o.rows};
}
export function canRegister(r:Row,now:number){
 return Number.isFinite(now)&&r.state==="approved"&&r.can_register&&!r.permission_id&&!!r.manifest&&!!r.observed_at&&Date.parse(r.observed_at)<=now&&Date.parse(r.observed_at)>now-300000&&Date.parse(r.manifest.expires_at)>now;
}
export function registrationInput(raw:Record<string,unknown>,now:number){
 const scope=requestSelection(raw.dataset,raw.period,now);
 const evidence=typeof raw.evidence==="string"?raw.evidence.trim():"";
 return scope&&uuid(raw.nonce)&&digest(raw.digest)&&evidence.length>=1&&evidence.length<=300?{...scope,nonce:raw.nonce,digest:raw.digest,evidence}:null;
}
