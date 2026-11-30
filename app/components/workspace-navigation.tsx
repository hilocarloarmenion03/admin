"use client";
import Link from "next/link";
import {usePathname} from "next/navigation";
import {directory} from "@/app/executive/_reports/directory";
import {useState} from "react";
import {ChartNoAxesColumn,ClipboardCheck,Menu,UsersRound} from "lucide-react";

const executive=[
  {href:"/executive",label:"Department reports",icon:ChartNoAxesColumn},
  {href:"/executive/opportunities",label:"Decisions",icon:ClipboardCheck},
  {href:"/executive/accounts",label:"HQ accounts",icon:UsersRound}
];
const technical=[{href:"/admin/accounts",label:"Staff access",icon:UsersRound}];
export default function WorkspaceNavigation({isExecutive}:{isExecutive:boolean}){
  const path=usePathname();
  const [open,setOpen]=useState(false);
  const report=path==="/executive" || Object.values(directory).some(r=>r.href===path);
  return <nav className="workspace-navigation" aria-label={isExecutive?"Executive navigation":"Technical navigation"}>
    <button className="hq-menu-toggle" type="button" aria-expanded={open} aria-controls="hq-menu-links" onClick={()=>setOpen(!open)}><Menu size={17} aria-hidden/> Menu</button>
    <div className="navigation-group" id="hq-menu-links" data-open={open}>
      {(isExecutive?executive:technical).map(({href,label,icon:Icon})=><Link key={href} href={href}
        aria-current={path===href?"page":href==="/executive"&&report?"location":undefined} onClick={()=>setOpen(false)}>
        <Icon aria-hidden size={17}/>{label}</Link>)}
    </div>
  </nav>;
}
