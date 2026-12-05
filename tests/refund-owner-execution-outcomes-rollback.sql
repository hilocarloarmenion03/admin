-- DISPOSABLE OFFLINE HQ DATABASE ONLY. No scheduler, real keys or outbound requests.
-- Requires 13F-A and 13F-B plus existing HQ Owner finance schema. Rollback fixtures.
begin;
do $test$
declare owner_actor uuid:=gen_random_uuid();tech_actor uuid:=gen_random_uuid();p_id uuid:=gen_random_uuid();
 source jsonb;entry jsonb;body jsonb;digest_value text;at_time timestamptz:=clock_timestamp();
 command_id uuid:=gen_random_uuid(); outcome_rows jsonb; admitted timestamptz; confirmed timestamptz;project text;cmd hq_owner_finance.refund_command;key text:='refund-fixture-'||gen_random_uuid()::text;
begin
 if exists(select 1 from hq_owner_finance.mandate) or exists(select 1 from hq_owner_finance.refund_command) then raise exception 'Use empty disposable HQ authority fixtures';end if;
 if exists(select 1 from hq_owner_finance.refund_route where enabled) then raise exception 'Refund routes must start disabled';end if;
 if hq_owner_finance.run_refund_exchange()<>0 then raise exception 'Disabled worker sent a request';end if;
 insert into auth.users(id,email,email_confirmed_at,raw_user_meta_data,raw_app_meta_data) values(owner_actor,key||'o@example.invalid',now(),'{}','{}'),(tech_actor,key||'t@example.invalid',now(),'{}','{}');
 insert into public.staff_roles(user_id,role) values(owner_actor,'executive'),(tech_actor,'tech_admin');
 insert into hq_owner_finance.mandate(user_id,assigned_at,identity_ref,valid_from,valid_until)
 select owner_actor,s.created_at,key,now()-interval '1 hour',now()+interval '1 day' from public.staff_roles s where s.user_id=owner_actor and s.role='executive';
 select t.project_ref into strict project from hq_owner_finance.route r join hq_warehouse.transfer_route t on t.dataset=r.dataset where r.department='merch';
 source:=jsonb_build_object('version',1,'department','merch','id',p_id,'assessment_id',gen_random_uuid(),
 'source_digest',repeat('a',64),'reason','overcharge_refund_due','currency','PHP','amount_centavos','210000',
 'requester',repeat('b',64),'reviewer',repeat('c',64),'proposal_evidence_digest',repeat('d',64),'review_evidence_digest',repeat('e',64),
 'reviewed_at',at_time-interval '1 minute','expires_at',at_time+interval '1 hour');
 digest_value:=hq_owner_finance.digest(source);entry:=jsonb_build_object('id',p_id,'digest',digest_value,'packet',source);
 perform set_config('request.jwt.claim.sub',tech_actor::text,true);
 begin perform public.hq_owner_refund_workspace();raise exception 'TEST FAIL technical workspace';exception when insufficient_privilege then null;end;
 begin perform public.hq_owner_decide_refund(command_id,'merch',p_id,digest_value,true,key,key);raise exception 'TEST FAIL technical decision';exception when insufficient_privilege then null;end;
 perform set_config('request.jwt.claim.sub',owner_actor::text,true);
 begin perform public.hq_owner_decide_refund(command_id,'merch',p_id,digest_value,true,key,key);raise exception 'TEST FAIL disabled route';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 -- Simulate a response already received on fixed HTTPS; no network and no signing keys.
 update hq_owner_finance.refund_route set enabled=true,request_id=1,requested_at=at_time,pending=null where department='merch';
 body:=jsonb_build_object('version',1,'project',project,'checked_at',at_time,'receipt',null,'refunds',jsonb_build_array(entry));
 begin perform hq_owner_finance.accept_refund_response('merch','wrong-project',at_time,null,body);raise exception 'TEST FAIL wrong project';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 begin perform hq_owner_finance.accept_refund_response('merch',project,at_time,null,body||jsonb_build_object('refunds',jsonb_build_array(entry,entry)));raise exception 'TEST FAIL duplicate directory';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 perform hq_owner_finance.accept_refund_response('merch',project,at_time,null,body);
 begin perform public.hq_owner_decide_refund(command_id,'merch',p_id,repeat('f',64),true,key,key);raise exception 'TEST FAIL wrong digest';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 -- Explicit evidence review ref is required, not merely matching the hashes.
 begin perform public.hq_owner_decide_refund(command_id,'merch',p_id,digest_value,true,key,'');raise exception 'TEST FAIL no evidence review';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 perform public.hq_owner_decide_refund(command_id,'merch',p_id,digest_value,true,key,key);
 select * into strict cmd from hq_owner_finance.refund_command where id=command_id;
 if cmd.packet->>'amount_centavos'<>'210000' or cmd.packet->>'submission_digest'<>digest_value or cmd.packet->>'source_digest'<>source->>'source_digest' or cmd.packet->>'department'<>'merch' then raise exception 'Exact command not bound';end if;
 if cmd.packet::text like '%'||key||'%' then raise exception 'Raw evidence ref disclosed';end if;
 begin perform public.hq_owner_decide_refund(gen_random_uuid(),'merch',p_id,digest_value,false,key,key);raise exception 'TEST FAIL conflicting decision';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 at_time:=clock_timestamp();update hq_owner_finance.refund_route set requested_at=at_time,pending=command_id where department='merch';
 body:=jsonb_build_object('version',1,'project',project,'checked_at',at_time,'refunds','[]'::jsonb,'receipt',jsonb_build_object('id',command_id,'digest',cmd.digest,'result','applied','recorded_at',at_time));
 begin perform hq_owner_finance.accept_refund_response('merch',project,at_time,command_id,body||jsonb_build_object('receipt',(body->'receipt')||jsonb_build_object('digest',repeat('f',64))));raise exception 'TEST FAIL wrong receipt digest';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 perform hq_owner_finance.accept_refund_response('merch',project,at_time,command_id,body);
 perform hq_owner_finance.accept_refund_response('merch',project,at_time,command_id,body);
 begin perform hq_owner_finance.accept_refund_response('merch',project,at_time,command_id,body||jsonb_build_object('receipt',(body->'receipt')||jsonb_build_object('result','rejected')));raise exception 'TEST FAIL changed receipt';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 if not exists(select 1 from jsonb_array_elements(public.hq_owner_refund_workspace()->'history') x where x->>'id'=command_id::text and x->>'state'='applied') then raise exception 'Receipt history missing';end if;
 if has_function_privilege('authenticated','hq_owner_finance.run_refund_exchange()','EXECUTE') or has_function_privilege('anon','public.hq_owner_decide_refund(uuid,text,uuid,text,boolean,text,text)','EXECUTE') then raise exception 'Private worker or decision exposed';end if;

 -- Explicit outcome checks only after a delivered approved decision.
 admitted:=clock_timestamp();confirmed:=admitted;
 outcome_rows:=jsonb_build_array(jsonb_build_object('id',command_id,'decision_digest',cmd.digest,'status','not_claimed','admitted_at',null,'confirmed_at',null,'receipt_digest',null));
 perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],outcome_rows);
 begin perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],'[]'::jsonb);raise exception 'TEST FAIL omitted outcome';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 outcome_rows:=jsonb_build_array((outcome_rows->0)||jsonb_build_object('status','dispatch_claimed','admitted_at',admitted));
 perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],outcome_rows);
 begin perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],jsonb_build_array((outcome_rows->0)||jsonb_build_object('status','not_claimed','admitted_at',null)));raise exception 'TEST FAIL regressed claim';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 outcome_rows:=jsonb_build_array((outcome_rows->0)||jsonb_build_object('status','provider_confirmed','confirmed_at',confirmed,'receipt_digest',repeat('e',64)));
 perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],outcome_rows);
 perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],outcome_rows);
 begin perform hq_owner_finance.accept_refund_outcomes('merch',clock_timestamp(),array[command_id],jsonb_build_array((outcome_rows->0)||jsonb_build_object('receipt_digest',repeat('f',64))));raise exception 'TEST FAIL altered final receipt';exception when others then if sqlerrm like 'TEST FAIL%' then raise;end if;end;
 if not exists(select 1 from jsonb_array_elements(public.hq_owner_refund_workspace()->'history') x where x->>'id'=command_id::text and x->>'outcome'='provider_confirmed') then raise exception 'Final outcome missing';end if;
end $test$;
rollback;
