"use client";
import Link from "@/app/components/workspace-link";
import {usePathname} from "next/navigation";
import {LayoutDashboard,ChartNoAxesCombined,ClipboardCheck,Users,Activity,History} from "lucide-react";
export default function HQNav({executive}:{executive:boolean}){
 const path=usePathname();
 const links=executive?[
 {href:"/executive",label:"Overview",Icon:LayoutDashboard,active:path==="/executive"},
 {href:"/executive/intelligence",label:"Performance",Icon:ChartNoAxesCombined,active:/^\/executive\/(intelligence|departments|reading|book-sales|viewing|subscriptions|merch-sales|inventory)$/.test(path)},
 {href:"/executive/opportunities",label:"Decisions",Icon:ClipboardCheck,active:/^\/executive\/(opportunities|financial-decisions|disclosure-review)$/.test(path)},
 {href:"/executive/accounts",label:"Organization",Icon:Users,active:/^\/executive\/(accounts|staff-changes|permissions)$/.test(path)}
 ]:[
 {href:"/admin",label:"Overview",Icon:LayoutDashboard,active:path==="/admin"},
 {href:"/admin/staff",label:"Access",Icon:Users,active:/^\/admin\/(staff|staff-changes|permissions|accounts|change-requests)$/.test(path)},
 {href:"/admin/system-status",label:"Systems",Icon:Activity,active:/^\/admin\/(system-status|report-publication)$/.test(path)},
 {href:"/admin/activity",label:"Audit logs",Icon:History,active:path==="/admin/activity"}
 ];
 return <nav className="hq-rev-nav" aria-label="Headquarters navigation">{links.map(({href,label,Icon,active})=><Link key={href} href={href} aria-current={active?"page":undefined}><Icon size={18} aria-hidden="true"/>{label}</Link>)}</nav>;
}
