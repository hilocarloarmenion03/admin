import SwitchAccountLink from "@/app/components/switch-account-link";
import {signOut} from "@/app/actions/auth";
import HQNav from "./second-hq-nav";
import "./second-hq.css";
export default function HQShell({executive,children}:{executive:boolean;children:React.ReactNode}){return <div className={"hq-rev "+(executive?"hq-exec":"hq-tech")}><a className="skip-content workspace-skip" href="#hq-main">Skip to content</a><header className="hq-rev-top"><div><strong>LOXADA</strong><small>Headquarters</small></div><div className="hq-rev-role"><span>{executive?"Executive":"Technical Admin"}</span><SwitchAccountLink/><form action={signOut}><button type="submit">Log out</button></form></div></header><HQNav executive={executive}/><div className="workspace-content" id="hq-main" tabIndex={-1}>{children}</div></div>}
