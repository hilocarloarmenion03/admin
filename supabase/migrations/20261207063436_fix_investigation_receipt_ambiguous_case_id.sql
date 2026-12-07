-- Fix populated receipt import: qualify the PL/pgSQL case variable distinctly from proposals.id.
CREATE OR REPLACE FUNCTION hq_opportunities.import_receipt(packet jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
 SET "TimeZone" TO 'UTC'
AS $function$
declare v_case_id uuid:=(packet->>'hq_case')::uuid; original jsonb; ack timestamptz:=(packet->>'acknowledged_at')::timestamptz; finished timestamptz:=(packet->>'recorded_at')::timestamptz; fp text;
begin
 if jsonb_typeof(packet) is distinct from 'object' or not(packet ?& array['hq_case','decision_digest','acknowledged_at','conclusion','findings','recorded_at']) or packet-array['hq_case','decision_digest','acknowledged_at','conclusion','findings','recorded_at']<>'{}'::jsonb then raise exception 'Invalid receipt'; end if;
 -- Preserve historical receipt after evidence expiry, but verify it is tied to exact recorded investigate decision.
 select jsonb_build_object('hq_case',p.id,'source_case',p.source_case,'revision',p.revision,'path',p.path,'subject_ref',p.subject_ref,'decided_at',d.decided_at,'decision_reason',d.reason,'product_category',p.product_category,'outcome',d.outcome) into original
 from hq_opportunities.proposals p join hq_opportunities.decisions d on d.proposal_id=p.id join hq_opportunities.case_binding b on b.proposal_id=p.id where p.id=v_case_id and d.outcome='investigate';
 fp:=encode(sha256(convert_to(original::text,'UTF8')),'hex');
 if original is null or fp is distinct from packet->>'decision_digest' or ack is null or ack<(original->>'decided_at')::timestamptz or ack>now() then raise exception 'Receipt does not match decision'; end if;
 if packet->>'conclusion' is null then
 if packet->>'findings' is not null or finished is not null then raise exception 'Incomplete result'; end if;
 else
 if finished is null or finished<ack or finished>now() or packet->>'findings' is null then raise exception 'Invalid findings'; end if;
 end if;
 insert into hq_opportunities.receipts(proposal_id,decision_digest,acknowledged_at) values(v_case_id,fp,ack) on conflict(proposal_id) do nothing;
 if not exists(select 1 from hq_opportunities.receipts a where a.proposal_id=v_case_id and a.decision_digest=fp and a.acknowledged_at=ack) then raise exception 'Conflicting receipt'; end if;
 if packet->>'conclusion' is not null then
 insert into hq_opportunities.results(proposal_id,conclusion,findings,recorded_at) values(v_case_id,packet->>'conclusion',packet->>'findings',finished) on conflict(proposal_id) do nothing;
 if not exists(select 1 from hq_opportunities.results r where r.proposal_id=v_case_id and r.conclusion=packet->>'conclusion' and r.findings=packet->>'findings' and r.recorded_at=finished) then raise exception 'Conflicting result'; end if;
 end if;
end $function$;
