import {AccessTabs} from "@/app/components/hq-workspace-tabs";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import StaffDirectory,{type Staff,type Scope} from "./staff-directory";
type Remote={department:string;fresh:boolean;staff:{id:string;email:string;assigned_at:string;scopes:Scope[]}[]};
export default async function StaffWorkspace({permissions=false}:{permissions?:boolean}){
 await requireRole("tech_admin");const db=await createClient();
 const [hq,remote]=await Promise.all([permissions?Promise.resolve(null):db.rpc("hq_staff_inspection"),db.rpc("hq_authority_workspace")]);
 const local=hq&&!hq.error&&Array.isArray(hq.data)?hq.data as Omit<Staff,"department"|"scopes">[]:null;
 const routes=!remote.error&&Array.isArray(remote.data?.routes)?remote.data.routes as Remote[]:[];
 const unavailable=[...(!permissions&&!local?["hq"]:[]),...["manga","anime","merch"].filter(d=>!routes.some(r=>r.department===d&&r.fresh&&Array.isArray(r.staff)))];
 const staff:Staff[]=[...(!permissions?(local??[]).map(s=>({...s,department:"hq",scopes:null})):[]),...routes.filter(r=>r.fresh&&Array.isArray(r.staff)).flatMap(r=>r.staff.map(s=>({id:s.id,email:s.email,role:"dept_admin",confirmed:null,assigned_at:s.assigned_at,department:r.department,scopes:s.scopes})))];
 return <main className="hq-dashboard"><h1>Access</h1><AccessTabs/><StaffDirectory staff={staff} unavailable={unavailable} permissions={permissions}/><p className="hq-command-note">{permissions?"Only managed delegated permissions reported by fresh department directories are shown.":"Staff only; customer and supplier account administration remains with the departments. Verification does not establish whether an account can sign in."}</p></main>;
}
