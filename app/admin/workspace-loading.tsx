"use client";
import {useSearchParams} from "next/navigation";
export default function WorkspaceLoading({area}:{area:"staff"|"permissions"|"requests"|"staff-request"|"systems"|"audit"}){
 const q=useSearchParams();const incidents=area==="systems"&&q.get("section")==="incidents";const jobs=area==="systems"&&q.get("section")==="jobs",route=area==="systems"&&!!q.get("route"),job=jobs&&!!q.get("job");
 const request=area==="requests"||area==="staff-request"||area==="permissions"&&!!q.get("view")&&q.get("view")!=="directory";
 const master=area==="staff"||area==="permissions"&&!request||area==="audit"||request&&area!=="requests";
 const count=area==="permissions"?2:3;
 const bar=(w:string,h="14px")=><div aria-hidden="true" className="animate-pulse motion-reduce:animate-none rounded bg-slate-200" style={{width:w,height:h,maxWidth:"100%"}}/>;
 const tabs=(n:number)=><div className="hq-tabs" aria-hidden="true">{Array.from({length:n},(_,i)=><div key={i} style={{width:110,padding:"8px 0"}}>{bar("90%","24px")}</div>)}</div>;
 const filters=(n:number)=><div className="hq-compact-filters" aria-hidden="true">{Array.from({length:n},(_,i)=><div key={i} style={{display:"grid",gap:4}}>{bar("70px")}{bar("100%","44px")}</div>)}</div>;
 const rows=(n:number)=>Array.from({length:n},(_,i)=><div className="hq-record-link" key={i} aria-hidden="true">{bar(i%2?"65%":"80%")}{bar("55%","12px")}</div>);
 const table=(n:number)=><div className="hq-record-scroll" aria-hidden="true">{rows(n)}</div>;
 const detail=<div className="hq-record-detail" aria-hidden="true">{bar("75%","20px")}{Array.from({length:4},(_,i)=><div className="hq-dept-row" key={i}>{bar("42%")}{bar("45%")}</div>)}</div>;
 return <main className="hq-dashboard" role="status" aria-live="polite"><span className="sr-only">Loading {area==="audit"?"audit logs":area==="systems"?"systems":"access"}…</span>{bar("160px","30px")}{area!=="audit"&&tabs(area==="systems"?4:3)}
 <section className={"hq-panel hq-record-workspace "+(area==="audit"?"hq-audit-workspace":area==="systems"?"hq-sync-workspace":"hq-staff-workspace")}>
 {area==="audit"?<>{tabs(3)}{filters(3)}{bar("120px","24px")}{bar("150px","20px")}</>:request?<>{tabs(3)}{bar("120px")}</>:area==="systems"?(incidents?tabs(2):jobs?bar("170px","24px"):filters(3)):<>{filters(count)}{area==="staff"&&bar("120px","24px")}</>}
 {bar("130px")}
 {route||job||incidents&&!!q.get("incident")?<>{detail}{job&&table(4)}</>:master?<div className={"hq-record-grid"+((q.get("staff")||q.get("record"))?" hq-record-selected":"")}><div className="hq-record-list hq-record-scroll">{rows(5)}</div>{detail}</div>:table(5)}
 </section></main>;
}
