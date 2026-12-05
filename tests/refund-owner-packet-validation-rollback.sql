-- Run in a disposable database after installing the Slice 13F-A migration.
begin;
do $test$
declare stamp timestamptz:=now();p jsonb;e jsonb;modified jsonb;dep text;
begin
 foreach dep in array array['manga','anime','merch'] loop
 p:=jsonb_build_object('version',1,'department',dep,'id',gen_random_uuid(),'assessment_id',gen_random_uuid(),
 'source_digest',repeat('a',64),'reason',case dep when 'manga' then 'refund_due' when 'anime' then 'ineligible' else 'overcharge_refund_due' end,
 'currency','PHP','amount_centavos','210000','requester',repeat('b',64),'reviewer',repeat('c',64),
 'proposal_evidence_digest',repeat('d',64),'review_evidence_digest',repeat('e',64),
 'reviewed_at',stamp-interval '1 minute','expires_at',stamp+interval '23 hours');
 e:=jsonb_build_object('id',p->>'id','digest',hq_owner_finance.digest(p),'packet',p);
 if not hq_owner_finance.valid_refund_packet(dep,e,stamp) then raise exception 'Valid packet rejected %',dep;end if;
 if hq_owner_finance.valid_refund_packet(dep,e,stamp+interval '24 hours') then raise exception 'Expired packet accepted';end if;
 if hq_owner_finance.valid_refund_packet('other',e,stamp) then raise exception 'Invalid department accepted';end if;
 if hq_owner_finance.valid_refund_packet(dep,e||jsonb_build_object('digest',repeat('f',64)),stamp) then raise exception 'Wrong digest accepted';end if;
 foreach modified in array array[p||jsonb_build_object('charge','private'),p||jsonb_build_object('currency','USD'),
 p||jsonb_build_object('reviewer',p->>'requester'),p||jsonb_build_object('amount_centavos','0'),
 p||jsonb_build_object('amount_centavos',210000),p||jsonb_build_object('reason','wrong_amount'),
 p||jsonb_build_object('expires_at','infinity'),p||jsonb_build_object('reviewed_at','invalid'),
 p||jsonb_build_object('assessment_id',null),p||jsonb_build_object('reviewed_at',stamp+interval '1 minute'),
 p||jsonb_build_object('expires_at',stamp+interval '25 hours')] loop
 if hq_owner_finance.valid_refund_packet(dep,jsonb_build_object('id',modified->>'id','digest',hq_owner_finance.digest(modified),'packet',modified),stamp) then raise exception 'Invalid packet accepted %',modified;end if;
 end loop;
 end loop;
 if has_function_privilege('authenticated','hq_owner_finance.valid_refund_packet(text,jsonb,timestamptz)','EXECUTE') or has_function_privilege('anon','hq_owner_finance.valid_refund_packet(text,jsonb,timestamptz)','EXECUTE') then raise exception 'Private validator exposed';end if;
end $test$;
rollback;
