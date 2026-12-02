"use client";
import Link from "next/link";
import {usePathname} from "next/navigation";
export default function HQNav({executive,financeOperator=false}:{executive:boolean;financeOperator?:boolean}) {
 const path=usePathname();
 const links=executive?[["/executive","Overview"],["/executive/opportunities","Decisions"],["/executive/intelligence","Intelligence"],["/executive/accounts","Staff analytics"]]:[["/admin","Overview"],["/admin/accounts","Staff access"]];
 if(!executive && financeOperator) links.push(["/admin/publications","Finance publications"]);
 return <nav className="hq-rev-nav" aria-label="Headquarters navigation">{links.map(([href,label])=><Link key={href} href={href} aria-current={(path===href||href.endsWith("/intelligence")&&/^\/executive\/(reading|book-sales|viewing|subscriptions|merch-sales|inventory)$/.test(path))?"page":undefined}>{label}</Link>)}</nav>;
}
