import Link from "next/link";
import { Inbox, LockKeyhole, RefreshCw } from "lucide-react";
import styles from "./reports.module.css";

export default function ReportState({kind,href}:{kind:"denied"|"empty"|"error";href:string}){
  const Icon=kind==="denied"?LockKeyhole:kind==="empty"?Inbox:RefreshCw;
  return <section className={styles.state} role={kind==="error"?"alert":"status"}>
    <Icon size={25} aria-hidden/>
    <h2>{kind==="denied"?"Report access required":kind==="empty"?"Awaiting publication":"Report unavailable"}</h2>
    <p>{kind==="denied"?"This report requires an active executive audience approval for its dataset.":kind==="empty"?"The department has yet to publish a reporting period for this audience.":"The published figures could not be loaded."}</p>
    {kind==="error"&&<Link href={href}>Retry report</Link>} {kind==="denied"&&<Link href="/executive/permissions">Review report access</Link>} <Link href="/executive/departments">Back to department reports</Link>
  </section>;
}
