-- Explicit non-metric feasibility evidence; existing numerical publication contract unchanged.
alter table hq_opportunities.case_binding add column catalog_evidence jsonb check (catalog_evidence is null or jsonb_typeof(catalog_evidence)='object');
CREATE OR REPLACE FUNCTION hq_opportunities.intake_case(packet jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare p_month date; ev jsonb; id uuid; fp text:=encode(sha256(convert_to(packet::text,'UTF8')),'hex'); valid_until timestamptz; existing text; catalog jsonb; base_keys text[]:=array['source_case','revision','path','subject_ref','period','evidence_revision','evidence_digest','rationale','rights_inquiry','product_category','approval_ref','approved_until'];
begin
 if jsonb_typeof(packet) is distinct from 'object' or not(packet ?& base_keys) or packet-(base_keys||array['catalog_evidence'])<>'{}'::jsonb then raise exception 'Invalid case package'; end if;
 p_month:=(packet->>'period')::date; valid_until:=(packet->>'approved_until')::timestamptz;
 if extract(day from p_month)<>1 or valid_until<=now() or valid_until>now()+interval '7 days' or (packet->>'revision')::integer is distinct from 1 then raise exception 'Invalid case period or approval'; end if;
 if packet ? 'catalog_evidence' then
   catalog:=packet->'catalog_evidence';
   if jsonb_typeof(catalog) is distinct from 'object' or not(catalog ?& array['dataset','period','revision','subject_ref','title','availability'])
      or catalog-array['dataset','period','revision','subject_ref','title','availability']<>'{}'::jsonb
      or catalog->>'dataset' is distinct from 'catalog_readiness'
      or catalog->>'period' is distinct from p_month::text
      or p_month is distinct from date_trunc('month',statement_timestamp() at time zone 'Asia/Manila')::date
      or catalog->'revision' is distinct from '1'::jsonb or (packet->>'evidence_revision')::integer is distinct from 1
      or catalog->>'subject_ref' is distinct from packet->>'subject_ref'
      or length(btrim(coalesce(catalog->>'title',''))) not between 1 and 240
      or coalesce(catalog->>'availability','') not in ('listed','scheduled')
      or (packet->>'path'='manga_to_anime' and catalog->>'availability'<>'listed')
      or encode(sha256(convert_to(catalog::text,'UTF8')),'hex') is distinct from packet->>'evidence_digest'
      then raise exception 'Invalid approved catalog evidence'; end if;
   -- Catalog release is authorized by the independently reviewed source approval, not a warehouse permission.
   ev:=jsonb_build_object('permission_id',packet->>'approval_ref');
 else
   ev:=hq_opportunities.bound_evidence(packet->>'path',p_month,packet->>'subject_ref',(packet->>'evidence_revision')::integer,packet->>'evidence_digest');
   if ev is null then raise exception 'Exact approved published evidence required'; end if;
 end if;
 insert into hq_opportunities.proposals(path,source_case,revision,subject_ref,period_start,period_end,evidence_ref,evidence_revision,approval_ref,rights_inquiry,rationale,product_category)
 values(packet->>'path',(packet->>'source_case')::uuid,1,packet->>'subject_ref',p_month,(p_month+interval '1 month')::date-1,(ev->>'permission_id')::uuid,(packet->>'evidence_revision')::integer,(packet->>'approval_ref')::uuid,packet->>'rights_inquiry',packet->>'rationale',packet->>'product_category')
 on conflict(path,source_case,revision) do nothing returning proposals.id into id;
 if id is not null then
  insert into hq_opportunities.case_binding(proposal_id,evidence_digest,approved_until,intake_digest,catalog_evidence) values(id,packet->>'evidence_digest',valid_until,fp,catalog);
 else
  select p.id,b.intake_digest into id,existing from hq_opportunities.proposals p left join hq_opportunities.case_binding b on b.proposal_id=p.id where p.path=packet->>'path' and p.source_case=(packet->>'source_case')::uuid and p.revision=1;
  if existing is distinct from fp then raise exception 'Conflicting case package'; end if;
 end if;
 return id;
end $function$;
CREATE OR REPLACE FUNCTION hq_opportunities.case_evidence(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
 select case when b.catalog_evidence is not null then
   case when p.period_start=date_trunc('month',statement_timestamp() at time zone 'Asia/Manila')::date
    and encode(sha256(convert_to(b.catalog_evidence::text,'UTF8')),'hex')=b.evidence_digest
    then b.catalog_evidence end
  else hq_opportunities.bound_evidence(p.path,p.period_start,p.subject_ref,p.evidence_revision,b.evidence_digest) end
 from hq_opportunities.proposals p join hq_opportunities.case_binding b on b.proposal_id=p.id
 join hq_opportunities.source_observation o on o.proposal_id=p.id
 where p.id=p_id and b.revoked_at is null and b.approved_until>now()
 and o.state='active' and o.observed_at>now()-interval '10 minutes'
$function$;
