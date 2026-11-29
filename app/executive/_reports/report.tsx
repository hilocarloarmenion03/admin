import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import Explorer from "./explorer";
import ReportState from "./report-state";
import type { ReportRow, Subject } from "./model";

export default async function DepartmentReport({subject}:{subject:Subject}) {
  await requireRole("executive");
  const stock = subject==="inventory";
  const client = await createClient();
  const {data,error} = await client.rpc("hq_department_report",{dataset_name:stock?"merch_inventory_daily":"anime_title_viewing_monthly"});
  const rows: ReportRow[] = data ?? [];
  return <main className="hq-exec-empty"><h1>{stock?"Merchandise inventory":"Anime viewing"}</h1>
    {error||!rows.length?<ReportState href={stock?"/executive/inventory":"/executive/viewing"} kind={error?(error.code==="42501"?"denied":"error"):"empty"}/>:<Explorer subject={subject} rows={rows}/>}
  </main>;
}
