import {requireRole} from "@/lib/auth/authorization";
import HQShell from "@/app/components/second-hq-shell";
export default async function Layout({children}:{children:React.ReactNode}){await requireRole("tech_admin");return <HQShell executive={false}>{children}</HQShell>;}
