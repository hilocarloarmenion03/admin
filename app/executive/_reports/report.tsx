import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import Explorer from "./explorer";
import ReportState from "./report-state";
import type { ReportRow, Subject } from "./model";

import {directory} from "./directory";

export default async function DepartmentReport({subject}:{subject:Subject}) {
  await requireRole("executive");
  const report=directory[subject];
  const client = await createClient();
  const {data,error} = await client.rpc("hq_department_report",{dataset_name:report.dataset});
  const rows: ReportRow[] = data ?? [];
  return <main className="hq-exec-empty"><h1>{report.heading}</h1>
    {error||!rows.length?<ReportState href={report.href} kind={error?(error.code==="42501"?"denied":"error"):"empty"}/>:<Explorer subject={subject} rows={rows}/>}
  </main>;
}
