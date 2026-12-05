-- Slice 13F-A: strict packet validation; no transport or financial permission.
-- Only a future authenticated fixed-route worker may use this validator.
-- A syntactically valid digest is not a signature or evidence of a real refund.
create function hq_owner_finance.valid_refund_packet(p_department text,p_entry jsonb,p_observed timestamptz)
returns boolean language plpgsql immutable set search_path='' set timezone='UTC' as $$
declare p jsonb; stamp timestamptz; deadline timestamptz; id uuid; assessment uuid;
begin
 if p_department is null or p_department not in ('manga','anime','merch')
 or p_observed is null or not isfinite(p_observed)
 or jsonb_typeof(p_entry) is distinct from 'object'
 or not(p_entry ?& array['id','digest','packet'])
 or p_entry-array['id','digest','packet']<>'{}'::jsonb then return false;end if;
 p:=p_entry->'packet';
 if jsonb_typeof(p) is distinct from 'object'
 or not(p ?& array['version','department','id','assessment_id','source_digest','reason','currency','amount_centavos','requester','reviewer','proposal_evidence_digest','review_evidence_digest','reviewed_at','expires_at'])
 or p-array['version','department','id','assessment_id','source_digest','reason','currency','amount_centavos','requester','reviewer','proposal_evidence_digest','review_evidence_digest','reviewed_at','expires_at']<>'{}'::jsonb
 or p->'version' is distinct from '1'::jsonb
 or p->>'department' is distinct from p_department or p->>'currency' is distinct from 'PHP'
 or p->>'id' is distinct from p_entry->>'id'
 or coalesce(p_entry->>'digest','') !~ '^[0-9a-f]{64}$'
 or hq_owner_finance.digest(p) is distinct from p_entry->>'digest'
 or coalesce(p->>'source_digest','') !~ '^[0-9a-f]{64}$'
 or coalesce(p->>'requester','') !~ '^[0-9a-f]{64}$'
 or coalesce(p->>'reviewer','') !~ '^[0-9a-f]{64}$'
 or p->>'requester'=p->>'reviewer'
 or coalesce(p->>'proposal_evidence_digest','') !~ '^[0-9a-f]{64}$'
 or coalesce(p->>'review_evidence_digest','') !~ '^[0-9a-f]{64}$'
 or jsonb_typeof(p->'amount_centavos') is distinct from 'string'
 or coalesce(p->>'amount_centavos','') !~ '^[1-9][0-9]{0,11}$'
 or not coalesce(case p_department when 'manga' then p->>'reason'='refund_due'
 when 'anime' then p->>'reason' in ('duplicate','ineligible')
 when 'merch' then p->>'reason'='overcharge_refund_due' end,false)
 then return false;end if;
 id:=(p->>'id')::uuid;assessment:=(p->>'assessment_id')::uuid;
 stamp:=(p->>'reviewed_at')::timestamptz;deadline:=(p->>'expires_at')::timestamptz;
 return coalesce(id is not null and assessment is not null
 and isfinite(stamp) and isfinite(deadline)
 and stamp<=p_observed+interval '10 seconds'
 and deadline>p_observed and deadline>stamp and deadline<=stamp+interval '24 hours',false);
exception when invalid_text_representation or invalid_datetime_format or datetime_field_overflow then return false;
end $$;
revoke all on function hq_owner_finance.valid_refund_packet(text,jsonb,timestamptz) from public,anon,authenticated,service_role;
