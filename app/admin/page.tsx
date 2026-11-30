import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
export default async function TechnicalDashboard() {
  await requireRole("tech_admin");
  redirect("/admin/accounts");
}
