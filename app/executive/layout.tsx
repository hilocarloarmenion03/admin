import {requireRole} from "@/lib/auth/authorization";
import HQShell from "@/app/components/second-hq-shell";
export default async function Layout({children}:{children:React.ReactNode}){await requireRole("executive");return <HQShell executive={true}>{children}</HQShell>;}
