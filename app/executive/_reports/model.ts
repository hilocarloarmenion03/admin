import {partitionRows,integer,validDay} from "./publication.ts";
import type {directory} from "./directory";
export type Subject = Exclude<keyof typeof directory,"reading">;
export type ReportRow = {
  period: string;
  coverage: "no_data" | "withheld" | "released";
  through_time: string;
  revision: number;
  volume_id?: string;
  format?: string;
  offer_id?: string;
  title_id?: string;
  sku_id?: string;
  warehouse_id?: string;
} & Partial<Record<Quantity, number | string | null>>;

type Quantity = "units_delivered" | "earned_sales_centavos" | "sales_credit_centavos" | "cash_refund_centavos" | "paid_period_starts" | "month_end_active" | "recognized_plan_revenue_centavos" | "sold_units" | "returned_units" | "recognized_net_sales_centavos" | "matched_cogs_centavos" | "gross_margin_centavos" |
  "watch_starts" | "watch_completions" | "watch_seconds" | "title_distinct_viewers" |
  "on_hand" | "reserved" | "quarantined" | "available" | "inventory_value_centavos";
export type Measure = Quantity | "completion_rate";
export const labels: Record<Measure,string> = {
  units_delivered:"Delivered units",
  earned_sales_centavos:"Earned item sales (PHP)",
  sales_credit_centavos:"Approved sales credits (PHP)",
  cash_refund_centavos:"Confirmed cash refunds (PHP)",
  paid_period_starts:"Paid periods started",
  month_end_active:"Active plans at month end",
  recognized_plan_revenue_centavos:"Earned service revenue (PHP)",
  sold_units:"Delivered units",
  returned_units:"Inspected return units",
  recognized_net_sales_centavos:"Net item sales (PHP)",
  matched_cogs_centavos:"Matched cost of goods (PHP)",
  gross_margin_centavos:"Gross profit (PHP)",
  watch_starts:"Watch starts", watch_completions:"Watch completions", watch_seconds:"Seconds watched",
  title_distinct_viewers:"Distinct viewers", completion_rate:"Completion rate",
  on_hand:"On hand", reserved:"Reserved", quarantined:"Quarantined", available:"Available",
  inventory_value_centavos:"Inventory value (PHP)"
};
export const measures: Record<Subject, Measure[]> = {
  books:["units_delivered","earned_sales_centavos","sales_credit_centavos","cash_refund_centavos"],
  subscriptions:["paid_period_starts","month_end_active","recognized_plan_revenue_centavos"],
  sales:["sold_units","returned_units","recognized_net_sales_centavos","matched_cogs_centavos","gross_margin_centavos"],
  viewing:["watch_starts","watch_completions","watch_seconds","title_distinct_viewers","completion_rate"],
  inventory:["available","on_hand","reserved","quarantined","inventory_value_centavos"]
};

export function calendarPeriods(from: string, through: string, monthly: boolean) {
  if(!validDay(from,monthly)||!validDay(through,monthly)||from>through)return [];
  const dates: string[] = [];
  const cursor = new Date(from + "T00:00:00Z");
  while (Number.isFinite(cursor.valueOf()) && cursor.toISOString().slice(0,10) <= through && dates.length<732) {
    dates.push(cursor.toISOString().slice(0,10));
    if (monthly) cursor.setUTCMonth(cursor.getUTCMonth()+1); else cursor.setUTCDate(cursor.getUTCDate()+1);
  }
  return dates.at(-1)===through?dates:[];
}

export function groupKey(day: string, depth: number) {
  if (depth === 0) return day.slice(0,4);
  if (depth === 1) return day.slice(0,4) + " Q" + Math.ceil(Number(day.slice(5,7))/3);
  return depth === 2 ? day.slice(0,7) : day;
}

export function memberKey(subject:Subject,row:ReportRow){
  if(subject==="books")return row.volume_id;
  if(subject==="subscriptions")return row.offer_id;
  return subject==="viewing"?row.title_id:row.sku_id;
}

export function factIndex(rows: ReportRow[], subject: Subject) {
 const validId=(s:unknown):s is string=>typeof s==="string"&&s.trim().length>0&&s.length<=160;
 const index=partitionRows(rows,r=>r.period,r=>{
  const key=memberKey(subject,r);
  if(!validId(key))return null;
  if(subject==="books")return r.format==="digital"||r.format==="print"?JSON.stringify([key,r.format]):null;
  if(subject==="inventory")return validId(r.warehouse_id)?JSON.stringify([key,r.warehouse_id]):null;
  return JSON.stringify([key]);
 },r=>[r.volume_id,r.format,r.offer_id,r.title_id,r.sku_id,r.warehouse_id,...measures[subject].filter(m=>m!=="completion_rate").map(m=>r[m as Quantity])].some(v=>v!==null&&v!==undefined),subject!=="inventory");
 return new Map([...index].map(([period,p])=>{
  const facts=new Map<string,ReportRow[]>();
  for(const row of p.facts.values()){
   const key=memberKey(subject,row);
   if(key){const list=facts.get(key)??[];list.push(row);facts.set(key,list);}
  }
  return [period,{...p,facts}] as const;
 }));
}

export function displayValue(index: ReturnType<typeof factIndex>, subject: Subject, days: string[], members: string[],
  warehouses: string[], metric: Measure) {
  if (!days.length || new Set(days).size!==days.length || new Set(members).size!==members.length || new Set(warehouses).size!==warehouses.length || !measures[subject].includes(metric)) return "Unavailable";
  // Stock is an ending balance on the last selected calendar day, including for totals.
  const dates = subject === "inventory" || metric === "month_end_active" ? [...days].sort().slice(-1) : days;
  if (metric === "title_distinct_viewers" && (dates.length !== 1 || members.length !== 1)) return "Unavailable";
  let numerator = BigInt(0), denominator = BigInt(0);
  const quantity = integer;
  for (const date of dates) {
    const partition = index.get(date);
    if (!partition) return "Unavailable";
    if (partition.coverage === "withheld") return "Withheld";
    if (partition.coverage !== "released" && partition.coverage !== "no_data") return "Unavailable";
    if(metric === "title_distinct_viewers" && partition.coverage==="released" && !partition.facts.has(members[0]))return "Unavailable";
    for (const member of members) {
      const facts = partition.facts.get(member) ?? [];
      if ((subject === "inventory" || metric==="month_end_active") && partition.coverage === "released" &&
        (!facts.length || warehouses.some(id=>!facts.some(row=>row.warehouse_id===id)))) return "Unavailable";
      for (const row of facts) {
        const scope=subject==="books"?row.format:row.warehouse_id;
        if (warehouses.length && (!scope || !warehouses.includes(scope))) continue;
        const n = quantity(row[metric === "completion_rate" ? "watch_completions" : metric]);
        if (n === null || n < BigInt(0) && !["recognized_plan_revenue_centavos","recognized_net_sales_centavos","matched_cogs_centavos","gross_margin_centavos"].includes(metric)) return "Unavailable";
        numerator += n;
        if (metric === "completion_rate") {
          const starts = quantity(row.watch_starts);
          if (starts === null || starts<BigInt(0) || n>starts) return "Unavailable";
          denominator += starts;
        }
      }
    }
  }
  if (metric === "completion_rate") {
    if (!denominator) return "N/A";
    const tenths = (numerator * BigInt(1000) + denominator/BigInt(2)) / denominator;
    return (tenths/BigInt(10)) + "." + (tenths%BigInt(10)) + "%";
  }
  if (metric.endsWith("_centavos")) {
    const amount=numerator<BigInt(0)?-numerator:numerator;
    return (numerator<BigInt(0)?"−₱":"₱")+(amount/BigInt(100)).toLocaleString("en-PH")+"."+(amount%BigInt(100)).toString().padStart(2,"0");
  }
  return numerator.toLocaleString("en-PH");
}

export function monthlyHistory(rows:ReportRow[],subject:Exclude<Subject,"inventory">,metric:Quantity,months:string[]){
 const index=factIndex(rows,subject);
 return months.map(month=>{
  const part=index.get(month);
  if(!part||part.coverage==="invalid"||part.coverage==="withheld")return {month,value:null};
  if(part.coverage==="no_data")return {month,value:0};
  let sum=BigInt(0);
  for(const group of part.facts.values())for(const row of group){
   const n=integer(row[metric]);if(n===null||n<BigInt(0))return {month,value:null};sum+=n;
  }
  return {month,value:sum<=BigInt(Number.MAX_SAFE_INTEGER)?Number(sum):null};
 });
}
