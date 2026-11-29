"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { BookOpen, Boxes, Building2, CirclePlay, ClipboardCheck, LayoutDashboard, UsersRound } from "lucide-react";

const executive = [
  {name:"Workspace", links:[{href:"/executive", label:"Overview", icon:LayoutDashboard}]},
  {name:"Department reports", links:[
    {href:"/executive/reading", label:"Manga reading", icon:BookOpen},
    {href:"/executive/viewing", label:"Anime viewing", icon:CirclePlay},
    {href:"/executive/inventory", label:"Merch inventory", icon:Boxes}
  ]},
  {name:"Administration", links:[
    {href:"/executive/accounts", label:"Account access", icon:UsersRound},
    {href:"/executive/opportunities", label:"Feasibility reviews", icon:ClipboardCheck}
  ]}
];
const technical = [{name:"Workspace",links:[
  {href:"/admin",label:"Overview",icon:Building2},
  {href:"/admin/accounts",label:"Account access",icon:UsersRound}
]}];

export default function WorkspaceNavigation({isExecutive}:{isExecutive:boolean}) {
  const path = usePathname();
  return <nav className="workspace-navigation" aria-label={isExecutive ? "Executive navigation" : "Technical navigation"}>
    {(isExecutive ? executive : technical).map(group=><div key={group.name} className="navigation-group">
      <p>{group.name}</p>
      {group.links.map(({href,label,icon:Icon})=><Link key={href} href={href} aria-current={path===href ? "page" : undefined}>
        <Icon aria-hidden size={17} strokeWidth={1.7}/>{label}
      </Link>)}
    </div>)}
  </nav>;
}
