"use client";

import {useMemo, useState, useTransition} from "react";
import {ChevronRight, SlidersHorizontal} from "lucide-react";
import {memberKey, calendarPeriods, displayValue, factIndex, groupKey, labels, measures, type Measure, type ReportRow, type Subject} from "./model";
import {readingIndex, readingValue, type ReadingRow, type Measure as ReadingMeasure} from "../reading/reading-model";
import {directory} from "./directory";
import {questions} from "./questions";
import styles from "./reports.module.css";

type Props = {subject:Subject;rows:ReportRow[]} | {subject:"reading";rows:ReadingRow[]};
const readingLabels = {read_starts:"Reading starts",read_completions:"Completed reads",title_distinct_readers:"Distinct readers",completion_rate:"Completion rate"};
const names = {...labels,...readingLabels};

function prepare(props:Props) {
  if(props.subject==="reading"){
    const index=readingIndex(props.rows);
    return {
      records:[...index].map(([month,p])=>({period:month+"-01",coverage:p.coverage,revision:p.revision,through_time:p.through_time})),
      members:[...new Set(props.rows.flatMap(r=>r.work_id ? [r.work_id] : []))].sort(),locations:[] as string[],
      value:(days:string[],members:string[],_locations:string[],metric:string)=>readingValue(index,days.map(d=>d.slice(0,7)),members,metric as ReadingMeasure)
    };
  }
  const index=factIndex(props.rows,props.subject);
  const format=props.subject==="books";
  return {
    records:[...index].map(([period,p])=>({period,coverage:p.coverage,revision:p.revision,through_time:p.through_time})),members:[...new Set(props.rows.flatMap(r=>memberKey(props.subject,r)||[]))].sort(),
    locations:[...new Set(props.rows.flatMap(r=>(format?r.format:r.warehouse_id)||[]))].sort(),
    value:(days:string[],members:string[],locations:string[],metric:string)=>displayValue(index,props.subject,days,members,locations,metric as Measure)
  };
}
function Filter({label,options,chosen,onChange}:{label:string;options:string[];chosen:string[];onChange:(v:string[])=>void}){
  return <details className={styles.filter}><summary>{label} · {chosen.length || "All"}</summary>
    <button type="button" onClick={()=>onChange([])}>Clear selection</button>
    {options.map(v=><label key={v}><input type="checkbox" checked={chosen.includes(v)} onChange={e=>onChange(e.target.checked?[...chosen,v]:chosen.filter(x=>x!==v))}/>{v}</label>)}
  </details>;
}
export default function Explorer(props:Props){
  const {subject,rows}=props;
  const source=useMemo(()=>prepare({subject,rows} as Props),[subject,rows]);
  const dates=useMemo(()=>[...new Set(source.records.map(r=>r.period))].sort(),[source]);
  const manifests=useMemo(()=>new Map(source.records.map(r=>[r.period,r])),[source]);
  const first=dates[0], last=dates[dates.length-1];
  const stock=subject==="inventory", leaf=stock?3:2;
  const memberLabel=directory[subject].member;
  const levels=["Year","Quarter","Month",...(stock?["Day"]:[])];
  const presets=questions[subject];
  const [preset,setPreset]=useState<number|null>(0);
  const [metric,setMetric]=useState(presets[0].metric);
  const [from,setFrom]=useState(last),[to,setTo]=useState(last);
  const [depth,setDepth]=useState(leaf),[pivot,setPivot]=useState(true);
  const [path,setPath]=useState<{key:string;level:number}[]>([]);
  const [members,setMembers]=useState<string[]>([]),[locations,setLocations]=useState<string[]>([]);
  const [compare,setCompare]=useState("");
  const [pending,transition]=useTransition();
  const focus=path[path.length-1];
  const valid=Boolean(first&&last&&from&&to&&from>=first&&to<=last&&from<=to);
  const days=valid?calendarPeriods(from,to,!stock).filter(d=>!focus || groupKey(d,focus.level)===focus.key):[];
  const groups=new Map<string,string[]>();
  for(const day of days){const key=groupKey(day,depth);const group=groups.get(key)??[];group.push(day);groups.set(key,group);}
  const periods=[...groups.keys()], shown=members.length?members:source.members;
  const measureName=names[metric as keyof typeof names];
  const showDate=(d:string|undefined)=>!d?"":stock?d:d.slice(0,7);
  const inputDate=(d:string)=>stock||!d?d:d+"-01";
  const read=(dates:string[],who:string[])=>source.value(dates,who,locations,metric);
  const choose=(i:number)=>transition(()=>{
    const q=presets[i]; setPreset(i);setMetric(q.metric);setFrom(q.latest?last:first);setTo(last);
    setDepth(q.latest?leaf:0);setPivot(q.latest);setPath([]);setMembers([]);setLocations([]);setCompare("");
  });
  const periodHeading=(p:string)=>depth===leaf?p:<button onClick={()=>transition(()=>{setPath([...path,{key:p,level:depth}]);setDepth(depth+1);})} aria-label={"Drill into "+p}>{p} <ChevronRight size={14} aria-hidden/></button>;
  const memberHeading=(m:string)=>shown.length>1?<button aria-label={"Focus on "+m} onClick={()=>transition(()=>setMembers([m]))}>{m}</button>:m;
  const rowNames=pivot?shown:periods,colNames=pivot?periods:shown;
  const axisName=pivot?memberLabel:levels[depth];
  const rowTotal=(key:string)=>pivot?read(days,[key]):read(groups.get(key)??[],shown);
  const cell=(row:string,col:string)=>read(groups.get(pivot?col:row)??[],[pivot?row:col]);
  return <section className={styles.report}>
    <fieldset className={styles.questions}><legend>Choose a question</legend>{presets.map((q,i)=><button type="button" key={q.label} aria-pressed={preset===i} onClick={()=>choose(i)}>{q.label}</button>)}</fieldset>
    <div className={styles.result} aria-busy={pending}>
      <div><p>{measureName}</p><strong>{valid?read(days,shown):"Unavailable"}</strong>
        <small>{valid?showDate(days[0]||from)+" – "+showDate(days[days.length-1]||to):"Select a valid period"}</small></div>
      {compare && <div><p>Comparison · {showDate(compare)}</p><strong>{read([compare],shown)}</strong><small>Same measure and filters</small></div>}
    </div>
    <details className={styles.options}><summary><SlidersHorizontal size={16} aria-hidden/> More filters</summary>
      <div className={styles.controls}>
        <label>Measure<select value={metric} onChange={e=>{setMetric(e.target.value);setPreset(null);}}>
          {(subject==="reading"?Object.keys(readingLabels):measures[subject]).map(m=><option value={m} key={m}>{names[m as keyof typeof names]}</option>)}
        </select></label>
        <label>From<input type={stock?"date":"month"} value={showDate(from)} min={showDate(first)} max={showDate(last)} onChange={e=>{setFrom(inputDate(e.target.value));setPath([]);setPreset(null);}}/></label>
        <label>Through<input type={stock?"date":"month"} value={showDate(to)} min={showDate(first)} max={showDate(last)} onChange={e=>{setTo(inputDate(e.target.value));setPath([]);setPreset(null);}}/></label>
        <label>Compare with one {stock?"day":"month"}<select value={compare} onChange={e=>setCompare(e.target.value)}><option value="">No comparison</option>{dates.map(d=><option key={d} value={d}>{showDate(d)}</option>)}</select></label>
        <Filter label={memberLabel} options={source.members} chosen={members} onChange={setMembers}/>
        {(stock||subject==="books")&&<Filter label={stock?"Warehouse":"Format"} options={source.locations} chosen={locations} onChange={setLocations}/>}
      </div>
    </details>
    <nav className={styles.toolbar} aria-label="Browse report">
      <label>Group by <select value={depth} onChange={e=>{setDepth(Number(e.target.value));setPath([]);}}>{levels.map((l,i)=><option key={l} value={i}>{l}</option>)}</select></label>
      <button disabled={!depth} onClick={()=>{setDepth(depth-1);setPath(path.filter(x=>x.level<depth-1));}}>Roll up</button>
      <button onClick={()=>setPivot(!pivot)}>{pivot?"Browse by "+levels[depth].toLowerCase():"Browse by "+memberLabel.toLowerCase()}</button>
      {members.length>0&&<button onClick={()=>setMembers([])}>All {memberLabel.toLowerCase()}s</button>}
      {focus&&<button onClick={()=>setPath([])}>Clear focus · {focus.key}</button>}
    </nav>
    <span className="sr-only" role="status">{pending?"Updating analysis":"Analysis ready"}</span>
    {!valid ? <p role="status">Choose a reporting period between {showDate(first)} and {showDate(last)}.</p> :
      <><div className={styles.summaries} aria-label={measureName+" by "+axisName.toLowerCase()}>
        {rowNames.map(row=><article key={row}>
          <h3>{pivot?memberHeading(row):periodHeading(row)}</h3>
          <p>{rowTotal(row)}</p>
          <details><summary>{pivot?"Breakdown by "+levels[depth].toLowerCase():"Breakdown by "+memberLabel.toLowerCase()}</summary>
            <dl>{colNames.map(col=><div key={col}>
              <dt>{pivot?periodHeading(col):memberHeading(col)}</dt>
              <dd>{cell(row,col)}</dd>
            </div>)}</dl>
          </details>
        </article>)}
        </div><details className={styles.sheet}><summary>Open comparison table</summary>
      <div className={styles.scroll} tabIndex={0} role="region" aria-label="Analysis table"><table><caption>{measureName} by {memberLabel.toLowerCase()} and {levels[depth].toLowerCase()}</caption>
        <thead><tr><th scope="col">{pivot?memberLabel:levels[depth]}</th>{colNames.map(c=><th scope="col" key={c}>{pivot?periodHeading(c):memberHeading(c)}</th>)}<th scope="col">Total</th></tr></thead>
        <tbody>{rowNames.map(r=><tr key={r}><th scope="row">{pivot?memberHeading(r):periodHeading(r)}</th>
          {colNames.map(c=><td key={c}>{read(groups.get(pivot?c:r)??[],[pivot?r:c])}</td>)}<td>{pivot?read(days,[r]):read(groups.get(r)??[],shown)}</td></tr>)}</tbody>
        <tfoot><tr><th scope="row">Total</th>{colNames.map(c=><td key={c}>{pivot?read(groups.get(c)??[],shown):read(days,[c])}</td>)}<td>{read(days,shown)}</td></tr></tfoot>
      </table></div></details></>}
    <details className={styles.coverage}><summary>Publication coverage</summary>
      <p>{stock?"Balances use the last selected Manila day.":subject==="subscriptions"?"Month-end active plans use the closing month. Revenue follows earned service.":subject==="books"?"Book revenue follows delivered access or goods. Approved credits and confirmed refunds use separate dates.":subject==="sales"?"Net sales follow verified delivery and effective credits. Missing matched costs also make gross profit unavailable.":"Distinct people can be counted for one title and month."}</p>
      <ul>{days.map(d=>{const r=manifests.get(d);return <li key={d}>{showDate(d)} · {r?(r.coverage==="released"?"Published":r.coverage==="withheld"?"Withheld":r.coverage==="no_data"?"Verified empty":"Inconsistent publication — unavailable")+" · Revision "+r.revision+" · Source through "+r.through_time:"Unavailable"}</li>;})}</ul>
    </details>
  </section>;
}
