import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import Explorer from "./explorer";
import type { ReportRow, Subject } from "./model";

export default async function DepartmentReport({subject}:{subject:Subject}) {
  await requireRole("executive");
  const stock = subject==="inventory";
  const client = await createClient();
  const {data,error} = await client.rpc("hq_department_report",{dataset_name:stock?"merch_inventory_daily":"anime_title_viewing_monthly"});
  const rows: ReportRow[] = data ?? [];
  return <main className="hq-exec-empty"><h1>{stock?"Merchandise inventory":"Anime viewing"}</h1>
    {error ? <p role="status">{error.code==="42501" ? "Approved executive access is required for this report." : "Published figures are temporarily unavailable."}</p>
      : rows.length ? <Explorer subject={subject} rows={rows}/> : <p>No approved {stock?"inventory snapshots":"viewing figures"} have been published.</p>}
  </main>;
}
