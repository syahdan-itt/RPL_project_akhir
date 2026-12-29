begin;
create temporary table fe_live_output(payload jsonb) on commit drop;
do $fixture$
declare
 run_id uuid:=gen_random_uuid(); district_a uuid:=gen_random_uuid(); district_b uuid:=gen_random_uuid();
 code_a text:='FE'||substr(md5(run_id::text),1,8); code_b text:='FX'||substr(md5(run_id::text),1,8);
 accounts jsonb:='{}'; account_label text; app_role text; uid uuid; email text; password text; farmer_id uuid;
 kg uuid:=gen_random_uuid(); variety uuid:=gen_random_uuid(); hst uuid:=gen_random_uuid(); hss uuid:=gen_random_uuid();
 land_a uuid:=gen_random_uuid(); land_b uuid:=gen_random_uuid(); land_c uuid:=gen_random_uuid();
 land_d uuid:=gen_random_uuid(); land_e uuid:=gen_random_uuid(); land_out uuid:=gen_random_uuid();
 schedule_a uuid:=gen_random_uuid(); schedule_b uuid:=gen_random_uuid(); schedule_c uuid:=gen_random_uuid();
 schedule_d uuid:=gen_random_uuid(); schedule_e uuid:=gen_random_uuid(); duplicate_a uuid:=gen_random_uuid();
 activity_a uuid:=gen_random_uuid(); activity_done uuid:=gen_random_uuid();
begin
 insert into public.districts(id,code,name,regency) values(district_a,code_a,'FE live synthetic district','Synthetic'),(district_b,code_b,'FE live outside district','Synthetic');
 foreach account_label in array array['farmer','farmer2','owner','broker','official','delete'] loop
  uid:=gen_random_uuid();email:='fe-live-'||uid::text||'@example.invalid';password:=gen_random_uuid()::text||gen_random_uuid()::text;
  app_role:=case account_label when 'owner' then 'land_owner' when 'broker' then 'broker' when 'official' then 'village_official' else 'farmer' end;
  insert into auth.users(instance_id,id,aud,role,email,encrypted_password,email_confirmed_at,confirmation_token,recovery_token,email_change_token_new,email_change,raw_app_meta_data,raw_user_meta_data,created_at,updated_at)
  values('00000000-0000-0000-0000-000000000000',uid,'authenticated','authenticated',email,extensions.crypt(password,extensions.gen_salt('bf')),now(),'','','','',
    jsonb_build_object('provider','email','providers',jsonb_build_array('email'),'ayo_role',app_role,'district_code',code_a),
    jsonb_build_object('fullname','FE live synthetic '||account_label,'consent',true,'policy_version','G2-v2','test_run_id',run_id),now(),now());
  insert into auth.identities(provider_id,user_id,identity_data,provider,created_at,updated_at)
  values(uid::text,uid,jsonb_build_object('sub',uid,'email',email,'email_verified',true),'email',now(),now());
  accounts:=accounts||jsonb_build_object(account_label,jsonb_build_object('id',uid,'email',email,'password',password,'role',app_role));
 end loop;
 select id into strict farmer_id from public.farmers where user_id=(accounts->'farmer'->>'id')::uuid;
 insert into public.katam_guidelines(id,district_id,season,start_date,end_date,source,source_year,is_verified)
 values(kg,district_a,1,date '2026-01-01',date '2027-12-31','FE live synthetic integration',2027,true);
 insert into public.rice_varieties(id,name) values(variety,'FE live synthetic '||substr(run_id::text,1,8));
 insert into public.variety_guidelines(id,variety_id,version,maturity_days,basis,is_verified)
 values(hst,variety,1,110,'HST',true),(hss,variety,2,120,'HSS',true);
 insert into public.lands(id,farmer_id,district_id,name,location,area) values
 (land_a,farmer_id,district_a,'FE live A','Synthetic test',1),
 (land_b,farmer_id,district_a,'FE live B','Synthetic test',1),
 (land_c,farmer_id,district_a,'FE live Draft','Synthetic test',1),
 (land_d,farmer_id,district_a,'FE live Harvest','Synthetic test',1),
 (land_e,farmer_id,district_a,'FE live Zero','Synthetic test',1),
 (land_out,farmer_id,district_b,'FE live Outside','Synthetic test',1);
 insert into public.planting_schedules(id,land_id,guideline_id,variety_guideline_id,planting_date,sowing_date,area_ha,status) values
 (schedule_a,land_a,kg,hst,date '2027-01-15',date '2027-01-01',1,'active'),
 (schedule_b,land_b,kg,hss,date '2027-01-15',date '2027-01-01',1,'active'),
 (schedule_c,land_c,kg,hst,date '2027-01-15',date '2027-01-01',1,'draft'),
 (schedule_d,land_d,kg,hst,date '2026-01-15',date '2026-01-01',1,'active'),
 (schedule_e,land_e,kg,hst,date '2026-01-15',date '2026-01-01',1,'active');
 insert into public.harvests(schedule_id,estimated_harvest_date) values
 (schedule_a,date '2027-05-05'),(schedule_b,date '2027-05-01'),(schedule_d,date '2026-05-05'),(schedule_e,date '2026-05-05');
 insert into public.activities(id,schedule_id,name,planned_date) values(activity_a,schedule_a,'FE live pending',date '2027-01-22');
 insert into public.activities(id,schedule_id,name,planned_date,status,completed_at)
 values(activity_done,schedule_a,'FE live completed',date '2027-01-16','done',now());
 insert into fe_live_output values(jsonb_build_object('run_id',run_id,'accounts',accounts,'district',district_a,'outside_district',district_b,
 'katam',kg,'variety',variety,'hst',hst,'hss',hss,
 'lands',jsonb_build_object('a',land_a,'b',land_b,'draft',land_c,'harvest',land_d,'zero',land_e,'outside',land_out),
 'schedules',jsonb_build_object('a',schedule_a,'b',schedule_b,'draft',schedule_c,'harvest',schedule_d,'zero',schedule_e,'duplicate',duplicate_a),
 'activities',jsonb_build_object('pending',activity_a,'done',activity_done)));
end $fixture$;
select payload from fe_live_output;
commit;
