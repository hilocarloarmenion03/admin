import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {financeDatasets} from "@/lib/reporting/financial-publication";
import {closedMonths,parseWorkspace,canRegister} from "@/lib/reporting/finance-manifest";
import {manageManifest} from "./actions";
import "../../../executive/overview.css";
const labels:Record<string,string>={queued:"Queued for source check",requested:"Awaiting source response",approved:"Source approval verified",unavailable:"No current source approval",error:"Source check not confirmed"};
const notices:Record<string,string>={...labels,registered:"Exact source approval registered. Continue to financial report publication to queue transfer.",existing:"This exact revision is already registered. Check the publication workspace.",changed:"Source approval changed or is no longer fresh. Check again.",held:"Report held for review; no new permission registered."};
const time=(v:string|null)=>v?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"short",timeZone:"Asia/Manila"}).format(new Date(v))+" PHT":"—";
export default async function Page({searchParams}:{searchParams:Promise<{result?:string}>}){
 await requireRole("tech_admin");const q=await searchParams,db=await createClient(),r=await db.rpc("hq_finance_manifest_workspace");
 const w=r.error?null:parseWorkspace(r.data),now=Date.now();
 return <main className="hq-dashboard"><nav><Link href="/admin/report-publication">Financial report publication</Link> / Source approvals</nav><h1>Department source approvals</h1>
 {q.result&&<p role={["error","changed","held"].includes(q.result)?"alert":"status"}>{notices[q.result]??"Action not confirmed."}</p>}
 {!w?<section className="hq-panel" role="alert"><h2>{r.error?.code==="42501"?"Publication delegation required":"Source check records unavailable"}</h2><p>{r.error?.code==="42501"?"A named technical administrator must have active authorization for the exact dataset.":"The source workspace could not be loaded. Try again."}</p><Link href="/admin/report-publication/source">Retry source checks</Link></section>:<>
 <section className="hq-panel"><h2>Check a closed reporting month</h2><form className="hq-decision-form" action={manageManifest}>
 <input type="hidden" name="op" value="request"/><label>Department report<select name="dataset" required>{w.datasets.map(d=><option key={d} value={d}>{financeDatasets[d]}</option>)}</select></label>
 <label>Month (Manila time)<select name="period" required>{closedMonths(now).map(m=><option key={m} value={m}>{m.slice(0,7)}</option>)}</select></label>
 <label className="hq-confirm"><input name="confirmed" type="checkbox" value="yes" required/>Request the currently approved exact source revision.</label><button disabled={!w.datasets.length}>Check source</button></form>
 <p>Source checks do not transfer financial rows. Registration, transfer and publication remain separate.</p></section>
 <section className="hq-panel"><header><h2>Source check history</h2><Link href="/admin/report-publication">Open publication queue</Link></header>
 {!w.rows.length?<p>No source checks have been requested. Select a department and closed month above, after the department Finance Steward approves a source revision.</p>:w.rows.map(x=><article key={x.dataset+"/"+x.period} className="hq-panel">
 <header><h3>{financeDatasets[x.dataset]} · {x.period.slice(0,7)}</h3><strong>{labels[x.state]}</strong></header>
 <p>Last verified: {time(x.observed_at)}</p>{x.state==="unavailable"&&<p role="status">The department must reconcile the closed period and approve a current source revision before HQ can register it. This is not evidence of zero activity.</p>}{x.state==="error"&&<p role="alert">Source verification did not complete. Check the connection and retry; no approval is inferred.</p>}
 {x.permission_id&&<p>{x.revoked_at?"Registered permission revoked":x.lease_until&&Date.parse(x.lease_until)>now?"Registered permission current":"Registered permission unavailable"} · {time(x.lease_until)}</p>}
 {x.manifest&&<><dl className="hq-fields"><dt>Revision</dt><dd>{x.manifest.revision}</dd><dt>Source cutoff</dt><dd>{time(x.manifest.through)}</dd><dt>Source approval expires</dt><dd>{time(x.manifest.expires_at)}</dd></dl>
 <details><summary>Exact manifest and source evidence fingerprints</summary><dl><dt>Packet digest</dt><dd style={{overflowWrap:"anywhere"}}>{x.manifest.digest}</dd><dt>Steward approval</dt><dd style={{overflowWrap:"anywhere"}}>{x.manifest.steward_proof}</dd><dt>Reconciliation</dt><dd style={{overflowWrap:"anywhere"}}>{x.manifest.reconciliation_proof}</dd><dt>Disclosure</dt><dd style={{overflowWrap:"anywhere"}}>{x.manifest.disclosure_proof}</dd></dl></details></>}
 {canRegister(x,now)&&x.manifest&&<form className="hq-decision-form" action={manageManifest}><input name="op" type="hidden" value="register"/><input name="dataset" type="hidden" value={x.dataset}/><input name="period" type="hidden" value={x.period}/><input name="nonce" type="hidden" value={x.manifest.nonce}/><input name="digest" type="hidden" value={x.manifest.digest}/><label>Independent HQ purpose and review evidence<input name="evidence" maxLength={300} required/></label><label className="hq-confirm"><input name="confirmed" value="yes" type="checkbox" required/>Approve this exact source revision, permitted reporting purpose and reviewed disclosure.</label><button>Register for transfer</button></form>}
 {x.state!=="queued"&&x.state!=="requested"&&<form action={manageManifest}><input name="op" type="hidden" value="request"/><input name="dataset" type="hidden" value={x.dataset}/><input name="period" type="hidden" value={x.period}/><input name="confirmed" type="hidden" value="yes"/><button>Check source again</button></form>}
 </article>)}</section></>}
 </main>;
}
