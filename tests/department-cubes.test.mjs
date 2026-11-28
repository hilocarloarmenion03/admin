import assert from "node:assert/strict";
import test from "node:test";
import { calendarPeriods, displayValue, factIndex } from "../app/executive/_reports/model.ts";

test("inventory uses the closing day in the selection and preserves unknowns",()=>{
  const days=["2026-01-01","2026-01-02"];
  const base={coverage:"released",sku_id:"A",warehouse_id:"W",on_hand:11,inventory_value_centavos:null};
  const index=factIndex([{...base,period:days[0]}, {...base,period:days[1],on_hand:9}], "inventory");
  const cell=(metric,locations=[])=>displayValue(index,"inventory",days,["A"],locations,metric);
  assert.equal(cell("on_hand"),"9");
  assert.equal(cell("on_hand",["Unreported"]),"Unavailable");
  assert.equal(cell("inventory_value_centavos"),"Unavailable");
  assert.equal(displayValue(index,"inventory",[...days,"2026-01-03"],["A"],[],"on_hand"),"Unavailable");
});
test("viewing rollups reconcile and withheld or missing months prevent a total",()=>{
  const days=calendarPeriods("2025-12-01","2026-03-01",true);
  const base={coverage:"released",title_id:"A",watch_starts:20,watch_completions:10,title_distinct_viewers:11};
  const index=factIndex([{...base,period:days[0]}, {...base,period:days[1],watch_starts:30}, {period:days[2],coverage:"withheld"}],"viewing");
  const cell=(selected,metric)=>displayValue(index,"viewing",selected,["A"],[],metric);
  assert.equal(cell(days.slice(0,2),"completion_rate"),"40.0%");
  assert.equal(cell(days.slice(0,2),"title_distinct_viewers"),"Unavailable");
  assert.equal(cell(days.slice(1,3),"watch_starts"),"Withheld");
  assert.equal(cell([days[3]],"watch_starts"),"Unavailable");
});
