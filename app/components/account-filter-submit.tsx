"use client";
import { useFormStatus } from "react-dom";

export default function AccountFilterSubmit() {
  const { pending } = useFormStatus();
  return <button type="submit" disabled={pending} aria-busy={pending}><span aria-live="polite">{pending ? "Updating report…" : "Apply report filters"}</span></button>;
}
