import { requireRole } from "@/lib/auth/authorization";
import WorkspaceShell from "@/app/components/workspace-shell";

export default async function Layout({children}:{children:React.ReactNode}) {
  const member = await requireRole("executive");
  return <WorkspaceShell isExecutive={true} username={member.user.email?.split("@")[0] ?? "Staff"}>{children}</WorkspaceShell>;
}
