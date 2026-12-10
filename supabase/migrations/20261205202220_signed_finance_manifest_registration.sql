-- Source finance manifest registration, independent HQ review, short renewable permission leases.
create table hq_warehouse.finance_manifest_job(
 dataset text not null references hq_warehouse.transfer_route(dataset) check(dataset in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly')),
 period date not null check(isfinite(period) and extract(day from period)=1),
 requested_by uuid not null references auth.users, state text not null default 'queued' check(state in ('queued','requested','approved','unavailable','error')),
 nonce uuid, request_id bigint, route_project text, sent_at timestamptz, signature_expires bigint,
 next_attempt timestamptz not null default now(), observed_at timestamptz, manifest jsonb,
 primary key(dataset,period)
);
create table hq_warehouse.finance_manifest_binding(
 permission_id uuid primary key references hq_warehouse.finance_release_scope,
 dataset text not null,period date not null,revision integer not null check(revision>0),
 digest text not null check(digest ~ '^[a-f0-9]{64}$'),
 source_project text not null, source_nonce uuid not null,
 source_manifest jsonb not null, source_expires timestamptz not null,
 reviewer uuid not null references auth.users,review_ref text not null check(length(btrim(review_ref)) between 1 and 300),
 recorded_at timestamptz not null default statement_timestamp(),
 unique(dataset,period,revision),foreign key(dataset,period) references hq_warehouse.finance_manifest_job(dataset,period)
);
alter table hq_warehouse.finance_manifest_job enable row level security;
alter table hq_warehouse.finance_manifest_binding enable row level security;
revoke all on hq_warehouse.finance_manifest_job,hq_warehouse.finance_manifest_binding from public,anon,authenticated,service_role;

create function hq_warehouse.valid_finance_manifest(p jsonb,d text,m date,n uuid)
returns boolean language plpgsql stable security invoker set search_path='' as $$
declare k text; t timestamptz; a timestamptz; e timestamptz; required_keys text[];
begin
 if p is null or jsonb_typeof(p) is distinct from 'object' or p->>'dataset' is distinct from d
 or p->>'period' is distinct from to_char(m,'YYYY-MM-DD') or p->>'nonce' is distinct from n::text then return false;end if;
 if p->>'state'='unavailable' then
  return p-array['dataset','period','nonce','state']='{}'::jsonb;
 end if;
 required_keys:=array['dataset','period','nonce','state','revision','digest','through','approved_at','expires_at','steward_proof','reconciliation_proof','disclosure_proof'];
 if p->>'state' is distinct from 'approved' or not (p ?& required_keys) or p-required_keys<>'{}'::jsonb
 or exists(select 1 from jsonb_each(p) x where x.value='null'::jsonb)
 or jsonb_typeof(p->'revision') is distinct from 'number' or p->>'revision' !~ '^[1-9][0-9]{0,9}$' or (p->>'revision')::numeric>2147483647 then return false;end if;
 foreach k in array array['digest','steward_proof','reconciliation_proof','disclosure_proof'] loop
  if jsonb_typeof(p->k) is distinct from 'string' or p->>k !~ '^[a-f0-9]{64}$' then return false;end if;
 end loop;
 foreach k in array array['through','approved_at','expires_at'] loop
  if jsonb_typeof(p->k) is distinct from 'string' or p->>k !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?(Z|[+]00:00)$' then return false;end if;
 end loop;
 t:=(p->>'through')::timestamptz;a:=(p->>'approved_at')::timestamptz;e:=(p->>'expires_at')::timestamptz;
 return isfinite(t) and isfinite(a) and isfinite(e) and t<=now() and t>=hq_warehouse.period_end(d,m) at time zone 'Asia/Manila'
 and a<=now() and e>now() and e>a;
exception when others then return false;
end $$;
revoke all on function hq_warehouse.valid_finance_manifest(jsonb,text,date,uuid) from public,anon,authenticated,service_role;

create function public.hq_request_finance_manifest(p_dataset text,p_period date) returns text
language plpgsql security definer set search_path='' as $$
declare who uuid:=auth.uid(); j hq_warehouse.finance_manifest_job;
begin
 if p_dataset is null or p_dataset not in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly') or p_period is null or not isfinite(p_period) or extract(day from p_period)<>1
 or now()<hq_warehouse.period_end(p_dataset,p_period) at time zone 'Asia/Manila'
 or now()>=(hq_warehouse.period_end(p_dataset,p_period)+interval '24 months') at time zone 'Asia/Manila' then raise exception 'Closed retained month required';end if;
 perform 1 from hq_warehouse.finance_operator f join public.staff_roles s on s.user_id=f.user_id and s.role='tech_admin'
 join auth.users u on u.id=f.user_id and u.email_confirmed_at is not null
 where f.user_id=who and f.dataset=p_dataset and f.valid_from<=now() and f.valid_until>now() for share of f,s;
 if not found then raise insufficient_privilege;end if;
 insert into hq_warehouse.finance_manifest_job(dataset,period,requested_by) values(p_dataset,p_period,who) on conflict(dataset,period) do nothing;
 select * into strict j from hq_warehouse.finance_manifest_job where dataset=p_dataset and period=p_period for update;
 if j.state in ('queued','requested') then return j.state;end if;
 if j.observed_at>now()-interval '30 seconds' then return j.state;end if;
 update hq_warehouse.finance_manifest_job set requested_by=who,state='queued',next_attempt=now(),request_id=null,nonce=null,sent_at=null,signature_expires=null
 where dataset=p_dataset and period=p_period;
 return 'queued';
end $$;

create function hq_warehouse.run_finance_manifest_queue() returns integer
language plpgsql set search_path='' as $$
declare j hq_warehouse.finance_manifest_job; route hq_warehouse.transfer_route; reply net._http_response; packet jsonb; signature text; message text;
 req bigint; exp bigint; token uuid; handled integer:=0; bound boolean; same_manifest boolean; b hq_warehouse.finance_manifest_binding;
begin
 for j in select q.* from hq_warehouse.finance_manifest_job q where q.next_attempt<=now()
 and (q.state in ('queued','requested') or exists(select 1 from hq_warehouse.finance_manifest_binding x join hq_warehouse.export_permission p using(permission_id)
 where x.dataset=q.dataset and x.period=q.period and p.revoked_at is null and x.source_expires>now()))
 order by q.next_attempt,q.dataset,q.period limit 36 for update of q skip locked
 loop
  begin
   select * into strict route from hq_warehouse.transfer_route where dataset=j.dataset;
   if route.project_ref !~ '^[a-z0-9]{20}$' then raise exception 'Invalid configured route';end if;
   bound:=exists(select 1 from hq_warehouse.finance_manifest_binding x join hq_warehouse.export_permission p using(permission_id)
      where x.dataset=j.dataset and x.period=j.period and p.revoked_at is null and x.source_expires>now());
   if now()>=(hq_warehouse.period_end(j.dataset,j.period)+interval '24 months') at time zone 'Asia/Manila' then
    update hq_warehouse.finance_manifest_job set state='unavailable',next_attempt=now()+interval '1 day',manifest=null,observed_at=now() where dataset=j.dataset and period=j.period;
    continue;
   end if;
   if j.state='requested' then
    select * into reply from net._http_response where id=j.request_id;
    if not found and j.sent_at>now()-interval '2 minutes' then continue;end if;
    if reply.status_code=200 and reply.content is not null and route.project_ref=j.route_project
    and j.signature_expires>=floor(extract(epoch from clock_timestamp()))::bigint then
     packet:=reply.content::jsonb;
     if hq_warehouse.valid_finance_manifest(packet,j.dataset,j.period,j.nonce) then
      update hq_warehouse.finance_manifest_job set state=packet->>'state',manifest=packet,observed_at=now(),
      next_attempt=now()+interval '5 minutes',request_id=null where dataset=j.dataset and period=j.period;
      -- Renew only the independently registered exact source proof, never a new revision automatically.
      for b in select x.* from hq_warehouse.finance_manifest_binding x join hq_warehouse.export_permission p using(permission_id)
       where x.dataset=j.dataset and x.period=j.period and p.revoked_at is null
      loop
       same_manifest:=packet->>'state'='approved' and (packet-'nonce')=(b.source_manifest-'nonce') and route.project_ref=b.source_project;
       if coalesce(same_manifest,false) and b.source_expires>now() then
        update hq_warehouse.export_permission set valid_until=least(b.source_expires,now()+interval '15 minutes')
        where permission_id=b.permission_id and content_digest=b.digest and revoked_at is null;
       elsif packet->>'state'='approved' and (packet->>'revision')::int>b.revision then
        update hq_warehouse.export_permission set revoked_at=now() where permission_id=b.permission_id and revoked_at is null;
       else
        update hq_warehouse.export_permission set valid_until=greatest(valid_from+interval '1 microsecond',least(valid_until,now()))
        where permission_id=b.permission_id and revoked_at is null;
       end if;
      end loop;
      delete from net._http_response where id=j.request_id;
      handled:=handled+1;continue;
     end if;
    end if;
    delete from net._http_response where id=j.request_id;
    update hq_warehouse.finance_manifest_job set state='error',request_id=null,next_attempt=now()+interval '1 minute' where dataset=j.dataset and period=j.period;
    handled:=handled+1;continue;
   end if;
   if not bound and not exists(select 1 from hq_warehouse.finance_operator f join public.staff_roles s on s.user_id=f.user_id and s.role='tech_admin'
    join auth.users u on u.id=f.user_id and u.email_confirmed_at is not null where f.user_id=j.requested_by and f.dataset=j.dataset and f.valid_from<=now() and f.valid_until>now())
   then update hq_warehouse.finance_manifest_job set state='error',next_attempt=now()+interval '1 day' where dataset=j.dataset and period=j.period;continue;end if;
   token:=gen_random_uuid();exp:=floor(extract(epoch from clock_timestamp()+interval '105 seconds'))::bigint;
   message:=concat_ws('|','loxada-finance-manifest-v1',route.project_ref,j.dataset,to_char(j.period,'YYYY-MM-DD'),token,exp);
   select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=route.signing_secret;
   req:=net.http_post(url=>'https://'||route.project_ref||'.supabase.co/rest/v1/rpc/approved_finance_manifest',
    headers=>jsonb_build_object('Content-Type','application/json','apikey',route.public_api_key),
    body=>jsonb_build_object('p_project',route.project_ref,'p_dataset',j.dataset,'p_month',j.period,'p_nonce',token,'p_expires',exp,'p_signature',signature),timeout_milliseconds=>15000);
   update hq_warehouse.finance_manifest_job set state='requested',nonce=token,request_id=req,route_project=route.project_ref,sent_at=now(),signature_expires=exp,next_attempt=now()+interval '30 seconds'
    where dataset=j.dataset and period=j.period;
   handled:=handled+1;
  exception when others then
   -- No response bodies, secret material or SQL errors in the application status.
   update hq_warehouse.finance_manifest_job set state='error',request_id=null,next_attempt=now()+interval '2 minutes' where dataset=j.dataset and period=j.period;
  end;
 end loop;
 return handled;
end $$;
revoke all on function hq_warehouse.run_finance_manifest_queue() from public,anon,authenticated,service_role;

create function public.hq_register_finance_manifest(p_dataset text,p_period date,p_nonce uuid,p_digest text,p_evidence text)
returns text language plpgsql security definer set search_path='' as $$
declare who uuid:=auth.uid();j hq_warehouse.finance_manifest_job; s hq_warehouse.finance_release_scope; p uuid; rev integer; expiry timestamptz; packet jsonb;
begin
 if p_dataset is null or p_dataset not in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly')
 or p_period is null or not isfinite(p_period) or extract(day from p_period)<>1 or p_nonce is null or p_digest is null or p_digest !~ '^[a-f0-9]{64}$'
 or length(btrim(coalesce(p_evidence,''))) not between 1 and 300 then raise exception 'Exact manifest and independent review required';end if;
 perform 1 from hq_warehouse.finance_operator f join public.staff_roles st on st.user_id=f.user_id and st.role='tech_admin'
 join auth.users u on u.id=f.user_id and u.email_confirmed_at is not null
 where f.user_id=who and f.dataset=p_dataset and f.valid_from<=now() and f.valid_until>now() for share of f,st;
 if not found then raise insufficient_privilege;end if;
 select * into strict j from hq_warehouse.finance_manifest_job where dataset=p_dataset and period=p_period for update;
 packet:=j.manifest;
 if j.state<>'approved' or j.observed_at is null or j.observed_at<=now()-interval '5 minutes'
 or j.nonce is distinct from p_nonce or packet->>'digest' is distinct from p_digest
 or not hq_warehouse.valid_finance_manifest(packet,p_dataset,p_period,p_nonce) or packet->>'state'<>'approved'
 or not exists(select 1 from hq_warehouse.transfer_route r where r.dataset=p_dataset and r.project_ref=j.route_project) then return 'changed';end if;
 rev:=(packet->>'revision')::int;
 expiry:=least((packet->>'expires_at')::timestamptz,(hq_warehouse.period_end(p_dataset,p_period)+interval '24 months') at time zone 'Asia/Manila');
 if expiry<=now() then return 'changed';end if;
 lock table hq_warehouse.department_hold in share mode;
 perform pg_advisory_xact_lock(hashtext(p_dataset),p_period-date '2000-01-01');
 if exists(select 1 from hq_warehouse.department_hold h where h.dataset=p_dataset and h.period=p_period and (h.revision is null or h.revision=rev) and h.released_at is null)
 then return 'held';end if;
 select * into s from hq_warehouse.finance_release_scope where dataset=p_dataset and period=p_period and revision=rev limit 1;
 if found then return case when s.content_digest=p_digest then 'existing' else 'changed' end;end if;
 if exists(select 1 from hq_warehouse.finance_release_scope where dataset=p_dataset and period=p_period and revision>rev) then return 'changed';end if;
 p:=gen_random_uuid();
 insert into hq_warehouse.export_permission(permission_id,content_digest,steward_evidence,reconciliation_evidence,disclosure_review,valid_from,valid_until)
 values(p,p_digest,'source-steward-sha256:'||(packet->>'steward_proof'),'source-reconciliation-sha256:'||(packet->>'reconciliation_proof'),
 'source-disclosure-sha256:'||(packet->>'disclosure_proof')||'; HQ review: '||btrim(p_evidence),now(),least(expiry,now()+interval '15 minutes'));
 insert into hq_warehouse.finance_release_scope(permission_id,dataset,period,revision,content_digest) values(p,p_dataset,p_period,rev,p_digest);
 insert into hq_warehouse.finance_manifest_binding(permission_id,dataset,period,revision,digest,source_project,source_nonce,source_manifest,source_expires,reviewer,review_ref)
 values(p,p_dataset,p_period,rev,p_digest,j.route_project,p_nonce,packet,expiry,who,btrim(p_evidence));
 update hq_warehouse.finance_manifest_job set next_attempt=least(next_attempt,now()+interval '3 minutes') where dataset=p_dataset and period=p_period;
 return 'registered';
end $$;
create function public.hq_finance_manifest_workspace() returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
 if not exists(select 1 from hq_warehouse.finance_operator_datasets()) then raise insufficient_privilege;end if;
 return jsonb_build_object('datasets',(select coalesce(jsonb_agg(x),'[]'::jsonb) from hq_warehouse.finance_operator_datasets() x),
 'rows',(select coalesce(jsonb_agg(to_jsonb(z) order by z.period desc,z.dataset),'[]'::jsonb) from (
 select j.dataset,j.period,j.state,j.observed_at,
 case when j.state='approved' then j.manifest else null end as manifest,
 p.permission_id,p.valid_until as lease_until,p.revoked_at,
 (j.state='approved' and j.observed_at>now()-interval '5 minutes' and p.permission_id is null
 and j.manifest->>'state'='approved' and (j.manifest->>'expires_at')::timestamptz>now()) as can_register
 from hq_warehouse.finance_manifest_job j
 left join lateral (select e.permission_id,e.valid_until,e.revoked_at from hq_warehouse.finance_release_scope s join hq_warehouse.export_permission e using(permission_id)
 where s.dataset=j.dataset and s.period=j.period and s.revision::text=j.manifest->>'revision' and s.content_digest=j.manifest->>'digest' order by e.valid_until desc limit 1) p on true
 where j.dataset in(select hq_warehouse.finance_operator_datasets())
 and (hq_warehouse.period_end(j.dataset,j.period)+interval '24 months') at time zone 'Asia/Manila'>now()
 order by j.period desc,j.dataset limit 72) z));
end $$;
revoke all on function public.hq_request_finance_manifest(text,date),public.hq_register_finance_manifest(text,date,uuid,text,text),public.hq_finance_manifest_workspace() from public,anon,authenticated,service_role;
grant execute on function public.hq_request_finance_manifest(text,date),public.hq_register_finance_manifest(text,date,uuid,text,text),public.hq_finance_manifest_workspace() to authenticated;

select cron.schedule('hq-finance-manifest-exchange','* * * * *','select hq_warehouse.run_finance_manifest_queue()');

