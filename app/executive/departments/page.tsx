import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {summarizeDirectory,type Release} from "@/lib/reporting/hq-overview";
import {directory} from "../_reports/directory";
export default async function Page(){await requireRole("executive");const db=await createClient();const {data,error}=await db.rpc("hq_report_directory");const result=summarizeDirectory(!error&&Array.isArray(data)?data as Release[]:null);
 return <main className="hq-dashboard"><h1>Departments</h1>{!result?<p role="alert">Report directory unavailable.</p>:!result.authorized?<p>No authorized reports.</p>:["Manga & Light Novel","Anime","Merchandise"].map(dept=>{const reports=Object.values(directory).filter(x=>x.department===dept&&result.groups.has(x.dataset));return reports.length?<section className="hq-panel" key={dept}><header><h2>{dept}</h2></header><table className="hq-table"><thead><tr><th>Report</th><th>Latest published period</th><th>Coverage</th></tr></thead><tbody>{reports.map(x=>{const row=result.groups.get(x.dataset)!;return <tr key={x.dataset}><td><Link href={x.href}>{x.title}</Link></td><td>{row.latest_period??"—"}</td><td>{row.coverage==="released"&&row.latest_period?"Published":row.coverage==="no_data"&&row.latest_period?"Verified empty":"No published period"}</td></tr>})}</tbody></table></section>:null;})}</main>;
}
