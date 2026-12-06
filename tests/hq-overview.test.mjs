import test from "node:test";import assert from "node:assert/strict";import {summarizeDirectory,summarizeCases,summarizeTechnicalStaff,summarizeTechnicalOperations} from "../lib/reporting/hq-overview.ts";
test("directory counts only actual released and verified empty periods",()=>{const rows=[{dataset:"a",latest_period:"2026-11-01",coverage:"released"},{dataset:"b",latest_period:"2026-11-01",coverage:"no_data"},{dataset:"c",latest_period:null,coverage:null}];const r=summarizeDirectory(rows);assert.equal(r.authorized,3);assert.equal(r.published,2);assert.equal(summarizeDirectory([...rows,rows[0]]),null);assert.equal(summarizeDirectory(null),null);});
test("case counts use recorded outcomes, not invented history",()=>{assert.deepEqual(summarizeCases([{id:"a",outcome:null},{id:"b",outcome:"investigate"}]),{pending:1,resolved:1,investigations:1});assert.equal(summarizeCases([{id:"a",outcome:null},{id:"a",outcome:null}]),null);assert.equal(summarizeCases(null),null);});

test("technical count respects confirmed status and rejects invalid duplicate roles",()=>{
 const a={id:"a",role:"executive",confirmed:true},b={id:"b",role:"tech_admin",confirmed:false};
 assert.deepEqual(summarizeTechnicalStaff([a,b]),{total:2,unconfirmed:1,executives:1,technical:1});
 assert.equal(summarizeTechnicalStaff([a,a]),null);assert.equal(summarizeTechnicalStaff([{...a,role:"owner"}]),null);assert.equal(summarizeTechnicalStaff(null),null);
});
test("technical checked routes and enabled jobs are not the same as real job success",()=>{
 const q={checked_at:"2026-12-05T00:00:00Z",routes:[{name:"A",dataset:"manga",state:"checked",failures:0},{name:"A",dataset:"anime",state:"stale",failures:1}],jobs:[{name:"sync",active:true},{name:"retention",active:false}]};
 assert.deepEqual(summarizeTechnicalOperations(q),{observed:q.checked_at,routes:2,checked:1,attention:1,jobs:2,enabled:1,disabled:1});
 assert.equal(summarizeTechnicalOperations({...q,routes:[q.routes[0],q.routes[0]]}),null);assert.equal(summarizeTechnicalOperations({...q,jobs:[q.jobs[0],q.jobs[0]]}),null);assert.equal(summarizeTechnicalOperations({}),null);
});

test("investigation count excludes declined and returned proposals",()=>assert.equal(summarizeCases([{id:"a",outcome:"decline"},{id:"b",outcome:"return"},{id:"c",outcome:"investigate"}]).investigations,1));

test("published withheld status is counted separately from missing coverage",()=>{const r=summarizeDirectory([{dataset:"a",latest_period:"2026-11-01",coverage:"withheld"},{dataset:"b",latest_period:null,coverage:null}]);assert.equal(r.authorized,2);assert.equal(r.published,1);assert.equal(r.withheld,1);});
