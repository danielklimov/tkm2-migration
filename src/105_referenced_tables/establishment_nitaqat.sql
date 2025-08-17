drop table if exists transf.establishment_nitaqat;

create table transf.establishment_nitaqat as
select
    xid.id,
    jsonb_build_object(
            'ar', n.nitaqat_color,
            'en',
            case trim(n.nitaqat_color)
                when 'مستبعد' then 'EXCLUDED'
                when 'احمر صغير (فئة أ)' then 'LITTLE_RED'
                when 'احمر' then 'RED'
                when 'اخضر صغير (فئة أ)' then 'LITTLE_GREEN'
                when 'اخضر منخفض' then 'LOW_GREEN'
                when 'اخضر متوسط' then 'MEDIUM_GREEN'
                when 'اخضر مرتفع' then 'HIGH_GREEN'
                when 'بلاتيني' then 'PLATINUM'
                else 'MIGRATION ERROR'
                end
    )::jsonb as name,
    n.color_id::bigint as code,
    now() as created_at,
    now() as updated_at,
    'SYSTEM' as created_by,
    'SYSTEM' as updated_by,
    0 as version
from (
         select distinct on (color_id) *
         from source_data.up_establishment_nitaqs
         where nitaqat_color is not null and color_id is not null
         order by color_id, created_at
     ) n
         join transf.xid_establishment_nitaqat xid
              on n.color_id = xid.source_id;
