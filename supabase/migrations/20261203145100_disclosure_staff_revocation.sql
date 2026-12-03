-- A removed or changed HQ staff assignment must not resurrect a prior disclosure grant.
create function disclosure_review.revoke_on_staff_change() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if tg_op='DELETE' then
 update disclosure_review.delegation set revoked_at=statement_timestamp() where user_id=old.user_id and revoked_at is null;
 return old;
 end if;
 if new.role is distinct from old.role or new.created_at is distinct from old.created_at then
 update disclosure_review.delegation set revoked_at=statement_timestamp() where user_id=old.user_id and revoked_at is null;
 end if;
 return new;
end $$;
revoke all on function disclosure_review.revoke_on_staff_change() from public,anon,authenticated,service_role;
create trigger hq_disclosure_staff_revocation after delete or update on public.staff_roles for each row execute function disclosure_review.revoke_on_staff_change();
