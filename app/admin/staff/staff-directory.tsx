"use client";
import Link from "@/app/components/workspace-link";
import {useSearchParams,usePathname} from "next/navigation";
import {useState,useEffect} from "react";
export type Staff={id:string;email:string|null;role:"executive"|"tech_admin";confirmed:boolean;assigned_at:string};
export default function StaffDirectory({staff}:{staff:Staff[]}){
 const params=useSearchParams(),path=usePathname();
 const [q,setQ]=useState(params.get("q")??"");
 const [role,setRole]=useState(params.get("role")??"all");
 const [verification,setVerification]=useState(params.get("verification")??"all");
 useEffect(()=>{setQ(params.get("q")??"");setRole(params.get("role")??"all");setVerification(params.get("verification")??"all");},[params]);
 function change(next:{q?:string;role?:string;verification?:string}){
  const values={q,role,verification,...next};
  setQ(values.q);setRole(values.role);setVerification(values.verification);
  const p=new URLSearchParams();if(values.q)p.set("q",values.q);if(values.role!=="all")p.set("role",values.role);if(values.verification!=="all")p.set("verification",values.verification);
  const query=p.toString();window.history.replaceState(null,"",path+(query?"?"+query:""));
 }
 const rows=staff.filter(s=>(role==="all"||s.role===role)&&(verification==="all"||(verification==="verified"?s.confirmed:!s.confirmed))&&(!q||(s.email??"").toLowerCase().includes(q.toLowerCase())));
 return <><div className="hq-decision-form" style={{gridTemplateColumns:"repeat(auto-fit,minmax(min(100%,160px),1fr))"}}>
 <label>Search email<input value={q} maxLength={120} onChange={e=>change({q:e.target.value})} placeholder="Search staff email"/></label>
 <label>Role<select value={role} onChange={e=>change({role:e.target.value})}><option value="all">All roles</option><option value="executive">Executive</option><option value="tech_admin">Technical Admin</option></select></label>
 <label>Email verification<select value={verification} onChange={e=>change({verification:e.target.value})}><option value="all">All statuses</option><option value="verified">Verified</option><option value="pending">Pending</option></select></label>
 </div><div className="hq-dept-row"><span aria-live="polite">{rows.length} of {staff.length} staff accounts</span>{(q||role!=="all"||verification!=="all")&&<button type="button" onClick={()=>change({q:"",role:"all",verification:"all"})}>Clear filters</button>}</div>
 {rows.length===0?<p>No matching staff accounts.</p>:<div className="hq-table-scroll hq-record-scroll" role="region" aria-label="Staff accounts" tabIndex={0}><table className="hq-table"><thead><tr><th scope="col">Staff account</th><th scope="col">Role</th><th scope="col">Email verification</th><th scope="col">Assigned (PHT)</th><th scope="col">Activity</th></tr></thead><tbody>{rows.map(s=><tr key={s.id}><td>{s.email??"Unavailable"}</td><td>{s.role==="executive"?"Executive":"Technical Admin"}</td><td>{s.confirmed?"Verified":"Pending"}</td><td>{new Date(s.assigned_at).toLocaleDateString("en-PH",{timeZone:"Asia/Manila"})}</td><td><Link href={"/admin/activity?"+new URLSearchParams({department:"hq",actor:s.id,category:"people",days:"30"})}>View activity →</Link></td></tr>)}</tbody></table></div>}</>;
}
