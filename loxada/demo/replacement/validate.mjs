import assert from "node:assert/strict";import {readFileSync} from "node:fs";
const p=JSON.parse(readFileSync(new URL("./roster.json",import.meta.url),"utf8"));
assert.equal(p.accounts.length,70);const byKey=new Map(p.accounts.map(a=>[a.key,a]));assert.equal(byKey.size,70);
const roleCounts=new Map();const loginKeys=new Set();
for(const a of p.accounts){const k=a.system+":"+a.role;roleCounts.set(k,(roleCounts.get(k)||0)+1);const login=a.system+":"+a.email;assert(!loginKeys.has(login));loginKeys.add(login);assert(/^[a-z]+[1-5]@mail\.com$/.test(a.email));}
assert.equal(roleCounts.size,14);assert([...roleCounts.values()].every(n=>n===5));assert.equal(p.customerCases.length,15);assert.equal(new Set(p.customerCases.map(x=>x.customer)).size,15);
for(const x of p.customerCases){const a=byKey.get(x.customer);assert(a&&a.system===x.system&&["reader","subscriber","buyer"].includes(a.role));assert(x.historyMonths>0&&x.historyMonths<=6);}
assert.equal(p.supplierCases.length,30);assert.equal(new Set(p.supplierCases.map(x=>x.supplier)).size,30);
for(const x of p.supplierCases){const s=byKey.get(x.supplier),a=byKey.get(x.admin),b=byKey.get(x.reviewer);assert(s&&a&&b);assert([s,a,b].every(v=>v.system===x.system));assert(a.role==="dept_admin"&&b.role==="dept_admin"&&a.key!==b.key);assert(["creator","publisher","licensor","prime_producer","wholesaler","manufacturer"].includes(s.role));assert(x.messages>0);assert(x.linkedCustomers.every(k=>byKey.get(k)?.system===x.system));}
for(const system of ["manga","anime","merch"]){assert.equal(new Set(p.customerCases.filter(x=>x.system===system).map(x=>x.scenario)).size,5);assert.equal(new Set(p.supplierCases.filter(x=>x.system===system).map(x=>x.stage)).size,5);}
console.log("Validated planned roster: 70 identities, 14 roles, 15 distinct customer cases, 30 linked supplier cases; no database writes.");