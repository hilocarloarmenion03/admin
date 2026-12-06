import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {financeDatasets,releaseRows,permittedAction} from "@/lib/reporting/financial-publication";
import {recordPublication} from "./actions";
import "../../executive/overview.css";
const states:Record<string,string>={ready:"Approved for transfer",queued:"Transfer queued",requested:"Source requested",staged:"Staged for publication",held:"Held — review required",published:"Published"};
const notices:Record<string,string>={queued:"Transfer queued. Publication requires a staged source packet.",requested:"Source request recorded.",staged:"Packet staged; publication remains separate.",published:"Exact approved report revision published.",held:"Report held. No new publication confirmed.",changed:"Permission or status changed. Review the current record.",error:"Unable to record action. Check current delegation and source permission."};
const date=(v:string|null)=>v?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"short",timeZone:"Asia/Manila"}).format(new Date(v))+" PHT":"—";
export default async function Page({searchParams}:{searchParams:Promise<{result?:string;state?:string}>}){
 await requireRole("tech_admin");const q=await searchParams,db=await createClient(),r=await db.rpc("hq_finance_release_workspace");
 const rows=!r.error?releaseRows(r.data):null,filter=["all","ready","queued","requested","staged","held","published"].includes(q.state??"")?q.state!:"all";
 return <main className="hq-dashboard"><nav><Link href="/admin/system-status">System status</Link> / Financial report publication</nav><h1>Financial report publication</h1><p><Link href="/admin/report-publication/source">Check and register department source approvals</Link></p><p>1. Check and register source approval. 2. Queue the exact approved revision for transfer. 3. Publish the staged packet. Executives only see permitted, published reports.</p>
 {q.result&&<p role={["error","changed","held"].includes(q.result)?"alert":"status"}>{notices[q.result]??notices.error}</p>}
 {!rows?<p role="alert">{r.error?.code==="42501"?"Current financial publication delegation required.":"Publication records unavailable."}</p>:<>
 <nav className="hq-tabs" aria-label="Publication status">{["all","ready","staged","held","published"].map(s=><Link href={"/admin/report-publication?state="+s} key={s} aria-current={s===filter?"page":undefined}>{s==="all"?"All":states[s]} ({rows.filter(x=>s==="all"||x.state===s).length})</Link>)}</nav>
 {!rows.some(x=>filter==="all"||x.state===filter)?<div role="status"><p>{rows.length?"No report matches this filter.":"No source-approved revision has been registered for transfer."}</p><Link href={rows.length?"/admin/report-publication":"/admin/report-publication/source"}>{rows.length?"Show all reports":"Check department source approvals"}</Link></div>:rows.filter(x=>filter==="all"||x.state===filter).map(x=>{const op=permittedAction(x,Date.now());return <section className="hq-panel" key={x.id}><header><h2>{financeDatasets[x.dataset]}</h2><strong>{states[x.state]}</strong></header><dl className="hq-fields"><dt>Month</dt><dd>{x.period.slice(0,7)}</dd><dt>Revision</dt><dd>{x.revision}</dd><dt>Source cutoff</dt><dd>{date(x.source_through)}</dd><dt>Permission expires</dt><dd>{date(x.valid_until)}</dd></dl>
 {op&&<form className="hq-decision-form" action={recordPublication}><input type="hidden" name="permission" value={x.id}/><input type="hidden" name="action" value={op}/><label className="hq-confirm"><input type="checkbox" name="confirmed" value="yes" required/>Confirm exact approved revision for {op==="stage"?"transfer":"publication"}.</label><button>{op==="stage"?"Queue transfer":"Publish report"}</button></form>}
 </section>})}</>}</main>;
}
