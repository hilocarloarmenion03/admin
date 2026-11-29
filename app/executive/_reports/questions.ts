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
  inventory: [
    {label:"What stock is available?", metric:"available", latest:true},
    {label:"How has stock on hand changed?", metric:"on_hand", latest:false},
    {label:"What is our inventory worth?", metric:"inventory_value_centavos", latest:true}
  ]
};
export type CubeSubject = keyof typeof questions;
