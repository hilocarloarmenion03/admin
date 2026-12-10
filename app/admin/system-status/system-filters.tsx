"use client";
import {useRouter,usePathname} from "next/navigation";
import {useTransition} from "react";
export default function SystemFilters({view,dataset,datasets}:{view:string;dataset:string;datasets:{value:string;label:string}[]}){
 const router=useRouter(),path=usePathname();const [pending,start]=useTransition();
 function change(v:string,d:string){const p=new URLSearchParams();if(v!=="all")p.set("view",v);if(d!=="all")p.set("dataset",d);start(()=>router.replace(path+(p.size?"?"+p.toString():""),{scroll:false}));}
 return <div className="hq-system-filters" aria-busy={pending}><label>Status<select value={view} onChange={e=>change(e.target.value,dataset)}><option value="all">All statuses</option><option value="attention">Needs attention</option></select></label><label>Data route<select value={dataset} onChange={e=>change(view,e.target.value)}><option value="all">All datasets</option>{datasets.map(d=><option value={d.value} key={d.value}>{d.label}</option>)}</select></label><button type="button" disabled={pending} onClick={()=>start(()=>router.refresh())}>{pending?"Updating…":"Refresh status"}</button></div>;
}
