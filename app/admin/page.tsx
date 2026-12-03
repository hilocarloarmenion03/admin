import Link from "next/link";import {requireRole} from "@/lib/auth/authorization";
export default async function Page(){await requireRole("tech_admin");return <main className="hq-dashboard"><h1>Overview</h1><section className="hq-panel"><header><h2>Staff access</h2></header><div className="hq-dept-row"><Link href="/admin/accounts">Current role assignments</Link></div></section></main>;}
