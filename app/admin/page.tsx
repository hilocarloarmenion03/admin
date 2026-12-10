import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeTechnicalStaff,summarizeTechnicalOperations} from "@/lib/reporting/hq-overview";
import "../executive/overview.css";

function pendingCount(raw:unknown):number|null{
 if(!Array.isArray(raw)||raw.some(x=>!x||typeof x.state!=="string"||typeof x.can_act!=="boolean"))return null;
 return raw.filter(x=>x.state==="pending"&&x.can_act).length;
}
export default async function Page(){
 await requireRole("tech_admin");
 const db=await createClient();
 const [staff,ops,finance,changes,permissions]=await Promise.all([
  db.rpc("hq_technical_staff"),db.rpc("hq_technical_operations"),db.rpc("hq_finance_operator_access"),
  db.rpc("hq_staff_change_queue"),db.rpc("hq_authority_workspace")
 ]);
 const s=summarizeTechnicalStaff(staff.error?null:staff.data),o=summarizeTechnicalOperations(ops.error?null:ops.data);
 const staffPending=pendingCount(changes.error?null:changes.data);
 const permissionPending=pendingCount(permissions.error?null:permissions.data?.requests);
 const stamp=o?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"short",timeZone:"Asia/Manila"}).format(new Date(o.observed)):null;
 const items=[
  {label:"Synchronization routes needing attention",count:o?.attention??null,href:"/admin/system-status?view=attention",detail:"Stale, retrying or unverified"},
  {label:"Staff changes awaiting your action",count:staffPending,href:"/admin/staff-changes",detail:"Authorized requests you can apply"},
  {label:"Permission changes awaiting your action",count:permissionPending,href:"/admin/permissions",detail:"Authorized department requests"}
 ];
 const unknown=items.some(x=>x.count===null),attention=items.some(x=>x.count!==null&&x.count>0);
 return <main className="hq-dashboard hq-command hq-technical-command">
  <header className="hq-command-head"><div><h1>Technical overview</h1><small>{stamp?"Synchronization snapshot: "+stamp+" PHT":"Synchronization snapshot unavailable"}</small></div></header>
  <section className="hq-panel"><header><h2>Needs attention</h2></header>
   <p role="status" className="hq-command-note">{unknown?"Some work queues could not be verified.":attention?"Review the items requiring your action.":"No actionable requests or synchronization exceptions in these queues."}</p>
   {[...items].sort((a,b)=>Number(b.count!==null&&b.count>0)-Number(a.count!==null&&a.count>0)||Number(b.count===null)-Number(a.count===null)).map(x=><Link className="hq-dept-row" key={x.href} href={x.href}><span><strong>{x.label}</strong><small style={{display:"block",color:"#64748b"}}>{x.detail}</small></span><strong>{x.count===null?"Unavailable":x.count} →</strong></Link>)}
  </section>
  <div className="hq-command-grid">
   <section className="hq-panel"><header><h2>Access management</h2></header>
    {!s?<p role="alert">Staff directory unavailable.</p>:<><div className="hq-dept-row"><span>Assigned HQ accounts</span><strong>{s.total}</strong></div><div className="hq-dept-row"><span>Executive / Technical Admin</span><strong>{s.executives} / {s.technical}</strong></div><Link className="hq-dept-row" href="/admin/staff?verification=pending"><span>Unconfirmed email</span><strong>{s.unconfirmed} →</strong></Link></>}
    <div className="hq-command-actions"><Link href="/admin/staff">Open access →</Link></div>
   </section>
   <section className="hq-panel"><header><h2>System operations</h2></header>
    {!o?<p role="alert">Synchronization status unavailable.</p>:<><div className="hq-dept-row"><span>Checked synchronization routes</span><strong>{o.checked} / {o.routes}</strong></div><div className="hq-dept-row"><span>Scheduled tasks enabled</span><strong>{o.enabled} / {o.jobs}</strong></div>{o.disabled>0&&<div className="hq-dept-row"><span>Disabled scheduled tasks</span><strong>{o.disabled}</strong></div>}<p className="hq-command-note">Task execution and whole-system availability are not measured by these counts.</p></>}
    <div className="hq-command-actions"><Link href="/admin/system-status">Open systems →</Link>{!finance.error&&finance.data===true&&<Link href="/admin/report-publication">Report publication</Link>}</div>
   </section>
  </div><section className="hq-panel"><header><h2>Access history</h2><Link href="/admin/activity">Open activity →</Link></header><p className="hq-command-note">Recorded staff and department permission requests and their outcomes.</p></section>
 </main>;
}
