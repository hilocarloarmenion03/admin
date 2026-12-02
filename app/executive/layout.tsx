import BlankWorkspace from "@/app/components/blank-workspace";
import { requireRole } from "@/lib/auth/authorization";

export default async function Layout() {
  await requireRole("executive");
  return <BlankWorkspace accountType="Executive" />;
}
