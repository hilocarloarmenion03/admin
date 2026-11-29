import Link from "next/link";
import { UsersRound, ArrowUpRight } from "lucide-react";
import { requireRole } from "@/lib/auth/authorization";

export default async function TechnicalDashboard() {
  await requireRole("tech_admin");
  return <main><h1>Technical workspace</h1>
    <Link className="hq-action-card" href="/admin/accounts"><UsersRound aria-hidden/>
      <span><strong>Account access</strong><small>Review headquarters staff counts by role and reporting period.</small></span>
      <ArrowUpRight aria-hidden size={18}/>
    </Link>
  </main>;
}
