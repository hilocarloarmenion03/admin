import Link from "next/link";
import {ArrowUpRight} from "lucide-react";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import styles from "./overview.module.css";

const reports = [
  {dataset:"manga_title_engagement_monthly",department:"Manga & Light Novel",title:"Reading",href:"/executive/reading"},
  {dataset:"anime_title_viewing_monthly",department:"Anime",title:"Viewing",href:"/executive/viewing"},
  {dataset:"merch_inventory_daily",department:"Merchandise",title:"Inventory",href:"/executive/inventory"}
];
type Publication = {dataset:string;latest_period:string|null;coverage:"released"|"no_data"|null};

export default async function ExecutiveDashboard() {
  await requireRole("executive");
  const client = await createClient();
  const {data,error} = await client.rpc("hq_report_directory");
  const available = new Map((data as Publication[]|null)?.map(row=>[row.dataset,row]));
  return <main><h1>Department reports</h1>
    {error?<p role="alert">Published periods could not be loaded. <a href="/executive">Try again</a></p>:
      !available.size?<p role="status">Your account currently has no approved department reports.</p>:
      <ul className={styles.reports}>{reports.map(report=>{
        const release=available.get(report.dataset);
        if(!release)return null;
        const period=release.latest_period && new Intl.DateTimeFormat("en-PH",{
          year:"numeric", month:"long", ...(report.dataset==="merch_inventory_daily" ? {day:"numeric" as const}:{}),timeZone:"UTC"
        }).format(new Date(release.latest_period+"T00:00:00Z"));
        return <li key={report.dataset}><Link className={styles.report} href={report.href}>
          <span className={styles.department}>{report.department}</span>
          <span><strong>{report.title}</strong><small>{period ? "Latest release · "+period+(release.coverage==="no_data"?" · Verified empty":"") : "No released period"}</small></span>
          <ArrowUpRight aria-hidden size={18}/>
        </Link></li>;
      })}</ul>}
  </main>;
}
