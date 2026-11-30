export const questions = {
  reading: [
    {label:"Which works are readers starting?", metric:"read_starts", latest:true},
    {label:"How does completion change over time?", metric:"completion_rate", latest:false},
    {label:"How many readers reached each work?", metric:"title_distinct_readers", latest:true}
  ],
  viewing: [
    {label:"Which titles are viewers starting?", metric:"watch_starts", latest:true},
    {label:"How does viewing time change?", metric:"watch_seconds", latest:false},
    {label:"Which titles are viewers finishing?", metric:"completion_rate", latest:true}
  ],
  books: [
    {label:"How many books were delivered?",metric:"units_delivered",latest:true},
    {label:"How have earned sales changed?",metric:"earned_sales_centavos",latest:false},
    {label:"How much cash was refunded?",metric:"cash_refund_centavos",latest:true}
  ],
  subscriptions: [
    {label:"How many paid periods started?",metric:"paid_period_starts",latest:true},
    {label:"How many plans were active at month end?",metric:"month_end_active",latest:true},
    {label:"How much service revenue was earned?",metric:"recognized_plan_revenue_centavos",latest:false}
  ],
  sales: [
    {label:"How much did we sell?",metric:"recognized_net_sales_centavos",latest:true},
    {label:"What was gross profit?",metric:"gross_margin_centavos",latest:false},
    {label:"How many units were returned?",metric:"returned_units",latest:true}
  ],
  inventory: [
    {label:"What stock is available?", metric:"available", latest:true},
    {label:"How has stock on hand changed?", metric:"on_hand", latest:false},
    {label:"What is our inventory worth?", metric:"inventory_value_centavos", latest:true}
  ]
};
export type CubeSubject = keyof typeof questions;
