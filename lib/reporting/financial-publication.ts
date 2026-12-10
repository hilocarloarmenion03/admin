export const financeDatasets={manga_book_sales_monthly:"Manga & Light Novel · Book sales",anime_subscriptions_monthly:"Anime · Subscriptions",merch_sales_monthly:"Merchandise · Sales"} as const;
export type FinanceDataset=keyof typeof financeDatasets;
export type ReleaseState="ready"|"queued"|"requested"|"staged"|"held"|"published";
export type FinanceRow={id:string;dataset:FinanceDataset;period:string;revision:number;state:ReleaseState;source_through:string|null;valid_until:string};
export function id(v:unknown):string|null{return typeof v==="string"&&/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v)?v:null;}
function timestamp(v:unknown){return typeof v==="string"&&Number.isFinite(Date.parse(v));}
export function releaseRows(raw:unknown):FinanceRow[]|null{
 if(!Array.isArray(raw))return null;
 const seen=new Set<string>();
 for(const x of raw){
  if(!x||!id(x.id)||seen.has(x.id)||!Object.hasOwn(financeDatasets,x.dataset)||typeof x.period!=="string"||!/^\d{4}-\d{2}-01$/.test(x.period)||!timestamp(x.period)||!Number.isSafeInteger(x.revision)||x.revision<1||!["ready","queued","requested","staged","held","published"].includes(x.state)||!timestamp(x.valid_until)||(x.source_through!==null&&!timestamp(x.source_through))||(["staged","published"].includes(x.state)&&!timestamp(x.source_through)))return null;
  seen.add(x.id);
 }
 return raw as FinanceRow[];
}
export function permittedAction(row:FinanceRow,now:number):"stage"|"publish"|null{
 if(!Number.isFinite(now)||Date.parse(row.valid_until)<=now)return null;
 if(row.state==="ready")return "stage";
 if(row.state==="staged")return "publish";
 return null;
}
export function actionOutcome(action:unknown,result:unknown):string|null{
 if(action==="stage"&&typeof result==="string"&&["queued","requested","staged","held"].includes(result))return result;
 if(action==="publish"&&(result==="published"||result==="held"))return result;
 return null;
}
export type CaseDetail={delivery_status:string|null;delivered_at:string|null;acknowledged_at:string|null;findings_received_at:string|null;conclusion:string|null};
export function followup(outcome:string|null,detail:CaseDetail|null):string{
 if(outcome===null)return "Pending executive review";
 if(outcome!=="investigate")return outcome==="return"?"Returned for information":"Declined";
 if(!detail)return "Delivery status unavailable";
 switch(detail.delivery_status){
 case "awaiting_review":return "Awaiting disclosure review";
 case "awaiting_receipt":return "Awaiting departmental receipt";
 case "on_hold":return "Investigation on hold";
 case "unconfirmed":return "Current delivery unconfirmed";
 case "active":return detail.conclusion?"Findings available":detail.findings_received_at?"Findings disclosure unavailable":detail.acknowledged_at?"Acknowledged — awaiting findings":"Delivered — awaiting acknowledgment";
 default:return "Delivery status unavailable";
 }
}

// Milestones describe confirmed historical evidence, not current authorization or commercial execution.
export function investigationMilestones(detail:CaseDetail|null){
 const at=(v:unknown):string|null=>timestamp(v)?v as string:null;
 return [{label:"Department receipt",at:at(detail?.delivered_at)},{label:"Acknowledgment",at:at(detail?.acknowledged_at)},{label:"Findings received",at:at(detail?.findings_received_at)}];
}
