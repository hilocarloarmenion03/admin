import assert from "node:assert/strict";
import {test} from "node:test";
import {readFileSync} from "node:fs";
import {runInNewContext} from "node:vm";
import crypto from "node:crypto";
import ts from "typescript";
const source=readFileSync(new URL("../app/api/payments/xendit/route.ts",import.meta.url),"utf8");
const code=ts.transpileModule(source,{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText;
const order="572a9fd4-617c-4a64-8dd6-8c5ed2168ca0",paymentId="py-1402feb0-bb79-47ae-9d1e-e69394d3949c";
function harness(){
 const env={VERCEL_ENV:"preview",XENDIT_TEST_ENABLED:"true",XENDIT_TEST_WEBHOOK_TOKEN:"fixture-token",XENDIT_TEST_MANGA_ORIGIN:"https://manga-fixture.vercel.app",XENDIT_TEST_ANIME_ORIGIN:"https://anime-fixture.vercel.app",XENDIT_TEST_MERCH_ORIGIN:"https://merch-fixture.vercel.app"};
 const calls=[];let upstream=200;
 const exports={};
 runInNewContext(code,{exports,require:id=>{assert.equal(id,"node:crypto");return crypto;},process:{env},fetch:async(url,options)=>{calls.push({url,options});return Response.json({status:upstream===200?"recorded":"retry"},{status:upstream});},Buffer,URL,Response,Request,AbortSignal});
 const body=(d="manga")=>({event:"payment.capture",data:{payment_id:paymentId,reference_id:"loxada-test-"+d+"-"+order,customer:"never-forward",amount:200}});
 const send=(event=body(),token="fixture-token")=>exports.POST(new Request("https://hq-fixture.vercel.app/api/payments/xendit",{method:"POST",headers:{"x-callback-token":token},body:JSON.stringify(event)}));
 return {env,calls,body,send,fail:()=>{upstream=503;}};
}
test("only test preview with correct token can forward",async()=>{const h=harness();assert.equal((await h.send(h.body(),"bad")).status,401);h.env.VERCEL_ENV="production";assert.equal((await h.send()).status,503);assert.equal(h.calls.length,0);});
test("all three department prefixes route exactly, no customer data forwarded",async()=>{const h=harness();for(const d of ["manga","anime","merch"]){assert.equal((await h.send(h.body(d))).status,200);const c=h.calls.at(-1);assert.equal(c.url,"https://"+d+"-fixture.vercel.app/api/payments/xendit");assert.deepEqual(JSON.parse(c.options.body),{event:"payment.capture",payment_id:paymentId,reference_id:"loxada-test-"+d+"-"+order});}});
test("unknown references and non-capture events never forward",async()=>{const h=harness();assert.equal((await h.send(h.body("unknown"))).status,422);assert.equal((await h.send({...h.body(),event:"payment.failure"})).status,200);assert.equal((await h.send({...h.body(),event:"payment.authorization"})).status,200);assert.equal(h.calls.length,0);});
test("invalid or production target and upstream failure are retryable",async()=>{const h=harness();for(const value of ["https://anime-rust-zeta.vercel.app","https://evil.invalid","http://anime-fixture.vercel.app"]){h.env.XENDIT_TEST_ANIME_ORIGIN=value;assert.equal((await h.send(h.body("anime"))).status,503);}assert.equal(h.calls.length,0);h.fail();assert.equal((await h.send()).status,503);assert.equal(h.calls.length,1);});

test("school mode routes only to the three actual department deployments",async()=>{const h=harness();Object.assign(h.env,{VERCEL_ENV:"production",XENDIT_SCHOOL_DEPLOYMENT:"true",XENDIT_TEST_ANIME_ORIGIN:"https://evil.invalid"});for(const [d,host] of [["manga","mangalightnovel-da1l.vercel.app"],["anime","anime-rust-zeta.vercel.app"],["merch","merch-three-fawn.vercel.app"]]){assert.equal((await h.send(h.body(d))).status,200);assert.equal(h.calls.at(-1).url,"https://"+host+"/api/payments/xendit");}});


test("school dashboard out-of-scope card event is acknowledged without payment processing",async()=>{
 const h=harness();
 Object.assign(h.env,{VERCEL_ENV:"production",XENDIT_SCHOOL_DEPLOYMENT:"true"});
 const e=h.body();Object.assign(e.data,{reference_id:"dashboard-sample",type:"PAY",country:"ID",currency:"IDR",channel_code:"CARDS",status:"SUCCEEDED"});
 const r=await h.send(e);assert.equal(r.status,200);assert.equal((await r.json()).status,"ignored_unsupported_channel");
 assert.equal((await h.send(e,"bad")).status,401);
 for(const patch of [{country:"PH"},{currency:"PHP"},{channel_code:"GCASH"},{reference_id:"loxada-test-malformed"}]){
  assert.equal((await h.send({...e,data:{...e.data,...patch}})).status,422);
 }
 assert.equal(h.calls.length,0);
});
