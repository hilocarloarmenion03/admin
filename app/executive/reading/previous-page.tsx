import { requireRole } from "@/lib/auth/authorization";
import { createClient } from "@/lib/supabase/server";
import Explorer from "../_reports/explorer";
import ReportState from "../_reports/report-state";
import type {ReadingRow} from "./reading-model";

export default async function ReadingPage() {
  await requireRole("executive");
  const db=await createClient();
  const {data,error}=await db.rpc("hq_reading_report");
  const rows:ReadingRow[]=data??[];
  return <main><h1>Manga reading</h1>
    {error||!rows.length?<ReportState href="/executive/reading" kind={error?(error.code==="42501"?"denied":"error"):"empty"}/>:<Explorer subject="reading" rows={rows}/>}
  </main>;
}
