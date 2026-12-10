"use client";
import {useRouter,usePathname} from "next/navigation";
import {useTransition} from "react";
export default function SystemFilters({view,department,departments}:{view:string;department:string;departments:{value:string;label:string}[]}){
 const router=useRouter(),path=usePathname();const [pending,start]=useTransition();
 function change(v:string,d:string){const p=new URLSearchParams();if(v!=="all")p.set("view",v);if(d!=="all")p.set("department",d);start(()=>router.replace(path+(p.size?"?"+p.toString():""),{scroll:false}));}
 return <div className="hq-compact-filters hq-sync-filters" aria-busy={pending}><label>Department<select value={department} onChange={e=>change(view,e.target.value)}><option value="all">All departments</option>{departments.map(d=><option value={d.value} key={d.value}>{d.label}</option>)}</select></label><label>Status<select value={view} onChange={e=>change(e.target.value,department)}><option value="all">All statuses</option><option value="attention">Needs attention</option><option value="checked">Recently checked</option><option value="retrying">Retrying</option><option value="stale">Stale</option><option value="unverified">Not verified</option></select></label><button type="button" disabled={pending} onClick={()=>start(()=>router.refresh())}>{pending?"Updating…":"Refresh"}</button></div>;
}
