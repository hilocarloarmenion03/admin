
create schema if not exists loxada_audit;
revoke all on schema loxada_audit from public,anon,authenticated;
create table loxada_audit.event (
 id uuid primary key default gen_random_uuid(),
 occurred_at timestamptz not null default clock_timestamp(),
 actor_id uuid, actor_role text not null,
 resource text not null, operation text not null check(operation in ('INSERT','UPDATE','DELETE')),
 target_id text, previous_state text, new_state text,
 constraint event_role_length check(length(actor_role)<=80),
 constraint event_target_length check(target_id is null or length(target_id)<=100)
);
alter table loxada_audit.event enable row level security;
revoke all on loxada_audit.event from public,anon,authenticated;
create index audit_time_idx on loxada_audit.event(occurred_at desc,id);
create index audit_actor_idx on loxada_audit.event(actor_id,occurred_at desc);
create function loxada_audit.safe_state(row_data jsonb) returns text language sql immutable set search_path='' as $$
 select case when coalesce(row_data->>'state',row_data->>'status','') ~ '^[a-zA-Z][a-zA-Z0-9_ -]{0,49}$' then coalesce(row_data->>'state',row_data->>'status') end
$$;
create function loxada_audit.capture() returns trigger language plpgsql security definer set search_path='' as $$
declare before_row jsonb; after_row jsonb; actor uuid:=auth.uid(); actor_kind text; target text;
begin
 if tg_op<>'INSERT' then before_row:=to_jsonb(old); end if;
 if tg_op<>'DELETE' then after_row:=to_jsonb(new); end if;
 if tg_op='UPDATE' and before_row=after_row then return new; end if;
 if actor is not null then
 select s.role::text into actor_kind from public.staff_roles s where s.user_id=actor limit 1;
 
 end if;
 target:=coalesce(after_row->>'id',before_row->>'id',after_row->>'user_id',before_row->>'user_id',after_row->>'request_id',before_row->>'request_id');
 if target is not null and target !~ '^[0-9a-fA-F-]{36}$' and target !~ '^[0-9]{1,20}$' then target:=null; end if;
 insert into loxada_audit.event(actor_id,actor_role,resource,operation,target_id,previous_state,new_state)
 values(actor,coalesce(actor_kind,case when actor is null then 'system_or_unattributed' else 'unknown_account' end),tg_table_schema||'.'||tg_table_name,tg_op,target,loxada_audit.safe_state(before_row),loxada_audit.safe_state(after_row));
 if tg_op='DELETE' then return old; end if; return new;
end $$;
revoke all on function loxada_audit.capture() from public,anon,authenticated;
revoke all on function loxada_audit.safe_state(jsonb) from public,anon,authenticated;
do $$ declare t text; begin foreach t in array array['public.staff_roles','hq_staff_access.request','hq_staff_access.outcome','hq_authority.request','hq_authority.application','hq_authority.resolution','hq_opportunities.proposals','hq_opportunities.decisions','hq_opportunities.decision_release','hq_opportunities.receipts','hq_opportunities.results','hq_opportunities.outcome_objective','hq_opportunities.outcome_check','hq_opportunities.outcome_report','hq_owner_finance.command','hq_owner_finance.mandate','hq_owner_finance.receipt','hq_warehouse.finance_operator_action','hq_warehouse.export_permission','hq_warehouse.department_hold','hq_warehouse.reading_hold','hq_warehouse.department_disposal_review','hq_warehouse.reading_disposal_review','disclosure_review.audit','disclosure_review.delegation'] loop
 if to_regclass(t) is null then raise exception 'Missing audit resource %',t; end if;
 execute format('create trigger loxada_audit_change after insert or update or delete on %s for each row execute function loxada_audit.capture()',to_regclass(t));
 end loop; end $$;

