import Link from "next/link";
import {redirect} from "next/navigation";
import {requireRole} from "@/lib/auth/authorization";
import {createClient} from "@/lib/supabase/server";
import {directory} from "@/app/executive/_reports/directory";

type Release={id:string;dataset:string;period:string;revision:number;source_through:string|null;state:string;valid_until:string};
const statuses:Record<string,string>={ready:"Ready for transfer",queued:"Transfer queued",requested:"Awaiting source",staged:"Ready to publish",published:"Published",held:"On hold"};
async function submit(form:FormData){
  "use server";
  await requireRole("tech_admin");
  const db=await createClient();
  const {data,error}=await db.rpc("hq_act_on_finance_release",{p_id:form.get("id"),p_action:form.get("action")});
  const state=error?"failed":String(data);
  redirect("/admin/publications?result="+(Object.hasOwn(statuses,state)?state:"failed"));
}
export default async function Publications({searchParams}:{searchParams:Promise<{result?:string}>}){
  await requireRole("tech_admin");
  const db=await createClient();
  const {data,error}=await db.rpc("hq_finance_release_workspace");
  const {result}=await searchParams;
  const rows:Release[]=Array.isArray(data)?data:[];
  return <main><h1>Finance publications</h1>
    {error?<p role="status">{error.code==="42501"?"This workspace requires a current finance publication delegation.":"The publication queue is unavailable."}</p>:<>
      {result&&<p role="status">{statuses[result]??"The action could not be completed. Check the packet status before retrying."}</p>}
      <Link href="/admin/publications" prefetch={false}>Refresh status</Link>
      {!rows.length?<p>No approved finance releases are available for your datasets.</p>:rows.map(r=>{
        const report=Object.values(directory).find(v=>v.dataset===r.dataset);
        const name=report?report.department+" · "+report.title:r.dataset;
        return <article key={r.id}><h2>{name}</h2><p>{r.period.slice(0,7)} · Revision {r.revision} · {statuses[r.state]??"Unavailable"}</p>
          {r.source_through&&<p>Source through {r.source_through}</p>}
          {r.state==="ready"||r.state==="staged"?<form action={submit}>
            <input type="hidden" name="id" value={r.id}/><input type="hidden" name="action" value={r.state==="ready"?"stage":"publish"}/>
            <button>{r.state==="ready"?"Request approved transfer":"Publish this revision to approved executives"}</button>
          </form>:null}
        </article>;
      })}
    </>}
  </main>;
}
