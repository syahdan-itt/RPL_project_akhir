-- Generic invalidation events: never publish raw permission or land details.
create or replace function ayo_private.notify_access_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
 recipient uuid;
 previous_recipient uuid;
begin
 if tg_op = 'UPDATE' then
   if (new.grantee_user_id,new.land_id,new.status,new.share_land,new.share_schedule,new.share_estimate)
      is not distinct from
      (old.grantee_user_id,old.land_id,old.status,old.share_land,old.share_schedule,old.share_estimate) then
     return new;
   end if;
   previous_recipient := old.grantee_user_id;
 end if;
 for recipient in
   select distinct target.uid
   from (
     select new.grantee_user_id as uid
     union all select previous_recipient
     union all
     select f.user_id from public.lands l
     join public.farmers f on f.id=l.farmer_id where l.id=new.land_id
   ) target
   where target.uid is not null
 loop
   insert into public.notifications(user_id,event_type,title,message)
   values(recipient,'access_changed','Akses data diperbarui',
     'Data berbagi berubah. Muat ulang untuk memeriksa akses terbaru.');
 end loop;
 return new;
end;
$function$;
revoke all on function ayo_private.notify_access_change() from public, anon, authenticated;
create trigger notify_access_change
after insert or update on public.access_permissions
for each row execute function ayo_private.notify_access_change();
