CREATE OR REPLACE FUNCTION hq_technical.detect()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare s record; k uuid; total integer:=0;
begin
 if not pg_try_advisory_xact_lock(746201015) then return 0;end if;
 delete from hq_technical.pending_signal p where not exists(select 1 from hq_technical.signals() sig where sig.signal_key=p.signal_key and sig.state='exception' and sig.detail in ('Expected run overdue','Daily run overdue'));
 for s in select * from hq_technical.signals() where state='exception' loop
 if s.detail in ('Expected run overdue','Daily run overdue') then
 insert into hq_technical.pending_signal(signal_key,first_seen) values(s.signal_key,clock_timestamp()) on conflict do nothing;
 if not exists(select 1 from hq_technical.pending_signal p where p.signal_key=s.signal_key and p.first_seen<=clock_timestamp()-interval '90 seconds') then continue;end if;
 end if;
 select id into k from hq_technical.incident where signal_key=s.signal_key and state<>'resolved' for update;
 if not found then
 insert into hq_technical.incident(signal_key,department,title,last_exception_at) values(s.signal_key,s.department,s.title,clock_timestamp()) returning id into k;
 insert into hq_technical.transition(incident_id,state,note,observed_state,observed_at) values(k,'open',s.detail,s.state,coalesce(s.evidence_at,statement_timestamp()));
 total:=total+1;
 else
 update hq_technical.incident set last_exception_at=clock_timestamp() where id=k;
 end if;
 end loop;
 return total;
end $function$
;