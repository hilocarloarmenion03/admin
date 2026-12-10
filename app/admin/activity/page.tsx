import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
type StaffChange={id:string;target_email:string;state:string;requested_at:string;recorded_at:string|null;desired_role:string|null;expected_role:string|null};
type PermissionChange={id:string;email:string;department:string;scope:string;action:string;state:string;requested_at:string;applied_at:string|null};
const departments:Record<string,string>={manga:"Manga & Light Novel",anime:"Anime",merch:"Merchandise"};
const date=(v:string)=>Number.isFinite(Date.parse(v))?new Date(v).toLocaleString("en-PH",{timeZone:"Asia/Manila"}):"Unavailable";
const role=(v:string|null)=>v==="executive"?"Executive":v==="tech_admin"?"Technical Admin":"Unassigned";
const status=(v:string)=>(({pending:"Awaiting action",awaiting_department:"Awaiting department receipt",applied:"Applied",rejected:"Rejected / stale",cancelled:"Cancelled",expired:"Expired"} as Record<string,string>)[v]??v);
export default async function Page({searchParams}:{searchParams:Promise<{kind?:string}>}){
 await requireRole("tech_admin");const db=await createClient();const q=await searchParams;
 const [staff,permissions]=await Promise.all([db.rpc("hq_staff_change_queue"),db.rpc("hq_authority_workspace")]);
 const s=!staff.error&&Array.isArray(staff.data)?staff.data as StaffChange[]:null;
 const p=!permissions.error&&Array.isArray(permissions.data?.requests)?permissions.data.requests as PermissionChange[]:null;
 const entries=[...(s??[]).map(x=>({id:"staff:"+x.id,kind:"staff",subject:x.target_email,detail:role(x.expected_role)+" → "+role(x.desired_role),state:x.state,requested:x.requested_at,confirmed:x.recorded_at,href:"/admin/staff-changes?"+new URLSearchParams({view:x.state==="pending"?"pending":"history",record:x.id})})),...(p??[]).map(x=>({id:"permission:"+x.id,kind:"permissions",subject:x.email,detail:(departments[x.department]??x.department)+" · "+x.action+" "+x.scope.replaceAll("_"," "),state:x.state,requested:x.requested_at,confirmed:x.applied_at,href:"/admin/permissions?"+new URLSearchParams({view:x.state==="pending"?"pending":x.state==="awaiting_department"?"waiting":"history",record:x.id})}))].sort((a,b)=>Date.parse(b.confirmed??b.requested)-Date.parse(a.confirmed??a.requested));
 const kind=q.kind==="staff"||q.kind==="permissions"?q.kind:"all";const visible=entries.filter(x=>kind==="all"||x.kind===kind);
 return <main className="hq-dashboard"><header><h1>Activity</h1><p className="hq-command-note">Recorded access requests and outcomes. This is not a complete system audit log.</p></header>
 <nav className="hq-tabs" aria-label="Activity type">{[["all","All access activity"],["staff","Staff changes"],["permissions","Permission changes"]].map(([v,l])=><Link key={v} scroll={false} href={"/admin/activity?kind="+v} aria-current={v===kind?"page":undefined}>{l}</Link>)}</nav>
 <section className="hq-panel hq-record-workspace"><header><h2>Access request history</h2><Link href="/admin/staff">Manage access →</Link></header>{(!s||!p)&&<p role="alert">Some request history is unavailable.</p>}{visible.length? <div className="hq-table-scroll hq-record-scroll hq-activity-table" role="region" aria-label="Access history" tabIndex={0}><table className="hq-table"><thead><tr><th>Account / change</th><th>Status</th><th>Requested (PHT)</th><th>Recorded outcome (PHT)</th><th>Workspace</th></tr></thead><tbody>{visible.map(x=><tr key={x.id}><td><strong>{x.subject}</strong><div>{x.detail}</div></td><td>{status(x.state)}</td><td>{date(x.requested)}</td><td>{x.confirmed?date(x.confirmed):"Not recorded"}</td><td><Link href={x.href}>View record →</Link></td></tr>)}</tbody></table></div>:<p>{(!s||!p)?"No available matching records.":"No matching access requests."}</p>}</section></main>;
}
