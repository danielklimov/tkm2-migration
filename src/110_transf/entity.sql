drop table if exists transf.entity;
create table transf.entity as
select
    x.id,
    e.establishment_number as number,
    case
        when e.establishment_name_ar is null then 'default establishment name'
        else e.establishment_name_ar
        end as name,
    'ESTABLISHMENT' as type,

    case
        when e.establishment_status_id = '1' then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    e.seven_hundred_number,
    e.unified_national_number,
    e.unified_number_id,
    case
        when e.cr_number ~ '^[0-9]+$' then cast(e.cr_number as bigint)
        else null
        end as cr_number,

    case
        when e.cr_status_code = '1' then 'ACTIVE'
        else 'INACTIVE'
        end as cr_status,

    case
        when e.created_at is null then now()
        else e.created_at
        end as created_at,

    --  No mapping. Default to created_at.
    e.created_at as updated_at,

    e.establishment_number as created_by,
    e.establishment_number as updated_by,
    0 as version,
    xsea.id as sub_economic_activity_id
from
    source_data.up_establishment_establishments e
        join transf.xid_entity x on e.id = x.source_id
        join transf.xid_sub_economic_activity xsea on xsea.code = e.sub_economic_activity_id::bigint
where
    e.status = 'active'
;
