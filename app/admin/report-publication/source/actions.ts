"use server";
import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {requestSelection,registrationInput,parseWorkspace,canRegister} from "@/lib/reporting/finance-manifest";
const back="/admin/report-publication/source?result=";
export async function manageManifest(form:FormData){
 await requireRole("tech_admin");
 if(form.get("confirmed")!=="yes")redirect(back+"error");
 const db=await createClient(),op=form.get("op");
 if(op==="request"){
  const v=requestSelection(form.get("dataset"),form.get("period"),Date.now());if(!v)redirect(back+"error");
  const r=await db.rpc("hq_request_finance_manifest",{p_dataset:v.dataset,p_period:v.period});
  redirect(back+(!r.error&&["queued","requested","approved","unavailable","error"].includes(r.data)?r.data:"error")+"&record="+encodeURIComponent(v.dataset+"/"+v.period));
 }
 if(op!=="register")redirect(back+"error");
 const v=registrationInput(Object.fromEntries(form.entries()),Date.now());if(!v)redirect(back+"error");
 const current=await db.rpc("hq_finance_manifest_workspace");
 const row=(!current.error?parseWorkspace(current.data):null)?.rows.find(x=>x.dataset===v.dataset&&x.period===v.period);
 if(!row||!canRegister(row,Date.now())||row.manifest?.nonce!==v.nonce||row.manifest.digest!==v.digest)redirect(back+"changed");
 const r=await db.rpc("hq_register_finance_manifest",{p_dataset:v.dataset,p_period:v.period,p_nonce:v.nonce,p_digest:v.digest,p_evidence:v.evidence});
 redirect(back+(!r.error&&["registered","existing","changed","held"].includes(r.data)?r.data:"error")+"&record="+encodeURIComponent(v.dataset+"/"+v.period));
}
