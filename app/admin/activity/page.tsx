import Link from "@/app/components/workspace-link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import AuditFilters,{type Filters} from "./audit-filters";
type Event={department:string;id:string;occurred_at:string;actor_id:string|null;actor_role:string;resource:string;operation:string;target_id:string|null;previous_state:string|null;new_state:string|null};
type Route={department:string;last_success:string|null;failures:number};
const departments:Record<string,string>={hq:"Headquarters",manga:"Manga & Light Novel",anime:"Anime",merch:"Merchandise"};
const roles:Record<string,string>={executive:"Executive",tech_admin:"Technical Admin",dept_admin:"Department Admin",creator:"Author",publisher:"Publisher",reader:"Reader",licensor:"Licensor",prime_producer:"Prime Producer",subscriber:"Subscriber",buyer:"Buyer",manufacturer:"Manufacturer / Commission",wholesaler:"Wholesaler",system_or_unattributed:"System / unattributed",unknown_account:"Unknown account"};
const actions:Record<string,string>={INSERT:"Created",UPDATE:"Updated",DELETE:"Deleted"};
const resource=(s:string)=>s==="loxada_audit.verification"?"Audit transport verification":s.replaceAll("_"," ").replace("."," · ");
const date=(v:string|null)=>v&&Number.isFinite(Date.parse(v))?new Intl.DateTimeFormat("en-PH",{dateStyle:"medium",timeStyle:"medium",timeZone:"Asia/Manila"}).format(new Date(v))+" PHT":"Not recorded";
const safe=(v:unknown,max:number)=>typeof v==="string"?v.slice(0,max):"";
export default async function Page({searchParams}:{searchParams:Promise<Record<string,string|string[]|undefined>>}){
 await requireRole("tech_admin");const db=await createClient(),q=await searchParams;
 const filters:Filters={department:["all","hq","manga","anime","merch"].includes(safe(q.department,10))?safe(q.department,10):"all",role:safe(q.role,80),actor:safe(q.actor,80),resource:safe(q.resource,100),operation:["INSERT","UPDATE","DELETE"].includes(safe(q.operation,10))?safe(q.operation,10):"",days:["1","7","30","90"].includes(safe(q.days,2))?safe(q.days,2):"7"};
 const offset=Math.min(100000,Math.max(0,Math.floor((Number(safe(q.offset,7))||0)/100)*100));
 const {data,error}=await db.rpc("hq_audit_workspace",{p_department:filters.department,p_role:filters.role,p_actor:filters.actor,p_resource:filters.resource,p_operation:filters.operation,p_days:Number(filters.days),p_offset:offset});
 const valid=!error&&data&&Array.isArray(data.events)&&Array.isArray(data.routes);
 const events:Event[]=valid?data.events:[],routes:Route[]=valid?data.routes:[];
 const selectedKey=safe(q.record,90),selected=selectedKey?events.find(x=>x.department+":"+x.id===selectedKey):events[0];
 const href=(nextOffset:number,record?:string)=>"/admin/activity?"+new URLSearchParams({...filters,offset:String(nextOffset),...(record?{record}:{})});
 return <main className="hq-dashboard"><header className="hq-command-head"><div><h1>Audit logs</h1><small>Read only · Committed changes · Philippine time</small></div></header>
 <section className="hq-panel hq-record-workspace"><AuditFilters filters={filters}/>
 {!valid?<p role="alert">Audit records unavailable. <Link href={href(offset)}>Retry</Link></p>:<>
 <div className="hq-audit-sources" aria-label="Audit source status">{routes.map(r=><span key={r.department} title={date(r.last_success)}>{departments[r.department]??r.department}: {r.failures?"Delayed":!r.last_success?"Not verified":Date.now()-Date.parse(r.last_success)>300000?"Stale":"Received"}</span>)}</div>
 <div className="hq-record-toolbar"><small>{events.length?offset+1:0}–{offset+events.length} records{data.has_more?" · more available":""}</small><small>Captured since audit activation; earlier actions are not reconstructed.</small></div>
 {!events.length?<p role="status">No captured activity matches these filters.</p>:<div className={"hq-record-grid"+(selectedKey&&selected?" hq-record-selected":"")}><div className="hq-record-list hq-record-scroll" role="region" aria-label="Audit event list" tabIndex={0}>{events.map(x=><Link key={x.department+":"+x.id} className="hq-record-link" href={href(offset,x.department+":"+x.id)} scroll={false} aria-current={selected?.id===x.id&&selected.department===x.department?"page":undefined}><strong>{actions[x.operation]??x.operation} · {resource(x.resource)}</strong><span>{departments[x.department]??x.department} · {roles[x.actor_role]??x.actor_role}</span><small>{date(x.occurred_at)}{x.actor_id?" · "+x.actor_id.slice(0,8)+"…":""}</small></Link>)}</div>
 {selected&&<div className="hq-record-detail hq-record-scroll" role="region" aria-label="Selected audit event" tabIndex={0}><Link className="hq-record-back" href={href(offset)}>← Back to logs</Link><h3>{actions[selected.operation]??selected.operation} · {resource(selected.resource)}</h3><dl className="hq-fields"><dt>Event ID</dt><dd>{selected.id}</dd><dt>Time</dt><dd>{date(selected.occurred_at)}</dd><dt>System</dt><dd>{departments[selected.department]??selected.department}</dd><dt>Account</dt><dd>{selected.actor_id?<Link href={"/admin/activity?"+new URLSearchParams({...filters,actor:selected.actor_id,department:selected.department,offset:"0"})}>{selected.actor_id}</Link>:"Not attributed to an account"}</dd><dt>Role at capture</dt><dd>{roles[selected.actor_role]??selected.actor_role}</dd><dt>Resource</dt><dd>{selected.resource}</dd><dt>Record ID</dt><dd>{selected.target_id??"Not captured"}</dd><dt>Previous state</dt><dd>{selected.previous_state??"Not captured"}</dd><dt>New state</dt><dd>{selected.new_state??"Not captured"}</dd><dt>Result</dt><dd>{selected.resource==="loxada_audit.verification"?"Diagnostic transport test":"Committed database change"}</dd></dl></div>}{selectedKey&&!selected&&<p role="status">Selected record is not in the current results.</p>}</div>}
 <div className="hq-record-toolbar">{offset>0?<Link href={href(Math.max(0,offset-100))} scroll={false}>← Newer records</Link>:<span/>}{data.has_more&&<Link href={href(offset+100)} scroll={false}>Older records →</Link>}</div>
 </>}
 </section><p className="hq-command-note">Coverage currently includes selected business-record changes, not all page views, authentication attempts, rejected requests or scheduled-job results. No private record payloads are displayed.</p></main>;
}
