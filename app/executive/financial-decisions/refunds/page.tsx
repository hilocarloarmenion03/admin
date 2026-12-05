import Link from "next/link";
import {randomUUID} from "node:crypto";
import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";

const path="/executive/financial-decisions/refunds";
const name=(d:string)=>d==="manga"?"Manga & Light Novel":d==="anime"?"Anime":d==="merch"?"Merchandise":"Unknown department";
const cents=/^[1-9][0-9]{0,11}$/;
const uuid=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const money=(v:string)=>cents.test(v)?"₱"+(BigInt(v)/BigInt(100)).toLocaleString("en-PH")+"."+String(BigInt(v)%BigInt(100)).padStart(2,"0"):"Unavailable";
const date=(s:string)=>Number.isFinite(Date.parse(s))?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"short",timeZone:"Asia/Manila"}).format(new Date(s))+" PHT":"Unavailable";
const reasons:Record<string,string>={refund_due:"Recorded refund due",ineligible:"Unapplied ineligible charge",duplicate:"Duplicate charge",overcharge_refund_due:"Recorded overcharge"};
const reason=(s:string)=>reasons[s]??"Unknown reason";
type Packet={id:string;assessment_id:string;reason:string;amount_centavos:string;source_digest:string;proposal_evidence_digest:string;review_evidence_digest:string;reviewed_at:string;expires_at:string};
type Entry={id:string;digest:string;packet:Packet};
type Route={department:string;enabled:boolean;fresh:boolean;observed_at:string|null;refunds:Entry[]|null};
type History={id:string;proposal_id:string;department:string;amount_centavos:string;approved:boolean;valid_until:string;reason:string;decision_ref:string;evidence_review_ref:string;recorded_at:string;state:string;remote_at:string|null;outcome:string|null;outcome_checked_at:string|null;admitted_at:string|null;confirmed_at:string|null};
async function save(f:FormData){"use server";await requireRole("executive");
 const s=(k:string)=>String(f.get(k)??"").trim();
 if(!uuid.test(s("id"))||!uuid.test(s("proposal"))||!["manga","anime","merch"].includes(s("department"))||!/^[a-f0-9]{64}$/.test(s("digest"))||!["approve","decline"].includes(s("decision"))||s("confirmed")!=="yes"||!s("reference")||s("reference").length>200||!s("evidence")||s("evidence").length>200)redirect(path+"?result=error");
 const db=await createClient();const {error}=await db.rpc("hq_owner_decide_refund",{p_id:s("id"),p_department:s("department"),p_proposal:s("proposal"),p_digest:s("digest"),p_approved:s("decision")==="approve",p_reference:s("reference"),p_evidence_review:s("evidence")});
 redirect(path+"?result="+(error?"error":"saved"));
}
export default async function Page({searchParams}:{searchParams:Promise<{result?:string}>}){
 await requireRole("executive");const q=await searchParams,db=await createClient();
 const {data,error}=await db.rpc("hq_owner_refund_workspace");
 const w=!error&&data&&Array.isArray(data.routes)&&Array.isArray(data.history)?data as {routes:Route[];history:History[]}:null;
 return <main className="hq-dashboard"><nav><Link href="/executive/financial-decisions">Financial decisions</Link> / Exceptional refunds</nav><h1>Exceptional refunds</h1>
 {q.result&&<p role={q.result==="error"?"alert":"status"}>{q.result==="saved"?"Decision recorded. Awaiting department receipt.":"Unable to record decision. Check authority and current evidence."}</p>}
 {!w?<p role="alert">{error?.code==="42501"?"Verified Owner authority required.":"Refund decisions unavailable."}</p>:<>
 <section className="hq-panel"><header><h2>Department submissions</h2></header>{w.routes.map(r=><div key={r.department} className="hq-staff-request"><h3>{name(r.department)}</h3>{!r.enabled?<p>Refund exchange not enabled.</p>:!r.fresh||!Array.isArray(r.refunds)?<p>Current directory unavailable.</p>:!r.refunds.length?<p>No current reviewed submissions.</p>:r.refunds.map(e=>{const p=e.packet;const prior=w.history.find(x=>x.department===r.department&&x.proposal_id===e.id&&x.state!=="rejected");return <details key={e.id} className="hq-staff-request"><summary><strong>{reason(p.reason)}</strong> · {money(p.amount_centavos)}</summary>
 <dl className="hq-fields"><dt>Proposal</dt><dd style={{overflowWrap:"anywhere"}}>{p.id}</dd><dt>Finance reviewed</dt><dd>{date(p.reviewed_at)}</dd><dt>Expires</dt><dd>{date(p.expires_at)}</dd></dl>
 <details><summary>Evidence fingerprints</summary><dl className="hq-fields"><dt>Source</dt><dd style={{overflowWrap:"anywhere"}}>{p.source_digest}</dd><dt>Amount proposal</dt><dd style={{overflowWrap:"anywhere"}}>{p.proposal_evidence_digest}</dd><dt>Finance review</dt><dd style={{overflowWrap:"anywhere"}}>{p.review_evidence_digest}</dd><dt>Exact submission</dt><dd style={{overflowWrap:"anywhere"}}>{e.digest}</dd></dl></details>
 {prior?<p>Decision already recorded. See history.</p>:<form action={save} className="hq-decision-form"><input type="hidden" name="id" value={randomUUID()}/><input type="hidden" name="department" value={r.department}/><input type="hidden" name="proposal" value={e.id}/><input type="hidden" name="digest" value={e.digest}/>
 <label>Decision<select name="decision" defaultValue="" required><option value="" disabled>Select decision</option><option value="approve">Approve exact amount</option><option value="decline">Decline</option></select></label><label>Verified supporting evidence review reference<input name="evidence" maxLength={200} required/></label><label>Owner decision reference<input name="reference" maxLength={200} required/></label><label className="hq-confirm"><input name="confirmed" type="checkbox" value="yes" required/>I reviewed the permitted supporting evidence, exact amount and authority. This does not transfer money.</label><button>Record decision</button></form>}
 </details>})}</div>)}</section>
 <section className="hq-panel"><header><h2>Decision history</h2></header>{!w.history.length?<p>No decisions recorded.</p>:w.history.map(x=><details key={x.id} className="hq-staff-request"><summary>{name(x.department)} · {money(x.amount_centavos)} · {x.state==="applied"?(x.approved?(x.outcome==="provider_confirmed"?"Provider confirmed":x.outcome==="dispatch_claimed"?"Dispatch claimed":"Approval delivered"):"Decline delivered"):x.state==="rejected"?"Rejected or stale":"Awaiting department"}</summary><dl className="hq-fields"><dt>Reason</dt><dd>{reason(x.reason)}</dd><dt>Decision</dt><dd>{x.approved?"Approved":"Declined"}</dd><dt>Evidence review</dt><dd>{x.evidence_review_ref}</dd><dt>Decision reference</dt><dd>{x.decision_ref}</dd><dt>Recorded</dt><dd>{date(x.recorded_at)}</dd><dt>Validity</dt><dd>{date(x.valid_until)}</dd>{x.remote_at&&<><dt>Department receipt</dt><dd>{date(x.remote_at)}</dd></>}</dl>{x.approved&&x.state==="applied"&&<dl className="hq-fields"><dt>Execution outcome</dt><dd>{x.outcome==="provider_confirmed"?"Provider confirmation recorded":x.outcome==="dispatch_claimed"?"Dispatch claimed; provider confirmation pending":x.outcome==="not_claimed"?"Not claimed at last check":"Not yet observed"}</dd>{x.admitted_at&&<><dt>Dispatch claimed</dt><dd>{date(x.admitted_at)}</dd></>}{x.confirmed_at&&<><dt>Provider confirmation</dt><dd>{date(x.confirmed_at)}</dd></>}{x.outcome_checked_at&&<><dt>Last checked</dt><dd>{date(x.outcome_checked_at)}</dd></>}</dl>}</details>)}</section>
 </>}</main>;
}
