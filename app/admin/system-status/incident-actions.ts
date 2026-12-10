"use server";
import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {id} from "@/lib/reporting/financial-publication";
const base="/admin/system-status?section=incidents";
export async function scanIncidents(){await requireRole("tech_admin");const db=await createClient();const {error}=await db.rpc("hq_technical_incident_scan");redirect(base+"&result="+(error?"error":"scanned"));}
export async function changeIncident(f:FormData){await requireRole("tech_admin");const key=id(f.get("id")),expected=String(f.get("expected")??""),action=String(f.get("action")??""),note=String(f.get("note")??"").trim();if(!key||note.length<5||note.length>500)redirect(base+"&result=error");const db=await createClient();const {data,error}=await db.rpc("hq_technical_incident_act",{p_id:key,p_expected:expected,p_action:action,p_note:note});redirect(base+"&incident="+key+"&view="+(!error&&data==="resolved"?"resolved":"active")+"&result="+(error?"error":"saved"));}
