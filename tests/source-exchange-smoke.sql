-- Non-mutating smoke checks; no fabricated proposal or evidence.
do $test$
declare v jsonb; rejected boolean:=false; ts timestamptz:=statement_timestamp(); k uuid:=gen_random_uuid();
begin
 v:=hq_opportunities.accept_source_page('manga_title_engagement_monthly','tmqtsurxfkbftnijxxot',null,ts,jsonb_build_object('version',1,'project','tmqtsurxfkbftnijxxot','action','source_scan','observed_at',ts,'rows','[]'::jsonb));
 if (v->>'rows')::int<>0 or v->'feedback'<>'[]'::jsonb then raise exception 'Empty page'; end if;
 v:=hq_opportunities.accept_source_page('manga_title_engagement_monthly','tmqtsurxfkbftnijxxot',null,ts,jsonb_build_object('version',1,'project','tmqtsurxfkbftnijxxot','action','source_scan','observed_at',ts,'rows',jsonb_build_array(jsonb_build_object('case_id',k,'approval_ref',gen_random_uuid(),'packet',null))));
 if (v->>'rows')::int<>1 or v->'feedback'<>'[]'::jsonb then raise exception 'Unknown unavailable case';end if;
 begin perform hq_opportunities.accept_source_page('anime_title_viewing_monthly','tmqtsurxfkbftnijxxot',null,ts,'{}'::jsonb); exception when raise_exception then rejected:=true;end;
 if not rejected then raise exception 'Wrong route accepted';end if;
end $test$;
