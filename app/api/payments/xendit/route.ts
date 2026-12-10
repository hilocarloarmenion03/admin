import {timingSafeEqual} from "node:crypto";
export const runtime="nodejs";
const reference=/^loxada-test-(manga|anime|merch)-[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/;
const payment=/^py-[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/;
const targets={manga:"XENDIT_TEST_MANGA_ORIGIN",anime:"XENDIT_TEST_ANIME_ORIGIN",merch:"XENDIT_TEST_MERCH_ORIGIN"} as const;
const schoolHosts={manga:"mangalightnovel-da1l.vercel.app",anime:"anime-rust-zeta.vercel.app",merch:"merch-three-fawn.vercel.app"} as const;
const liveHosts=new Set(["admin-nu-rose.vercel.app",...Object.values(schoolHosts)]);
function authorized(value:string,token:string){
 const a=Buffer.from(value),b=Buffer.from(token);
 return a.length===b.length&&timingSafeEqual(a,b);
}
function target(value:string|undefined,dept:keyof typeof targets,school:boolean){
 if(school)return "https://"+schoolHosts[dept]+"/api/payments/xendit";
 const u=URL.parse(value??"");
 if(!u||u.protocol!=="https:"||u.username||u.password||u.port||u.origin!==value||!u.hostname.endsWith(".vercel.app")||liveHosts.has(u.hostname))return null;
 return u.origin+"/api/payments/xendit";
}
// No Supabase service credentials or customer data storage in HQ routing.
// Source departments independently retrieve provider evidence and match the purchase.
export async function POST(request:Request){
 const token=process.env.XENDIT_TEST_WEBHOOK_TOKEN;
 const school=process.env.XENDIT_SCHOOL_DEPLOYMENT==="true"&&process.env.VERCEL_ENV==="production";
 if((!school&&process.env.VERCEL_ENV!=="preview")||process.env.XENDIT_TEST_ENABLED!=="true"||!token)return Response.json({status:"unavailable"},{status:503});
 if(!authorized(request.headers.get("x-callback-token")??"",token))return Response.json({status:"unauthorized"},{status:401});
 const raw=await request.text();
 if(Buffer.byteLength(raw)>131072)return Response.json({status:"too_large"},{status:413});
 try{
 const event=JSON.parse(raw);
 if(event.event==="payment.failure"||event.event==="payment.authorization")return Response.json({status:"not_a_capture"});
 if(event.event!=="payment.capture")return Response.json({status:"unsupported"},{status:422});
 const ref=event.data?.reference_id,id=event.data?.payment_id;
 if(typeof ref!=="string"||typeof id!=="string"||!payment.test(id))return Response.json({status:"invalid_event"},{status:422});
 const match=reference.exec(ref);
 if(!match){
  // Only an authenticated, out-of-scope Indonesian card sample can be acknowledged
  // in school mode. It never reaches the department ledger or changes any order.
  const d=event.data;
  if(school && !ref.startsWith("loxada-") && d.type==="PAY" && d.country==="ID" && d.currency==="IDR" && d.channel_code==="CARDS" && d.status==="SUCCEEDED"){
   return Response.json({status:"ignored_unsupported_channel"});
  }
  return Response.json({status:"unrelated_reference"},{status:422});
 }
 const dept=match[1] as keyof typeof targets;
 const url=target(process.env[targets[dept]],dept,school);
 if(!url)return Response.json({status:"route_unavailable"},{status:503});
 const response=await fetch(url,{method:"POST",headers:{"Content-Type":"application/json","x-callback-token":token},
 body:JSON.stringify({event:"payment.capture",payment_id:id,reference_id:ref}),cache:"no-store",redirect:"error",signal:AbortSignal.timeout(25000)});
 if(!response.ok)return Response.json({status:"department_retry"},{status:503});
 const result=await response.json();
 return result.status==="recorded"?Response.json({status:"recorded"}):Response.json({status:"department_retry"},{status:503});
 }catch{return Response.json({status:"retry"},{status:503});}
}
