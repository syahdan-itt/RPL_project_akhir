create or replace function ayo_private.my_access_permissions()
returns table(permission_id uuid,land_id uuid,land_name text,recipient_id uuid,recipient_name text,recipient_role text,status text,share_land boolean,share_schedule boolean,share_estimate boolean)
language sql stable security definer set search_path=''
as $function$
 select a.id,l.id,l.name::text,a.grantee_user_id,p.fullname::text,r.name::text,a.status::text,
 a.share_land,a.share_schedule,a.share_estimate
 from public.access_permissions a
 join public.lands l on l.id=a.land_id
 join public.profiles p on p.id=a.grantee_user_id
 join public.user_roles ur on ur.user_id=p.id
 join public.roles r on r.id=ur.role_id
 where ayo_private.owns(l.id)
 order by l.name,p.fullname,a.id
$function$;
revoke all on function ayo_private.my_access_permissions() from public,anon;
grant execute on function ayo_private.my_access_permissions() to authenticated;
create or replace function public.my_access_permissions()
returns table(permission_id uuid,land_id uuid,land_name text,recipient_id uuid,recipient_name text,recipient_role text,status text,share_land boolean,share_schedule boolean,share_estimate boolean)
language sql stable security invoker set search_path=''
as $function$ select * from ayo_private.my_access_permissions() $function$;
revoke all on function public.my_access_permissions() from public,anon;
grant execute on function public.my_access_permissions() to authenticated;
