// Validate the entire authorized publication before applying filters.
export type Coverage = "released"|"no_data"|"withheld"|"invalid";
type Row = {revision:number;through_time:string;coverage:string};
export type Partition<T> = {coverage:Coverage;revision:number;through_time:string;facts:Map<string,T>};
export function integer(value:unknown):bigint|null {
 return typeof value==="number"&&Number.isSafeInteger(value)||typeof value==="string"&&/^-?\d+$/.test(value) ? BigInt(value as number|string) : null;
}
export function validDay(s:string,monthly:boolean) {
 if(typeof s!=="string"||!/^\d{4}-\d{2}-\d{2}$/.test(s)||(monthly&&!s.endsWith("-01")))return false;
 const d=new Date(s+"T00:00:00Z");
 return Number.isFinite(d.valueOf())&&d.toISOString().slice(0,10)===s;
}
export function partitionRows<T extends Row>(rows:T[],period:(r:T)=>string,grain:(r:T)=>string|null,hasIdentity:(r:T)=>boolean,monthly:boolean) {
 const index=new Map<string,Partition<T>>(), counts=new Map<string,number>();
 for(const r of rows){
  const key=period(r);
  if(!validDay(key,monthly))continue;
  const c:Coverage=r.coverage==="released"||r.coverage==="no_data"||r.coverage==="withheld"?r.coverage:"invalid";
  const p:Partition<T>=index.get(key)??{coverage:c,revision:r.revision,through_time:r.through_time,facts:new Map<string,T>()};
  const count=(counts.get(key)??0)+1;counts.set(key,count);
  const id=grain(r);
  if(!Number.isSafeInteger(r.revision)||r.revision<1||typeof r.through_time!=="string"||!Number.isFinite(Date.parse(r.through_time))
    ||p.coverage!==c||p.revision!==r.revision||p.through_time!==r.through_time
    ||(c==="released"?(id===null||p.facts.has(id)):(hasIdentity(r)||count!==1)))p.coverage="invalid";
  if(c==="released"&&id!==null)p.facts.set(id,r);
  index.set(key,p);
 }
 return index;
}
