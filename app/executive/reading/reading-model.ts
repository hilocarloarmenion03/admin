import {partitionRows,integer} from "../_reports/publication.ts";
export type ReadingRow = {
  month: string;
  revision: number;
  through_time: string;
  coverage: "released" | "no_data" | "withheld";
  work_id: string | null;
  read_starts: number | null;
  read_completions: number | null;
  title_distinct_readers: number | null;
};
export type Measure = "read_starts" | "read_completions" | "title_distinct_readers" | "completion_rate";

export function monthsBetween(from: string, to: string) {
  const result: string[] = [];
  if (!/^\d{4}-\d{2}$/.test(from) || !/^\d{4}-\d{2}$/.test(to)) return result;
  const cursor = new Date(from + "-01T00:00:00Z");
  while (Number.isFinite(cursor.valueOf()) && cursor.toISOString().slice(0,7) <= to && result.length < 25) {
    result.push(cursor.toISOString().slice(0,7));
    cursor.setUTCMonth(cursor.getUTCMonth() + 1);
  }
  return result;
}

export function readingIndex(rows: ReadingRow[]) {
 const index=partitionRows(rows,r=>r.month,r=>typeof r.work_id==="string"&&r.work_id.trim().length>0&&r.work_id.length<=160?r.work_id:null,r=>[r.work_id,r.read_starts,r.read_completions,r.title_distinct_readers].some(v=>v!==null&&v!==undefined),true);
 return new Map([...index].map(([month,p])=>[month.slice(0,7),{...p,works:p.facts}] as const));
}
export function readingValue(index: ReturnType<typeof readingIndex>, months: string[], works: string[], measure: Measure) {
 if(!months.length||new Set(months).size!==months.length||new Set(works).size!==works.length)return "Unavailable";
 if(measure==="title_distinct_readers"&&(months.length!==1||works.length!==1))return "Unavailable";
 let total=BigInt(0),denominator=BigInt(0);
 for(const month of months){
  const entry=index.get(month);
  if(!entry||entry.coverage==="invalid")return "Unavailable";
  if(entry.coverage==="withheld")return "Withheld";
  if(measure==="title_distinct_readers"&&entry.coverage==="released"&&!entry.works.has(works[0]))return "Unavailable";
  for(const work of works){
   const row=entry.works.get(work);
   if(!row)continue;
   const n=integer(row[measure==="completion_rate"?"read_completions":measure]);
   if(n===null||n<BigInt(0))return "Unavailable";
   total+=n;
   if(measure==="completion_rate"){
    const starts=integer(row.read_starts);
    if(starts===null||starts<BigInt(0)||n>starts)return "Unavailable";
    denominator+=starts;
   }
  }
 }
 if(measure==="completion_rate"){
  if(!denominator)return "N/A";
  const tenths=(total*BigInt(1000)+denominator/BigInt(2))/denominator;
  return (tenths/BigInt(10))+"."+(tenths%BigInt(10))+"%";
 }
 return total.toLocaleString("en-PH");
}

export function readingHistory(rows:ReadingRow[],months:string[]){
 const index=readingIndex(rows);
 return months.map(month=>{
  const part=index.get(month.slice(0,7));
  if(!part||part.coverage==="invalid"||part.coverage==="withheld")return {month,value:null};
  if(part.coverage==="no_data")return {month,value:0};
  let sum=BigInt(0);
  for(const row of part.works.values()){const n=integer(row.read_starts);if(n===null||n<BigInt(0))return {month,value:null};sum+=n;}
  return {month,value:sum<=BigInt(Number.MAX_SAFE_INTEGER)?Number(sum):null};
 });
}
