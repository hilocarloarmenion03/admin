import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
export default async function Page(){await requireRole("executive");redirect("/executive/intelligence");}
