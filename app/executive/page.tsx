import Link from "next/link";
import {requireRole} from "@/lib/auth/authorization";
import Reports from "./previous-page";
export default async function Page(){await requireRole("executive");return <><main><h1>Executive overview</h1><p>Review department performance and cross-department business decisions.</p><div className="hq-launch"><Link href="/executive/intelligence"><strong>Business intelligence</strong><span>Explore governed reporting, changes and forecast readiness.</span></Link><Link href="/executive/opportunities"><strong>Decisions</strong><span>Review cross-department opportunities and record feasibility decisions.</span></Link><Link href="/executive/accounts"><strong>Staff analytics</strong><span>Understand staff role assignments.</span></Link></div></main><Reports/></>;}
