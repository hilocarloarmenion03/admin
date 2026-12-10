import {AccessTabs} from "@/app/components/hq-workspace-tabs";
import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import StaffDirectory,{type Staff} from "./staff-directory";
export default async function Page(){
 await requireRole("tech_admin");
 const db=await createClient();const {data,error}=await db.rpc("hq_technical_staff");
 const staff=!error&&Array.isArray(data)?data as Staff[]:null;
 return <main className="hq-dashboard"><h1>Access</h1><AccessTabs/>
 <section className="hq-panel"><header><h2>HQ staff directory</h2></header>{!staff?<p role="alert">Staff directory unavailable. <Link href="/admin/staff">Retry</Link></p>:<StaffDirectory staff={staff}/>}</section></main>;
}
