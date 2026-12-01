"use client";
import Link, { useLinkStatus } from "next/link";
import type { ComponentProps } from "react";

function Pending() {
  const { pending } = useLinkStatus();
  return <span className="sr-only" aria-live="polite">{pending ? " Updating…" : ""}</span>;
}

export default function AccountReportLink({ children, ...props }: ComponentProps<typeof Link>) {
  return <Link {...props}>{children}<Pending/></Link>;
}
