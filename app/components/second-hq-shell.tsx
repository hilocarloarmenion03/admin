import {signOut} from "@/app/actions/auth";
import HQNav from "./second-hq-nav";
import "./second-hq.css";
export default function HQShell({executive,financeOperator=false,children}:{executive:boolean;financeOperator?:boolean;children:React.ReactNode}){return <div className="hq-rev"><a className="skip-content" href="#hq-main">Skip to content</a><header className="hq-rev-top"><div><strong>LOXADA</strong><small>Headquarters</small></div><div className="hq-rev-role"><span>{executive?"Executive":"System Administrator"}</span><form action={signOut}><button type="submit">Log out</button></form></div></header><HQNav executive={executive} financeOperator={financeOperator}/><div className="workspace-content" id="hq-main" tabIndex={-1}>{children}</div></div>;}
