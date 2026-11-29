import type {ReactNode} from "react";
import {Building2} from "lucide-react";

export default function AuthCard({children}:{children:ReactNode}) {
  return <main className="hq-login-screen">
    <section className="hq-login-card">
      <div className="hq-login-logo"><Building2 size={28} aria-hidden/><div>Loxada<span>Headquarters</span></div></div>
      {children}
    </section>
  </main>;
}
