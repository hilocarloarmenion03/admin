"use client";
import Link from "@/app/components/workspace-link";
import {usePathname,useSearchParams} from "next/navigation";
export default function WorkspaceTabs({items,label}:{items:{href:string;label:string}[];label:string}){
 const path=usePathname();const q=useSearchParams();
 return <nav className="hq-tabs hq-workspace-tabs" aria-label={label}>{items.map(x=><Link key={x.href} href={x.href} aria-current={(path===x.href&&!(x.href==="/admin/permissions"&&q.get("view")&&q.get("view")!=="directory")||x.href==="/admin/change-requests"&&(path==="/admin/staff-changes"||path==="/admin/permissions"&&!!q.get("view")&&q.get("view")!=="directory"))?"page":undefined}>{x.label}</Link>)}</nav>;
}
export function AccessTabs({executive=false}:{executive?:boolean}){
 if(!executive)return <WorkspaceTabs label="Access sections" items={[{href:"/admin/staff",label:"Staff"},{href:"/admin/permissions",label:"Permissions"},{href:"/admin/change-requests",label:"Change requests"}]}/>;
 const base=executive?"/executive":"/admin";
 return <WorkspaceTabs label={executive?"Organization sections":"Access sections"} items={[{href:base+(executive?"/accounts":"/staff"),label:executive?"Staff overview":"Staff directory"},{href:base+"/staff-changes",label:"Staff changes"},{href:base+"/permissions",label:"Department permissions"}]}/>;
}
export function DecisionTabs({owner=false,disclosure=false}:{owner?:boolean;disclosure?:boolean}){
 return <WorkspaceTabs label="Decision workspaces" items={[{href:"/executive/opportunities",label:"Business opportunities"},...(disclosure?[{href:"/executive/disclosure-review",label:"Disclosure review"}]:[]),...(owner?[{href:"/executive/financial-decisions",label:"Financial decisions"}]:[])]}/>;
}
