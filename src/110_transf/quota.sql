drop table if exists transf.quota;
create table transf.quota as
select
    x.id,
    q.value,
    'MHRSD' as type,

    case
        when q.expiration_date < now() then 'EXPIRED'
        when q.expiration_date >= now() and q.value > 0 then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    q.expiration_date as expires_at,

    case
        when q.created_at is null then now()
        else q.created_at
        end as created_at,

    q.created_at as updated_at,

    q.company_identity as created_by,
    q.company_identity as updated_by,

    0 as version,
    0 as reserved_value,

    q.company_identity as establishment_id
from source_data.up_e_services_mhrsd_quota q
    join transf.xid_quota x on q.uuid::varchar(80) = x.uuid
    join transf.xid_entity xe on xe.establishment_number = q.company_identity;


insert into transf.quota (
    id, value, type, status, expires_at, created_at, updated_at, created_by, updated_by, version, reserved_value, establishment_id
)
select
    x.id,
    q.value,
    'INITIAL' as type,

    case
        when q.expiration_date < now() then 'EXPIRED'
        when q.expiration_date >= now() and q.value > 0 then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    q.expiration_date as expires_at,

    case
        when q.created_at is null then now()
        else q.created_at
        end as created_at,

    q.created_at as updated_at,

    q.company_identity as created_by,
    q.company_identity as updated_by,

    0 as version,
    0 as reserved_value,

    q.company_identity as establishment_id
from source_data.up_e_services_initial_quota q
     join transf.xid_quota x on q.uuid::varchar(80) = x.uuid
     join transf.xid_entity xe on xe.establishment_number = q.company_identity
;
