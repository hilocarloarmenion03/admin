"use server";
import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {id,actionOutcome,releaseRows,permittedAction} from "@/lib/reporting/financial-publication";
export async function recordPublication(f:FormData){
 await requireRole("tech_admin");const path="/admin/report-publication",key=id(f.get("permission")),op=f.get("action");
 if(!key||!(op==="stage"||op==="publish")||f.get("confirmed")!=="yes")redirect(path+"?result=error");
 const db=await createClient();const current=await db.rpc("hq_finance_release_workspace");const row=(!current.error?releaseRows(current.data):null)?.find(x=>x.id===key);
 if(!row||permittedAction(row,Date.now())!==op)redirect(path+"?result=changed");
 const r=await db.rpc("hq_act_on_finance_release",{p_id:key,p_action:op});
 const result=!r.error?actionOutcome(op,r.data)??"error":"error";redirect(path+"?"+new URLSearchParams({result,record:key,state:result==="published"?"published":result==="queued"||result==="requested"?"processing":"action"}));
}
