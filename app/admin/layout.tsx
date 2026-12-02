import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import HQShell from "@/app/components/second-hq-shell";

export default async function Layout({children}:{children:React.ReactNode}) {
  await requireRole("tech_admin");
  const db = await createClient();
  const { data } = await db.rpc("hq_finance_operator_access");
  return <HQShell executive={false} financeOperator={data===true}>{children}</HQShell>;
}
