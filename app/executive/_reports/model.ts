export type Subject = "inventory" | "viewing";
export type ReportRow = {
  period: string;
  coverage: "no_data" | "withheld" | "released";
  through_time: string;
  revision: number;
  title_id?: string;
  sku_id?: string;
  warehouse_id?: string;
} & Partial<Record<Quantity, number | string | null>>;

type Quantity = "watch_starts" | "watch_completions" | "watch_seconds" | "title_distinct_viewers" |
  "on_hand" | "reserved" | "quarantined" | "available" | "inventory_value_centavos";
export type Measure = Quantity | "completion_rate";
export const labels: Record<Measure,string> = {
  watch_starts:"Watch starts", watch_completions:"Watch completions", watch_seconds:"Seconds watched",
  title_distinct_viewers:"Distinct viewers", completion_rate:"Completion rate",
  on_hand:"On hand", reserved:"Reserved", quarantined:"Quarantined", available:"Available",
  inventory_value_centavos:"Inventory value (PHP)"
};
export const measures: Record<Subject, Measure[]> = {
  viewing:["watch_starts","watch_completions","watch_seconds","title_distinct_viewers","completion_rate"],
  inventory:["available","on_hand","reserved","quarantined","inventory_value_centavos"]
};

export function calendarPeriods(from: string, through: string, monthly: boolean) {
  const dates: string[] = [];
  const cursor = new Date(from + "T00:00:00Z");
  while (Number.isFinite(cursor.valueOf()) && cursor.toISOString().slice(0,10) <= through) {
    dates.push(cursor.toISOString().slice(0,10));
    if (monthly) cursor.setUTCMonth(cursor.getUTCMonth()+1); else cursor.setUTCDate(cursor.getUTCDate()+1);
  }
  return dates;
}

export function groupKey(day: string, depth: number) {
  if (depth === 0) return day.slice(0,4);
  if (depth === 1) return day.slice(0,4) + " Q" + Math.ceil(Number(day.slice(5,7))/3);
  return depth === 2 ? day.slice(0,7) : day;
}

export function factIndex(rows: ReportRow[], subject: Subject) {
  const index = new Map<string, {coverage: ReportRow["coverage"]; facts: Map<string, ReportRow[]>}>();
  for (const row of rows) {
    const partition = index.get(row.period) ?? {coverage:row.coverage, facts:new Map<string,ReportRow[]>()};
    const member = subject === "inventory" ? row.sku_id : row.title_id;
    if (member) {
      const facts = partition.facts.get(member) ?? [];
      facts.push(row);
      partition.facts.set(member,facts);
    }
    index.set(row.period,partition);
  }
  return index;
}

export function displayValue(index: ReturnType<typeof factIndex>, subject: Subject, days: string[], members: string[],
  warehouses: string[], metric: Measure) {
  if (!days.length) return "Unavailable";
  // Stock is an ending balance on the last selected calendar day, including for totals.
  const dates = subject === "inventory" ? days.slice(-1) : days;
  if (metric === "title_distinct_viewers" && (dates.length !== 1 || members.length !== 1)) return "Unavailable";
  let numerator = BigInt(0), denominator = BigInt(0);
  const quantity = (value: number | string | null | undefined) =>
    typeof value === "number" && Number.isSafeInteger(value) && value >= 0 || typeof value === "string" && /^\d+$/.test(value) ? BigInt(value) : null;
  for (const date of dates) {
    const partition = index.get(date);
    if (!partition) return "Unavailable";
    if (partition.coverage === "withheld") return "Withheld";
    if (partition.coverage !== "released" && partition.coverage !== "no_data") return "Unavailable";
    for (const member of members) {
      const facts = partition.facts.get(member) ?? [];
      if (subject === "inventory" && partition.coverage === "released" &&
        (!facts.length || warehouses.some(id=>!facts.some(row=>row.warehouse_id===id)))) return "Unavailable";
      for (const row of facts) {
        if (warehouses.length && (!row.warehouse_id || !warehouses.includes(row.warehouse_id))) continue;
        const n = quantity(row[metric === "completion_rate" ? "watch_completions" : metric]);
        if (n === null) return "Unavailable";
        numerator += n;
        if (metric === "completion_rate") {
          const starts = quantity(row.watch_starts);
          if (starts === null) return "Unavailable";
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
  if (metric === "inventory_value_centavos") return "₱" + (numerator/BigInt(100)).toLocaleString("en-PH") + "." + (numerator%BigInt(100)).toString().padStart(2,"0");
  return numerator.toLocaleString("en-PH");
}
