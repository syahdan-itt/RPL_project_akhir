begin;
create temporary table fe_backend_results (scenario text primary key, passed boolean not null) on commit drop;
do $test$
declare
 farmer_uid uuid:=gen_random_uuid();
 owner_uid uuid:=gen_random_uuid();
 broker_uid uuid:=gen_random_uuid();
 fid uuid;
 gid uuid;
 vid uuid;
 district uuid;
 land_a uuid:=gen_random_uuid();
 land_b uuid:=gen_random_uuid();
 draft_a uuid:=gen_random_uuid();
 draft_b uuid:=gen_random_uuid();
 activity uuid:=gen_random_uuid();
 permission_a uuid;
 permission_b uuid;
 permission_c uuid;
 result jsonb;
 rejected boolean;
 n bigint;
begin
 insert into auth.users(id,aud,role,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data)
 select uid,'authenticated','authenticated',uid::text||'@fe-regression.invalid',now(),
 jsonb_build_object('ayo_role',app_role),
 jsonb_build_object('fullname','FE regression synthetic','consent',true,'policy_version','G2-v2')
 from (values(farmer_uid,'farmer'),(owner_uid,'land_owner'),(broker_uid,'broker')) t(uid,app_role);
 select id into strict fid from public.farmers where user_id=farmer_uid;
 select id,district_id into strict gid,district from public.katam_guidelines where is_verified order by id limit 1;
 select id into strict vid from public.variety_guidelines where is_verified order by id limit 1;
 insert into public.lands(id,farmer_id,district_id,name,location,area)
 values(land_a,fid,district,'FE synthetic A','Synthetic test',1),
       (land_b,fid,district,'FE synthetic B','Synthetic test',1);
 insert into public.planting_schedules(id,land_id,guideline_id,variety_guideline_id,planting_date,area_ha,status)
 values(draft_a,land_a,gid,vid,date '2027-01-15',1,'draft'),
       (draft_b,land_b,gid,vid,date '2027-01-15',1,'draft');
 perform set_config('request.jwt.claim.sub',farmer_uid::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',farmer_uid,'role','authenticated')::text,true);

 -- The real RPC is called as authenticated; the fixture itself uses administrator access.
 execute 'set local role authenticated';
 result:=public.change_schedule(draft_a,'cancel',p_reason=>'Uji pembatalan',p_confirm=>false);
 execute 'reset role';
 if result->>'saved'<>'false' or result->>'status'<>'cancelled'
 or not exists(select from public.planting_schedules where id=draft_a and status='draft')
 or exists(select from public.schedule_histories where schedule_id=draft_a) then
 raise exception 'Preview changed persisted data';end if;
 insert into fe_backend_results values('draft preview without harvest does not write',true);

 rejected:=false;
 begin
 execute 'set local role authenticated';
 perform public.change_schedule(draft_a,'cancel',p_reason=>'   ',p_confirm=>true);
 exception when others then
 rejected:=sqlerrm='Alasan wajib';
 end;
 execute 'reset role';
 if not rejected then raise exception 'Blank cancellation reason accepted or wrong error';end if;
 insert into fe_backend_results values('blank cancellation reason rejected',true);

 foreach n in array array[1,2] loop
 rejected:=false;
 begin
 execute 'set local role authenticated';
 perform public.change_schedule(draft_a,case n when 1 then 'harvest' else 'reschedule' end,
 p_date=>date '2027-01-20',p_reason=>'Test',p_confirm=>true);
 exception when insufficient_privilege then rejected:=true;
 end;
 execute 'reset role';
 if not rejected then raise exception 'Draft accepted a running-cycle-only action';end if;
 end loop;
 insert into fe_backend_results values('draft harvest and reschedule remain prohibited',true);

 perform set_config('request.jwt.claim.sub',owner_uid::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',owner_uid,'role','authenticated')::text,true);
 rejected:=false;
 begin
 execute 'set local role authenticated';
 perform public.change_schedule(draft_a,'cancel',p_reason=>'Not owner',p_confirm=>true);
 exception when insufficient_privilege then rejected:=true;
 end;
 execute 'reset role';
 if not rejected then raise exception 'Other account cancelled draft';end if;
 insert into fe_backend_results values('other account cannot cancel draft',true);
 perform set_config('request.jwt.claim.sub',farmer_uid::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',farmer_uid,'role','authenticated')::text,true);

 execute 'set local role authenticated';
 result:=public.change_schedule(draft_a,'cancel',p_reason=>'Uji pembatalan',p_confirm=>true);
 execute 'reset role';
 if result->>'saved'<>'true'
 or not exists(select from public.planting_schedules where id=draft_a and status='cancelled')
 or (select count(*) from public.schedule_histories where schedule_id=draft_a and old_status='draft' and new_status='cancelled' and reason='Uji pembatalan')<>1
 or (select count(*) from public.notifications where schedule_id=draft_a and user_id=farmer_uid and event_type='cancel')<>1
 then raise exception 'Cancellation/history/notification mismatch';end if;
 insert into fe_backend_results values('draft cancellation saves status history notification atomically',true);

 rejected:=false;
 begin
 execute 'set local role authenticated';
 perform public.change_schedule(draft_a,'cancel',p_reason=>'Duplicate',p_confirm=>true);
 exception when insufficient_privilege then rejected:=true;end;
 execute 'reset role';
 if not rejected then raise exception 'Closed draft accepted duplicate mutation';end if;
 insert into fe_backend_results values('closed cycle rejects duplicate cancellation',true);

 insert into public.harvests(schedule_id,estimated_harvest_date) values(draft_b,date '2027-05-01');
 insert into public.activities(id,schedule_id,name,planned_date) values(activity,draft_b,'Synthetic activity',date '2027-01-22');
 insert into public.reminders(activity_id,message,remind_at,status,sent_at)
 values(activity,'Sent synthetic reminder',now()-interval '1 day','sent',now()-interval '1 day');
 execute 'set local role authenticated';
 perform public.change_schedule(draft_b,'cancel',p_reason=>'Uji pengingat',p_confirm=>true);
 execute 'reset role';
 if exists(select from public.reminders where activity_id=activity and status='pending')
 or not exists(select from public.reminders where activity_id=activity and status='sent')
 or not exists(select from public.harvests where schedule_id=draft_b and estimated_harvest_date=date '2027-05-01') then
 raise exception 'Reminder or harvest history mismatch';end if;
 insert into fe_backend_results values('cancellation stops pending reminders and retains sent reminders and estimate',true);

 execute 'set local role authenticated';
 insert into public.access_permissions(land_id,grantee_user_id,share_land,share_schedule,share_estimate,status)
 values(land_a,owner_uid,true,true,true,'active') returning id into permission_a;
 insert into public.access_permissions(land_id,grantee_user_id,share_land,share_schedule,share_estimate,status)
 values(land_a,broker_uid,false,false,true,'active') returning id into permission_b;
 insert into public.access_permissions(land_id,grantee_user_id,share_land,share_schedule,share_estimate,status)
 values(land_b,owner_uid,true,false,true,'active') returning id into permission_c;
 execute 'reset role';
 select count(*) into n from public.notifications where user_id=owner_uid and event_type='access_changed';
 if n<>2 then raise exception 'Grant events missing';end if;
 insert into fe_backend_results values('grant events delivered to affected account inbox',true);
 execute 'set local role authenticated';
 update public.access_permissions set share_schedule=false where id=permission_a;
 execute 'reset role';
 if (select count(*) from public.notifications where user_id=owner_uid and event_type='access_changed')<>n+1 then
 raise exception 'Scope update event missing';end if;
 insert into fe_backend_results values('scope change creates invalidation event',true);
 execute 'set local role authenticated';
 update public.access_permissions set share_schedule=false where id=permission_a;
 execute 'reset role';
 if (select count(*) from public.notifications where user_id=owner_uid and event_type='access_changed')<>n+1 then
 raise exception 'No-op created duplicate event';end if;
 insert into fe_backend_results values('no-op update does not create redundant event',true);
 execute 'set local role authenticated';
 update public.access_permissions set status='revoked' where id=permission_a;
 execute 'reset role';
 if not exists(select from public.access_permissions where id=permission_b and status='active')
 or not exists(select from public.access_permissions where id=permission_c and status='active')
 or (select count(*) from public.notifications where user_id=owner_uid and event_type='access_changed')<>n+2 then
 raise exception 'Revocation affected other permissions or no event';end if;
 insert into fe_backend_results values('single revocation preserves other land-recipient pairs and creates event',true);
 perform set_config('request.jwt.claim.sub',owner_uid::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',owner_uid,'role','authenticated')::text,true);
 execute 'set local role authenticated';
 select count(*) into n from public.notifications where user_id<>owner_uid;
 if n<>0 then raise exception 'RLS exposed another inbox';end if;
 select count(*) into n from public.notifications where event_type='access_changed' and schedule_id is null and reminder_id is null
 and message='Data berbagi berubah. Muat ulang untuk memeriksa akses terbaru.';
 execute 'reset role';
 if n<>4 then raise exception 'Expected generic events not readable after revocation';end if;
 insert into fe_backend_results values('recipient can read own generic invalidation after revocation; other inboxes hidden',true);

 perform set_config('request.jwt.claim.sub',farmer_uid::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',farmer_uid,'role','authenticated')::text,true);
 execute 'set local role authenticated';
 perform public.withdraw_consent();
 execute 'reset role';
 if exists(select from public.access_permissions where id in(permission_b,permission_c) and status='active') then
 raise exception 'Consent withdrawal did not revoke remaining grants';end if;
 if not exists(select from auth.users where id=farmer_uid) then raise exception 'Consent withdrawal deleted account';end if;
 if (select count(*) from public.notifications where user_id=broker_uid and event_type='access_changed')<>2 then
 raise exception 'Consent withdrawal did not emit recipient invalidation';end if;
 insert into fe_backend_results values('consent withdrawal emits revocation events and preserves account',true);
end;
$test$;
select jsonb_build_object('passed',count(*),'failed',count(*) filter(where not passed),'scenarios',jsonb_agg(scenario order by scenario),'cleanup','ROLLBACK follows; synthetic fixtures are not committed') as test_results from fe_backend_results;
rollback;
