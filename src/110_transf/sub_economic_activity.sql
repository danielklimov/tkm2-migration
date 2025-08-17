drop table if exists transf.sub_economic_activity;
create table transf.sub_economic_activity as
select xid.id,
       jsonb_build_object(
               'ar', e.sub_economic_activity,
               'en', case xid.code::bigint when 781011 then 'Mediation in the recruitment of expatriate workers'
                      when 781012 then 'Mediation in the employment of Saudis'
                      when 782001 then 'Activities of temporary employment agencies for domestic labor services'
                      when 782002 then 'Activities of temporary employment agencies for expatriate labor services'
                      when 782003 then 'Activities of temporary employment agencies for Saudis'
                      else 'Untranslated'
                end
       )::jsonb as name,
       xid.code::bigint as code,
       now()    as created_at,
       now()    as updated_at,
       'SYSTEM' as created_by,
       'SYSTEM' as updated_by,
       0        as version
from (select distinct
      on (sub_economic_activity_id)
          sub_economic_activity_id::bigint,
          sub_economic_activity,
          created_at
      from source_data.up_establishment_establishments
      where sub_economic_activity_id is not null
        and sub_economic_activity is not null
      order by sub_economic_activity_id, created_at) e
         join transf.xid_sub_economic_activity xid
              on e.sub_economic_activity_id = xid.code;
;
