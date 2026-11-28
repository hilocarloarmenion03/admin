create extension if not exists pgsodium;
create extension if not exists pg_net;
revoke all on net._http_response, net.http_request_queue from public, anon, authenticated, service_role;

create table hq_warehouse.transfer_route (
 dataset text primary key check (dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly','merch_inventory_daily')),
 project_ref text not null unique check(project_ref ~ '^[a-z0-9]{20}$'),
 public_api_key text not null check(length(public_api_key)>20),
 verify_key bytea not null check(octet_length(verify_key)=32),
 signing_secret uuid not null unique
);
create table hq_warehouse.transfer_queue (
 permission_id uuid primary key references hq_warehouse.export_permission,
 dataset text not null references hq_warehouse.transfer_route,
 period date not null, revision integer not null check(revision>0),
 state text not null default 'queued' check(state in ('queued','requested','staged','held')),
 attempts integer not null default 0,
 next_attempt timestamptz not null default now(),
 request_id bigint, requested_at timestamptz, outcome text,
 check(dataset='merch_inventory_daily' or extract(day from period)=1)
);
revoke all on hq_warehouse.transfer_route,hq_warehouse.transfer_queue from public,anon,authenticated,service_role;

create function hq_warehouse.configure_transfer_route(p_dataset text,p_project text,p_public_api_key text)
returns bytea language plpgsql security invoker set search_path='' as $$
declare k pgsodium.crypto_sign_keypair; secret_id uuid; pub bytea;
begin
 perform pg_advisory_xact_lock(hashtextextended(p_dataset,98364));
 select verify_key into pub from hq_warehouse.transfer_route where dataset=p_dataset;
 if found then
   update hq_warehouse.transfer_route set public_api_key=p_public_api_key where dataset=p_dataset and project_ref=p_project;
   if not found then raise exception 'Route target differs'; end if;
   return pub;
 end if;
 k:=pgsodium.crypto_sign_seed_new_keypair(pgsodium.crypto_sign_new_seed());
 secret_id:=vault.create_secret(encode(k.secret,'hex'),'transfer-signing/'||p_dataset);
 insert into hq_warehouse.transfer_route values(p_dataset,p_project,p_public_api_key,k.public,secret_id);
 return k.public;
end $$;
revoke all on function hq_warehouse.configure_transfer_route(text,text,text) from public,anon,authenticated,service_role;

create function hq_warehouse.run_transfer_queue() returns integer language plpgsql security invoker set search_path='' as $$
declare j hq_warehouse.transfer_queue; perm hq_warehouse.export_permission; route hq_warehouse.transfer_route;
 reply net._http_response; packet jsonb; expires bigint; signature text; message text; req bigint;
 staged text; handled integer:=0;
begin
 for j in select * from hq_warehouse.transfer_queue where state in ('queued','requested') and next_attempt<=now()
    order by next_attempt limit 20 for update skip locked
 loop
  begin
   select * into strict perm from hq_warehouse.export_permission where permission_id=j.permission_id for share;
   if perm.revoked_at is not null or perm.valid_until<=now() then
     update hq_warehouse.transfer_queue set state='held',outcome='permission_inactive' where permission_id=j.permission_id; continue;
   elsif perm.valid_from>now() then
     update hq_warehouse.transfer_queue set next_attempt=perm.valid_from where permission_id=j.permission_id; continue;
   end if;
   if j.state='requested' then
     select * into reply from net._http_response where id=j.request_id;
     if not found and now()<j.requested_at+interval '3 minutes' then continue; end if;
     if reply.status_code=200 and reply.content is not null then
       packet:=reply.content::jsonb;
       if packet->>'dataset'=j.dataset and packet->>'revision'=j.revision::text
         and coalesce(packet->>'month',packet->>'day')=to_char(j.period,'YYYY-MM-DD')
         and encode(sha256(convert_to(packet::text,'UTF8')),'hex')=perm.content_digest then
         if j.dataset='manga_title_engagement_monthly' then
           staged:=hq_warehouse.stage_reading(j.permission_id,packet);
         else staged:=hq_warehouse.stage_department(j.permission_id,packet); end if;
         update hq_warehouse.transfer_queue set state=case when staged='accepted' then 'staged' else 'held' end,
           outcome=case when staged='accepted' then 'accepted' else 'intake_held' end where permission_id=j.permission_id;
         delete from net._http_response where id=j.request_id;
         handled:=handled+1; continue;
       end if;
     end if;
     delete from net._http_response where id=j.request_id;
     update hq_warehouse.transfer_queue set state='queued',outcome='source_unavailable',request_id=null,
       next_attempt=now()+least(60,1<<least(attempts,6))*interval '1 minute' where permission_id=j.permission_id;
     continue;
   end if;
   select * into strict route from hq_warehouse.transfer_route where dataset=j.dataset;
   expires:=floor(extract(epoch from least(perm.valid_until,clock_timestamp()+interval '90 seconds')))::bigint;
   message:=concat_ws('|','loxada-transfer-v1',route.project_ref,j.dataset,to_char(j.period,'YYYY-MM-DD'),j.revision,perm.permission_id,perm.content_digest,expires);
   select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex')
     into strict signature from vault.decrypted_secrets where id=route.signing_secret;
   req:=net.http_post(url=>'https://'||route.project_ref||'.supabase.co/rest/v1/rpc/approved_department_packet',
     headers=>jsonb_build_object('Content-Type','application/json','apikey',route.public_api_key),
     body=>jsonb_build_object('p_project',route.project_ref,'p_dataset',j.dataset,'p_period',j.period,'p_revision',j.revision,
       'p_permission',j.permission_id,'p_digest',perm.content_digest,'p_expires',expires,'p_signature',signature),timeout_milliseconds=>15000);
   update hq_warehouse.transfer_queue set state='requested',request_id=req,requested_at=now(),attempts=attempts+1,
     next_attempt=now()+interval '30 seconds',outcome='requested' where permission_id=j.permission_id;
   handled:=handled+1;
  exception when others then
   -- Never persist SQL errors or business payloads. One failed partition cannot block other departments.
   update hq_warehouse.transfer_queue set outcome='worker_error',next_attempt=now()+interval '5 minutes' where permission_id=j.permission_id;
  end;
 end loop;
 return handled;
end $$;
revoke all on function hq_warehouse.run_transfer_queue() from public,anon,authenticated,service_role;
select cron.schedule('stage-approved-department-transfers','* * * * *','select hq_warehouse.run_transfer_queue()');
