import test from "node:test";
import assert from "node:assert/strict";
import {factIndex,displayValue,calendarPeriods,groupKey,monthlyHistory} from "../app/executive/_reports/model.ts";
import {readingIndex,readingValue,readingHistory} from "../app/executive/reading/reading-model.ts";
const m="2026-10-01",n="2026-11-01",meta={period:m,coverage:"released",revision:1,through_time:"2026-10-31T16:00:00Z"};
const fact=(subject,rows,days,ids,scope,metric)=>displayValue(factIndex(rows,subject),subject,days,ids,scope,metric);
const book=(id,format,units=3)=>({...meta,volume_id:id,format,units_delivered:units});
const view=(id,s,c)=>({...meta,title_id:id,watch_starts:s,watch_completions:c,title_distinct_viewers:10});
const read=(id,s,c)=>({month:m,coverage:meta.coverage,revision:meta.revision,through_time:meta.through_time,work_id:id,read_starts:s,read_completions:c,title_distinct_readers:10});
const stock=(period,sku_id,warehouse_id,available)=>({...meta,period,sku_id,warehouse_id,available});
test("all six grains reject duplicate fact keys before filtering",()=>{
 for(const [subject,row,ids,metric] of [
  ["books",book("A","digital"),["A"],"units_delivered"],
  ["viewing",view("A",20,10),["A"],"watch_starts"],
  ["subscriptions",{...meta,offer_id:"A",paid_period_starts:1},["A"],"paid_period_starts"],
  ["sales",{...meta,sku_id:"A",sold_units:2},["A"],"sold_units"],
  ["inventory",stock(m,"A","X",2),["A"],"available"]
 ])assert.equal(fact(subject,[row,{...row}],[m],ids,[],metric),"Unavailable");
 assert.equal(readingValue(readingIndex([read("A",20,10),read("A",20,10)]),[m.slice(0,7)],["A"],"read_starts"),"Unavailable");
});
test("whole publication rejects mixed revisions, timestamps, coverage, invalid identifiers",()=>{
 const a=book("A","digital");
 for(const b of [{...book("B","print"),revision:2},{...book("B","print"),through_time:"2026-10-30T00:00:00Z"},{...book("B","print"),coverage:"withheld"},{...book("B","other")}]){
  assert.equal(fact("books",[a,b],[m],["A"],[],"units_delivered"),"Unavailable");
 }
});
test("released facts, verified empty, withheld and absent partitions remain different",()=>{
 const empty={...meta,coverage:"no_data"},held={...meta,coverage:"withheld"};
 assert.equal(fact("books",[empty],[m],[],[],"units_delivered"),"0");
 assert.equal(fact("books",[held],[m],[],[],"units_delivered"),"Withheld");
 assert.equal(fact("books",[],[m],[],[],"units_delivered"),"Unavailable");
 assert.equal(fact("books",[{...empty,units_delivered:4}],[m],[],[],"units_delivered"),"Unavailable");
 assert.equal(fact("books",[empty,empty],[m],[],[],"units_delivered"),"Unavailable");
 assert.equal(fact("books",[meta],[m],[],[],"units_delivered"),"Unavailable");
});
test("format dice and pivot preserve totals and allow same volume across formats",()=>{
 const rows=[book("A","digital",2),book("A","print",3),book("B","digital",4),{...book("A","digital",5),period:n}];
 const get=(d,i,f=[])=>fact("books",rows,d,i,f,"units_delivered");
 assert.equal(get([m,n],["A","B"]),"14");
 assert.equal(get([m,n],["A","B"],["digital"]),"11");
 assert.equal(get([m],["A","B"]),"9");
 assert.equal(get([n],["A","B"]),"5");
 assert.equal(get([m,n],["A"]),"10");
 assert.equal(get([m,n],["B"]),"4");
 assert.equal(get([m,m],["A"]),"Unavailable");
});
test("completion uses weighted numerator and denominator, missing not zero",()=>{
 const rows=[view("A",20,10),view("B",80,20)];
 assert.equal(fact("viewing",rows,[m],["A","B"],[],"completion_rate"),"30.0%");
 assert.equal(fact("viewing",[view("A",0,0)],[m],["A"],[],"completion_rate"),"N/A");
 assert.equal(fact("viewing",[view("A",20,null)],[m],["A"],[],"completion_rate"),"Unavailable");
 assert.equal(fact("viewing",[view("A",20,21)],[m],["A"],[],"completion_rate"),"Unavailable");
 assert.equal(fact("viewing",rows,[m],["A","B"],[],"title_distinct_viewers"),"Unavailable");
 assert.equal(fact("viewing",rows,[m],["X"],[],"title_distinct_viewers"),"Unavailable");
});
test("reading weighted rate and exact-grain distinct counts",()=>{
 const idx=readingIndex([read("A",20,10),read("B",80,20)]);
 assert.equal(readingValue(idx,[m.slice(0,7)],["A","B"],"completion_rate"),"30.0%");
 assert.equal(readingValue(idx,[m.slice(0,7)],["A","B"],"title_distinct_readers"),"Unavailable");
 assert.equal(readingValue(idx,[m.slice(0,7)],["A"],"title_distinct_readers"),"10");
 assert.equal(readingValue(readingIndex([read("A",20,null)]),[m.slice(0,7)],["A"],"read_completions"),"Unavailable");
});
test("daily inventory and active plans take closing period, not sum",()=>{
 const rows=[stock(m,"A","X",3),stock(n,"A","X",5),stock(n,"A","Y",2)];
 assert.equal(fact("inventory",rows,[n,m],["A"],[],"available"),"7");
 assert.equal(fact("inventory",rows,[m,n],["A"],["Y"],"available"),"2");
 assert.equal(fact("inventory",rows,[m],["A"],["Y"],"available"),"Unavailable");
 assert.equal(fact("inventory",rows,[m,n],["B"],[],"available"),"Unavailable");
 const plans=[{...meta,offer_id:"P",month_end_active:3},{...meta,period:n,offer_id:"P",month_end_active:4}];
 assert.equal(fact("subscriptions",plans,[m,n],["P"],[],"month_end_active"),"4");
});
test("money remains exact, negative permitted only for signed measures",()=>{
 assert.equal(fact("sales",[{...meta,sku_id:"A",gross_margin_centavos:"-12345"}],[m],["A"],[],"gross_margin_centavos"),"−₱123.45");
 assert.equal(fact("sales",[{...meta,sku_id:"A",gross_margin_centavos:null}],[m],["A"],[],"gross_margin_centavos"),"Unavailable");
 assert.equal(fact("books",[{...book("A","digital"),earned_sales_centavos:"9007199254740993"}],[m],["A"],[],"earned_sales_centavos"),"₱90,071,992,547,409.93");
});
test("intelligence and OLAP agree on coverage, unsafe forecasts blocked",()=>{
 const a=book("A","digital",3);
 assert.deepEqual(monthlyHistory([a,{...meta,period:n,coverage:"no_data"}],"books","units_delivered",[m,n]),[{month:m,value:3},{month:n,value:0}]);
 assert.equal(monthlyHistory([a,a],"books","units_delivered",[m])[0].value,null);
 assert.equal(monthlyHistory([book("A","digital","9007199254740993")],"books","units_delivered",[m])[0].value,null);
 assert.equal(readingHistory([read("A",20,10)],[m])[0].value,20);
 assert.equal(readingHistory([read("A",20,10),read("A",20,10)],[m])[0].value,null);
});
test("calendar bounded and hierarchy preserves dates",()=>{
 assert.deepEqual(calendarPeriods(m,n,true),[m,n]);
 assert.equal(groupKey(m,1),"2026 Q4");
 assert.deepEqual(calendarPeriods("2026-02-30",n,false),[]);
 assert.deepEqual(calendarPeriods("2026-10-02",n,true),[]);
 assert.deepEqual(calendarPeriods("2020-01-01",n,false),[]);
});
