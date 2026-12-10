CREATE OR REPLACE FUNCTION public.hq_staff_change_queue()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare viewer_id uuid:=auth.uid(); role_name text;
begin
 select s.role into role_name from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=viewer_id and u.email_confirmed_at is not null;
 if role_name is null or role_name not in ('executive','tech_admin') then raise insufficient_privilege;end if;
 return (select coalesce(jsonb_agg(jsonb_build_object('id',x.id,'target_email',u.email,'expected_role',x.expected_role,'desired_role',x.desired_role,'reason',x.reason,'authority_ref',x.authority_ref,'requested_at',x.requested_at,'expires_at',x.expires_at,'requested_by',a.email,'state',coalesce(o.action,case when x.expires_at<=now() then 'expired' else 'pending' end),'recorded_at',o.recorded_at,'can_act',case when role_name='executive' then x.requested_by=viewer_id else x.target<>viewer_id and x.requested_by<>viewer_id end) order by x.requested_at desc),'[]'::jsonb)
 from (select * from hq_staff_access.request order by requested_at desc limit 100) x join auth.users u on u.id=x.target left join auth.users a on a.id=x.requested_by left join hq_staff_access.outcome o on o.request_id=x.id);
end $function$
;;
