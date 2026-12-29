-- Allow cancellation of saved drafts without requiring a harvest row.
CREATE OR REPLACE FUNCTION ayo_private.change_schedule(p_schedule_id uuid, p_action text, p_date date DEFAULT NULL::date, p_reason text DEFAULT NULL::text, p_yield numeric DEFAULT NULL::numeric, p_note text DEFAULT NULL::text, p_confirm boolean DEFAULT false, p_guideline_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare s public.planting_schedules;v public.variety_guidelines; h date; d date; st public.schedule_status; k uuid; moves jsonb;
begin
 select * into s from public.planting_schedules where id=p_schedule_id and (status in ('active','rescheduled') or (status='draft' and p_action='cancel')) and ayo_private.owns(land_id) for update;
 if not found then raise exception 'Jadwal tidak tersedia' using errcode='42501';end if;
 if p_action in ('reschedule','cancel') and nullif(btrim(p_reason),'') is null then raise exception 'Alasan wajib';end if;
 d:=s.planting_date;k:=s.guideline_id;
 if s.status='draft' then
 select estimated_harvest_date into h from public.harvests where schedule_id=s.id;
 else
 select estimated_harvest_date into strict h from public.harvests where schedule_id=s.id;
 end if;
 perform 1 from public.activities where schedule_id=s.id for update;
 case p_action
 when 'reschedule' then
 st:='rescheduled';d:=p_date;k:=coalesce(p_guideline_id,k);
 if d=s.planting_date or d<s.sowing_date or not exists(select from public.katam_guidelines g join public.lands l on g.district_id=l.district_id where l.id=s.land_id and g.id=k and g.is_verified and lower(g.commodity)='padi' and d between g.start_date and g.end_date) then raise exception 'Tanggal atau Katam tidak sesuai';end if;
 select * into strict v from public.variety_guidelines where id=s.variety_guideline_id;
 h:=(case v.basis when 'HSS' then s.sowing_date else d end)+v.maturity_days;
 if h<=d or exists(select from public.activities where schedule_id=s.id and status<>'done' and planned_date+(d-s.planting_date)>=h) then raise exception 'Kegiatan melewati panen';end if;
 select jsonb_agg(jsonb_build_object('id',id,'date',planned_date+(d-s.planting_date)) order by planned_date) into moves from public.activities where schedule_id=s.id and status<>'done';
 when 'cancel' then st:='cancelled';
 when 'harvest' then st:='harvested';
 if p_date is null or p_date<s.planting_date or p_date>(now() at time zone 'Asia/Jakarta')::date or p_yield<0 or p_yield::text in ('NaN','Infinity') then raise exception 'Panen tidak valid';end if;
 else raise exception 'Aksi tidak valid';end case;
 if p_confirm then
 update public.planting_schedules set planting_date=d,status=st,guideline_id=k where id=s.id;
 if st='rescheduled' then
 update public.activities set planned_date=planned_date+(d-s.planting_date) where schedule_id=s.id and status<>'done';
 update public.harvests set estimated_harvest_date=h where schedule_id=s.id;
 else
 update public.reminders r set status='cancelled' from public.activities a where r.activity_id=a.id and a.schedule_id=s.id and r.status='pending';
 if st='harvested' then update public.harvests set actual_harvest_date=p_date,actual_yield=p_yield,harvest_note=p_note where schedule_id=s.id;end if;
 end if;
 insert into public.schedule_histories(schedule_id,changed_by,old_status,new_status,old_planting_date,new_planting_date,reason) values(s.id,auth.uid(),s.status,st,s.planting_date,d,p_reason);
 insert into public.notifications(user_id,schedule_id,event_type,title,message) values(auth.uid(),s.id,p_action,'Jadwal tanam',case st when 'rescheduled' then 'Tanggal tanam disesuaikan menjadi '||d when 'cancelled' then 'Jadwal dibatalkan' else 'Panen dicatat' end);
 end if;
 return jsonb_build_object('status',st,'planting_date',d,'estimated_harvest_date',h,'moves',moves,'saved',coalesce(p_confirm,false));
end;
$function$;
