import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeTechnicalStaff,summarizeTechnicalOperations} from "@/lib/reporting/hq-overview";
import "../executive/overview.css";
export default async function Page(){
 await requireRole("tech_admin");const db=await createClient();
 const [staff,ops,finance]=await Promise.all([db.rpc("hq_technical_staff"),db.rpc("hq_technical_operations"),db.rpc("hq_finance_operator_access")]);
 const s=summarizeTechnicalStaff(staff.error?null:staff.data),o=summarizeTechnicalOperations(ops.error?null:ops.data);
 const stamp=o?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"short",timeZone:"Asia/Manila"}).format(new Date(o.observed)):null;
 return <main className="hq-dashboard hq-command hq-technical-command"><header className="hq-command-head"><div><p>HEADQUARTERS / TECHNICAL</p><h1>Technical overview</h1>{stamp&&<small>Checked {stamp} PHT</small>}</div><Link href="/admin/system-status">System status →</Link></header>
 <div className="hq-kpis"><Link href="/admin/staff"><span>Assigned staff</span><strong>{s?.total??"—"}</strong><small>Headquarters accounts</small></Link><Link href="/admin/staff"><span>Unconfirmed email</span><strong>{s?.unconfirmed??"—"}</strong></Link><Link href="/admin/system-status"><span>Routes needing attention</span><strong>{o?.attention??"—"}</strong><small>Stale, retrying or unverified</small></Link></div>
 <div className="hq-command-grid"><section className="hq-panel"><header><h2>Access administration</h2><Link href="/admin/staff">Staff directory →</Link></header>{!s?<p role="alert">Staff summary unavailable.</p>:<><div className="hq-dept-row"><span>Executive assignments</span><strong>{s.executives}</strong></div><div className="hq-dept-row"><span>Technical assignments</span><strong>{s.technical}</strong></div></>}<div className="hq-command-actions"><Link href="/admin/staff-changes">Staff changes</Link><Link href="/admin/permissions">Department permissions</Link><Link href="/admin/accounts">Assignment analytics</Link></div></section>
 <section className="hq-panel"><header><h2>Synchronization & scheduled work</h2><Link href="/admin/system-status">Inspect status →</Link></header>{!o?<p role="alert">Operational status unavailable.</p>:<><div className="hq-dept-row"><span>Checked routes</span><strong>{o.checked} / {o.routes}</strong></div><div className="hq-dept-row"><span>Enabled scheduled tasks</span><strong>{o.enabled} / {o.jobs}</strong></div><div className="hq-dept-row"><span>Disabled scheduled tasks</span><strong>{o.disabled}</strong></div><p className="hq-command-note">Enabled indicates configuration, not successful execution.</p>{!finance.error&&finance.data===true&&<div className="hq-command-actions"><Link href="/admin/report-publication">Financial report publication</Link></div>}</>}</section></div></main>;
}
