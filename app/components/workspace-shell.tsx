import SwitchAccountLink from "@/app/components/switch-account-link";
import { Building2, LogOut } from "lucide-react";
import { signOut } from "@/app/actions/auth";
import WorkspaceNavigation from "./workspace-navigation";

export default function WorkspaceShell({children,username,isExecutive}:{
  children:React.ReactNode; username:string; isExecutive:boolean;
}) {
  return <div className="workspace-shell">
    <a className="skip-content" href="#workspace-content">Skip to content</a>
    <aside className="workspace-sidebar">
      <div className="workspace-brand"><Building2 aria-hidden size={26}/><div>Loxada <span>Headquarters</span></div></div>
      <WorkspaceNavigation isExecutive={isExecutive}/>
      <div className="workspace-identity"><div><strong>{username}</strong><small>{isExecutive ? "Executive" : "Technical admin"}</small></div>
        <SwitchAccountLink/><form action={signOut}><button type="submit" aria-label="Log out" title="Log out"><LogOut size={18} aria-hidden/></button></form>
      </div>
    </aside>
    <div className="workspace-content" id="workspace-content" tabIndex={-1}>{children}</div>
  </div>;
}
