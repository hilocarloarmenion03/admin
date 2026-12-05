"use client";
import Link from "next/link";
import { useLinkStatus } from "next/link";
import type { ComponentProps } from "react";
function NavigationIndicator() {
 const {pending}=useLinkStatus();
 return <span className="workspace-nav-pending" data-pending={pending?"true":"false"} aria-hidden="true"/>;
}
export default function WorkspaceLink({children,...props}:ComponentProps<typeof Link>){
 return <Link {...props}>{children}<NavigationIndicator/></Link>;
}
