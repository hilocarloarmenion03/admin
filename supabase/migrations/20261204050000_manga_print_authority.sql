alter table hq_owner_finance.route drop constraint route_department_check;
alter table hq_owner_finance.route add constraint route_department_check check(department in ('manga','anime','merch'));
insert into hq_owner_finance.route(department,dataset) values('manga','manga_book_sales_monthly');
create or replace function hq_authority.scopes(p_department text) returns text[] language sql immutable set search_path='' as $$
select case p_department
 when 'manga' then array['finance_report','disclosure_proposal','statement_review','payout_prepare','payout_authorize','payout_verify','commercial_rights','commercial_finance','commercial_routine','commercial_acceptance','commercial_payment']
 when 'anime' then array['finance_report','disclosure_proposal','disclosure_findings','commercial_rights','commercial_finance','commercial_routine','commercial_acceptance','commercial_payment']
 when 'merch' then array['finance_report','disclosure_findings','commercial_rights','commercial_finance','commercial_routine','commercial_acceptance','commercial_payment']
 else array[]::text[] end$$;
create or replace function public.hq_owner_budget(p_id uuid,p_department text,p_related text,p_label text,p_ceiling bigint,p_reference text,p_until timestamptz) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();m jsonb;body jsonb;
begin
 m:=hq_owner_finance.current_mandate(actor_id);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_department is null or p_department not in ('manga','anime','merch') or p_ceiling is null or p_ceiling not between 1 and 100000000000 or length(btrim(coalesce(p_related,''))) not between 1 and 200 or length(btrim(coalesce(p_label,''))) not between 1 and 160 or length(btrim(coalesce(p_reference,''))) not between 1 and 200 or p_until is null or p_until<=now()+interval '10 minutes' or p_until>now()+interval '90 days' or p_until>(m->>'valid_until')::timestamptz then raise exception 'Invalid budget authorization';end if;
 perform pg_advisory_xact_lock(395226,41);
 perform 1 from hq_owner_finance.route where department=p_department for update;
 if exists(select 1 from hq_owner_finance.command c left join hq_owner_finance.receipt z on z.command_id=c.id where c.kind='budget' and c.packet->>'related_ref'=btrim(p_related) and z.result is distinct from 'rejected') then raise exception 'Existing related budget; amendments require review';end if;
 body:=jsonb_build_object('id',p_id,'kind','budget','apply_by',least(now()+interval '10 minutes',(m->>'valid_until')::timestamptz),'owner_id',actor_id,'owner_ref',m->>'identity_ref','decision_ref',btrim(p_reference),'valid_until',p_until,'related_ref',btrim(p_related),'label',btrim(p_label),'ceiling',p_ceiling);
 insert into hq_owner_finance.command(id,department,kind,owner_id,mandate_digest,packet,digest) values(p_id,p_department,'budget',actor_id,hq_owner_finance.digest(m),body,hq_owner_finance.digest(body));return p_id;
end $$;
revoke all on function hq_authority.scopes(text) from public,anon,authenticated,service_role;
revoke all on function public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz) from public,anon,service_role;
grant execute on function public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz) to authenticated;