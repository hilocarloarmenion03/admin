
create table loxada_audit.remote_event(
 department text not null check(department in ('manga','anime','merch')), id uuid not null,
 occurred_at timestamptz not null, actor_id uuid, actor_role text not null,
 resource text not null, operation text not null check(operation in ('INSERT','UPDATE','DELETE')),
 target_id text, previous_state text,new_state text,received_at timestamptz not null default clock_timestamp(),
 primary key(department,id)
);
alter table loxada_audit.remote_event enable row level security;
revoke all on loxada_audit.remote_event from public,anon,authenticated;
create index remote_audit_time_idx on loxada_audit.remote_event(occurred_at desc,id);
create index remote_audit_actor_idx on loxada_audit.remote_event(actor_id,occurred_at desc);
create table loxada_audit.route(department text primary key,dataset text not null,request_id bigint,requested_at timestamptz,ack jsonb not null default '[]',last_success timestamptz,failures int not null default 0,next_attempt timestamptz not null default now());
alter table loxada_audit.route enable row level security;
revoke all on loxada_audit.route from public,anon,authenticated;
insert into loxada_audit.route(department,dataset) select department,dataset from hq_authority.route;
create function loxada_audit.exchange() returns integer language plpgsql set search_path='' set timezone='UTC' as $$
declare j loxada_audit.route; cfg hq_warehouse.transfer_route; reply net._http_response; packet jsonb; ts timestamptz; expiry bigint; msg text; sig text; req bigint; received jsonb; e jsonb; ack_ids jsonb; handled integer:=0;
begin
 for j in select * from loxada_audit.route where next_attempt<=now() order by next_attempt for update skip locked loop
 begin
 select * into strict cfg from hq_warehouse.transfer_route where dataset=j.dataset;
 if j.request_id is not null then
 select * into reply from net._http_response where id=j.request_id;
 if not found and now()<j.requested_at+interval '2 minutes' then continue; end if;
 if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>200000 then raise exception 'Audit source unavailable'; end if;
 received:=reply.content::jsonb;
 if received->>'project' is distinct from cfg.project_ref or received->>'version' is distinct from '1' or jsonb_typeof(received->'events') is distinct from 'array' or jsonb_array_length(received->'events')>100 then raise exception 'Invalid audit response'; end if;
 for e in select value from jsonb_array_elements(received->'events') loop
 if e->>'resource' !~ '^[a-z_]+\.[a-z_]+$' or length(e->>'actor_role')>80 or length(e->>'target_id')>100 or length(e->>'previous_state')>50 or length(e->>'new_state')>50 then raise exception 'Invalid audit metadata'; end if;
 insert into loxada_audit.remote_event(department,id,occurred_at,actor_id,actor_role,resource,operation,target_id,previous_state,new_state) values(j.department,(e->>'id')::uuid,(e->>'occurred_at')::timestamptz,(e->>'actor_id')::uuid,e->>'actor_role',e->>'resource',e->>'operation',e->>'target_id',e->>'previous_state',e->>'new_state') on conflict(department,id) do nothing;
 end loop;
 select coalesce(jsonb_agg(value->'id'),'[]'::jsonb) into ack_ids from jsonb_array_elements(received->'events');
 delete from net._http_response where id=j.request_id;
 update loxada_audit.route set request_id=null,requested_at=null,ack=ack_ids,last_success=clock_timestamp(),failures=0,next_attempt=now() where department=j.department;
 handled:=handled+1;continue;
 end if;
 ts:=clock_timestamp();packet:=jsonb_build_object('ack',j.ack);
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
 msg:=concat_ws('|','loxada-audit-v1',cfg.project_ref,hq_authority.fingerprint(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(msg,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict sig from vault.decrypted_secrets where id=cfg.signing_secret;
 req:=net.http_post(url=>'https://'||cfg.project_ref||'.supabase.co/rest/v1/rpc/department_audit_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',cfg.public_api_key),body=>jsonb_build_object('p_project',cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',sig),timeout_milliseconds=>15000);
 update loxada_audit.route set request_id=req,requested_at=ts,next_attempt=now()+interval '30 seconds' where department=j.department;
 handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update loxada_audit.route set request_id=null,requested_at=null,failures=least(failures+1,1000000),next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;
 end loop;return handled;
end $$;
revoke all on function loxada_audit.exchange() from public,anon,authenticated;
select cron.schedule('hq-audit-event-exchange','* * * * *','select loxada_audit.exchange()');
create function public.hq_audit_workspace(p_department text default 'all',p_role text default '',p_actor text default '',p_resource text default '',p_operation text default '',p_days integer default 7,p_offset integer default 0) returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb; actor uuid;
begin
 actor:=hq_staff_access.require_role('tech_admin');
 if p_department not in ('all','hq','manga','anime','merch') or p_days not in (1,7,30,90) or p_offset<0 or p_offset>100000 or length(p_actor)>80 or length(p_resource)>100 or length(p_role)>80 or p_operation not in ('','INSERT','UPDATE','DELETE') then raise exception 'Invalid audit filter';end if;
 with combined as (
 select 'hq'::text department,id,occurred_at,actor_id,actor_role,resource,operation,target_id,previous_state,new_state from loxada_audit.event
 union all select department,id,occurred_at,actor_id,actor_role,resource,operation,target_id,previous_state,new_state from loxada_audit.remote_event
 ), matched as (
 select * from combined c where (p_department='all' or c.department=p_department) and (p_role='' or c.actor_role=p_role) and (p_actor='' or c.actor_id::text=p_actor) and (p_resource='' or position(lower(p_resource) in lower(c.resource))>0) and (p_operation='' or c.operation=p_operation) and c.occurred_at>=now()-make_interval(days=>p_days)
 ), page as (select * from matched order by occurred_at desc,department,id limit 101 offset p_offset)
 select jsonb_build_object('events',coalesce((select jsonb_agg(to_jsonb(x) order by occurred_at desc,department,id) from (select * from page limit 100)x),'[]'::jsonb),'has_more',(select count(*)>100 from page),'routes',(select coalesce(jsonb_agg(jsonb_build_object('department',department,'last_success',last_success,'failures',failures)),'[]') from loxada_audit.route),'observed_at',clock_timestamp()) into result;
 return result;
end $$;
revoke all on function public.hq_audit_workspace(text,text,text,text,text,integer,integer) from public,anon,authenticated;
grant execute on function public.hq_audit_workspace(text,text,text,text,text,integer,integer) to authenticated;
