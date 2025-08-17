drop table if exists transf.visa_request;
create table transf.visa_request as
select
    x.id,
    r.number,
    'CREATED' as status,
    (
        select count(*)
        from source_data.up_e_services_visa v
        where v.visa_request_uuid = r.uuid
    )::bigint as total,
    r.expires_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as expires_at,
    r.created_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as created_at,
    r.created_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as updated_at,
    r.company_number as created_by,
    r.company_number as updated_by,
    0 as version,
    r.company_number as establishment_id
from
    source_data.up_e_services_visa_request r
        join transf.xid_visa_request x on r.uuid = x.source_id
        join transf.xid_entity xe on xe.establishment_number = r.company_number;
