"use client";
import Link from "@/app/components/workspace-link";
import {usePathname} from "next/navigation";
import {LayoutDashboard,Building2,ChartNoAxesCombined,ClipboardCheck,Users,ShieldCheck,Activity} from "lucide-react";
export default function HQNav({executive}:{executive:boolean}) {
 const path=usePathname();
 const links=executive?[
 {href:"/executive",label:"Overview",Icon:LayoutDashboard},
 {href:"/executive/departments",label:"Departments",Icon:Building2},
 {href:"/executive/intelligence",label:"Intelligence",Icon:ChartNoAxesCombined},
 {href:"/executive/opportunities",label:"Decisions",Icon:ClipboardCheck},
 {href:"/executive/accounts",label:"Organization",Icon:Users}
 ]:[{href:"/admin",label:"Overview",Icon:LayoutDashboard},{href:"/admin/staff",label:"Staff accounts",Icon:Users},{href:"/admin/accounts",label:"Assignment analytics",Icon:ShieldCheck},{href:"/admin/system-status",label:"System status",Icon:Activity}];
 return <nav className="hq-rev-nav" aria-label="Headquarters navigation">{links.map(({href,label,Icon})=><Link key={href} href={href} aria-current={(path===href||href==="/admin/system-status"&&path==="/admin/report-publication"||href==="/executive/opportunities"&&(path==="/executive/financial-decisions"||path==="/executive/disclosure-review")||href==="/executive/accounts"&&(path==="/executive/staff-changes"||path==="/executive/permissions")||href==="/admin/staff"&&(path==="/admin/staff-changes"||path==="/admin/permissions")||href.endsWith("/intelligence")&&/^\/executive\/(reading|book-sales|viewing|subscriptions|merch-sales|inventory)$/.test(path))?"page":undefined}><Icon size={18} aria-hidden="true"/>{label}</Link>)}</nav>;
}
