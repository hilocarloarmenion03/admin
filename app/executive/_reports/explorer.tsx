"use client";

import { useMemo, useState } from "react";
import { calendarPeriods, displayValue, factIndex, groupKey, labels, measures, type Measure, type ReportRow, type Subject } from "./model";
import styles from "./reports.module.css";

function MultiFilter({name,values,selected,onChange}:{name:string;values:string[];selected:string[];onChange:(values:string[])=>void}) {
  return <details className={styles.filter}><summary>{name} · {selected.length || "All"}</summary>
    <button onClick={()=>onChange([])}>Show all</button>
    {values.map(value=><label key={value}><input type="checkbox" checked={selected.includes(value)}
      onChange={event=>onChange(event.target.checked ? [...selected,value] : selected.filter(v=>v!==value))}/>{value}</label>)}
  </details>;
}

export default function Explorer({subject,rows}:{subject:Subject;rows:ReportRow[]}) {
  const stock = subject === "inventory";
  const memberName = stock ? "SKU" : "Title";
  const index = useMemo(()=>factIndex(rows,subject),[rows,subject]);
  const manifests = useMemo(()=>new Map(rows.map(row=>[row.period,row])),[rows]);
  const dates = useMemo(()=>[...index.keys()].sort(),[index]);
  const [first,last] = [dates[0],dates[dates.length-1]];
  const [from,setFrom] = useState(stock ? last : first);
  const [through,setThrough] = useState(last);
  const [depth,setDepth] = useState(stock ? 3 : 2);
  const [focus,setFocus] = useState<{depth:number;key:string}|null>(null);
  const [pivot,setPivot] = useState(false);
  const [metric,setMetric] = useState<Measure>(measures[subject][0]);
  const [selected,setSelected] = useState<string[]>([]);
  const [locations,setLocations] = useState<string[]>([]);
  const levels = stock ? ["Year","Quarter","Month","Day"] : ["Year","Quarter","Month"];
  const members = useMemo(()=>[...new Set(rows.flatMap(row=>(stock ? row.sku_id : row.title_id) || []))].sort(),[rows,stock]);
  const warehouses = useMemo(()=>[...new Set(rows.flatMap(row=>row.warehouse_id || []))].sort(),[rows]);
  const shown = selected.length ? selected : members;
  const valid = from>=first && through<=last && from<=through && from!=="" && through!=="";
  const days = valid ? calendarPeriods(from,through,!stock).filter(day=>!focus || groupKey(day,focus.depth)===focus.key) : [];
  const groups = new Map<string,string[]>();
  for (const day of days) {
    const key = groupKey(day,depth);
    const list = groups.get(key) ?? [];
    list.push(day);
    groups.set(key,list);
  }
  const periods = [...groups.keys()];
  const periodName = (key:string)=>depth===levels.length-1 ? key : <button onClick={()=>{setFocus({depth,key});setDepth(depth+1);}}>{key}</button>;
  const value = (group:string|null,member:string|null)=>displayValue(index,subject, group===null ? days : groups.get(group) ?? [],member===null ? shown : [member],locations,metric);
  const displayDate = (date:string)=>stock ? date : date.slice(0,7);
  const inputDate = (date:string)=>stock || !date ? date : date+"-01";
  const cols = pivot ? periods : shown;
  const axes = pivot ? shown : periods;
  return <section className={styles.report}>
    <div className={styles.controls}>
      <label>Measure<select value={metric} onChange={e=>setMetric(e.target.value as Measure)}>
        {measures[subject].map(m=><option key={m} value={m}>{labels[m]}</option>)}</select></label>
      <label>From<input type={stock?"date":"month"} min={displayDate(first)} max={displayDate(last)}
        value={displayDate(from)} onChange={e=>{setFrom(inputDate(e.target.value));setFocus(null);}}/></label>
      <label>Through<input type={stock?"date":"month"} min={displayDate(first)} max={displayDate(last)}
        value={displayDate(through)} onChange={e=>{setThrough(inputDate(e.target.value));setFocus(null);}}/></label>
      <label>Group dates by<select value={depth} onChange={e=>{setDepth(Number(e.target.value));setFocus(null);}}>
        {levels.map((level,i)=><option key={level} value={i}>{level}</option>)}</select></label>
    </div>
    <div className={styles.tools}><MultiFilter name={memberName} values={members} selected={selected} onChange={setSelected}/>
      {stock && <MultiFilter name="Warehouse" values={warehouses} selected={locations} onChange={setLocations}/>}
      <button onClick={()=>setPivot(!pivot)}>Swap axes</button>
      <button disabled={!depth} onClick={()=>{setDepth(depth-1);setFocus(null);}}>Roll up</button>
      {focus && <button onClick={()=>setFocus(null)}>Clear focus on {focus.key}</button>}
    </div>
    <p>{stock ? "Each balance uses the closing snapshot on the last selected Manila day in its column or row." :
      "Viewing belongs to the Manila month the attempt started. Distinct viewers are available for one title and month."}</p>
    {!valid ? <p role="status">Choose a date range from {displayDate(first)} through {displayDate(last)}.</p> :
    <div className={styles.scroll}><table><caption>{labels[metric]}</caption><thead><tr>
      <th scope="col">{pivot ? memberName : levels[depth]}</th>{cols.map(col=><th key={col} scope="col">{pivot ? periodName(col) : col}</th>)}<th>Total</th>
    </tr></thead><tbody>{axes.map(row=><tr key={row}><th scope="row">{pivot ? row : periodName(row)}</th>
      {cols.map(col=><td key={col}>{pivot ? value(col,row) : value(row,col)}</td>)}<td>{pivot ? value(null,row) : value(row,null)}</td>
    </tr>)}</tbody><tfoot><tr><th>Total</th>{cols.map(col=><td key={col}>{pivot ? value(col,null) : value(null,col)}</td>)}<td>{value(null,null)}</td></tr></tfoot></table></div>}
    <details><summary>Publication coverage</summary><ul>{days.map(day=>{
      const row = manifests.get(day);
      return <li key={day}>{displayDate(day)} · {row ? (row.coverage==="released"?"Published":row.coverage==="withheld"?"Withheld":"Verified empty")+" · Revision "+row.revision+" · Source through "+row.through_time : "Unavailable"}</li>;
    })}</ul></details>
  </section>;
}
