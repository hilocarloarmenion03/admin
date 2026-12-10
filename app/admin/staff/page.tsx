import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import StaffDirectory,{type Staff} from "./staff-directory";
export default async function Page(){
 await requireRole("tech_admin");
 const db=await createClient();const {data,error}=await db.rpc("hq_technical_staff");
 const staff=!error&&Array.isArray(data)?data as Staff[]:null;
 return <main className="hq-dashboard"><h1>Staff access</h1>
 <section className="hq-panel"><header><h2>Manage access</h2></header><div className="hq-command-actions"><Link href="/admin/staff-changes">Authorized staff changes →</Link><Link href="/admin/permissions">Department permissions →</Link><Link href="/admin/accounts">Assignment analytics →</Link></div></section>
 <section className="hq-panel"><header><h2>HQ staff directory</h2></header>{!staff?<p role="alert">Staff directory unavailable. <Link href="/admin/staff">Retry</Link></p>:<StaffDirectory staff={staff}/>}</section></main>;
}
