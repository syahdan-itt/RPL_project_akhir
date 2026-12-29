create or replace function ayo_private.change_schedule_checked(
 p_schedule_id uuid, p_action text, p_date date default null,
 p_reason text default null, p_yield numeric default null, p_note text default null,
 p_confirm boolean default false, p_guideline_id uuid default null,
 p_expected_revision text default null
) returns jsonb language plpgsql security definer set search_path=''
as $function$
declare s public.planting_schedules; revision text; result jsonb;
begin
 select * into s from public.planting_schedules
 where id=p_schedule_id and ayo_private.owns(land_id) for update;
 if not found then raise exception 'Jadwal tidak tersedia' using errcode='42501'; end if;
 perform 1 from public.activities where schedule_id=s.id order by id for update;
 perform 1 from public.harvests where schedule_id=s.id for update;
 select md5(jsonb_build_object('schedule',to_jsonb(s),
   'activities',(select jsonb_agg(to_jsonb(a) order by a.id) from public.activities a where a.schedule_id=s.id),
   'harvest',(select to_jsonb(h) from public.harvests h where h.schedule_id=s.id))::text)
 into revision;
 if p_confirm and (p_expected_revision is null or p_expected_revision<>revision) then
   raise exception 'Data berubah. Muat ulang dan tinjau kembali.' using errcode='40001';
 end if;
 result:=ayo_private.change_schedule(p_schedule_id,p_action,p_date,p_reason,p_yield,p_note,p_confirm,p_guideline_id);
 return result||jsonb_build_object('revision',revision);
end;
$function$;
revoke all on function ayo_private.change_schedule_checked(uuid,text,date,text,numeric,text,boolean,uuid,text) from public,anon;
grant execute on function ayo_private.change_schedule_checked(uuid,text,date,text,numeric,text,boolean,uuid,text) to authenticated;
create or replace function public.change_schedule_checked(
 p_schedule_id uuid, p_action text, p_date date default null,
 p_reason text default null, p_yield numeric default null, p_note text default null,
 p_confirm boolean default false, p_guideline_id uuid default null,
 p_expected_revision text default null
) returns jsonb language sql security invoker set search_path=''
as $function$
 select ayo_private.change_schedule_checked(p_schedule_id,p_action,p_date,p_reason,p_yield,p_note,p_confirm,p_guideline_id,p_expected_revision)
$function$;
revoke all on function public.change_schedule_checked(uuid,text,date,text,numeric,text,boolean,uuid,text) from public,anon;
grant execute on function public.change_schedule_checked(uuid,text,date,text,numeric,text,boolean,uuid,text) to authenticated;
