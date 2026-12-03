import Link from "next/link";
import StaffAccountAnalysis from "@/app/components/staff-account-analysis";
import { loadStaffAccountReport } from "@/lib/reporting/staff-account-data";
import type { StaffReportParams } from "@/lib/reporting/staff-account-model";

export default async function ExecutiveAccountAccess({ searchParams }: { searchParams: Promise<StaffReportParams> }) {
  const [params, report] = await Promise.all([searchParams, loadStaffAccountReport("executive")]);
  return <><div className="hq-panel"><Link href="/executive/staff-changes">Staff changes</Link> · <Link href="/executive/permissions">Department permissions</Link></div><StaffAccountAnalysis path="/executive/accounts" params={params} report={report}/></>;
}
