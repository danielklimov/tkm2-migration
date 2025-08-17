drop table if exists transf.dormitory;
create table transf.dormitory as
select
    xdorm.id as id,
    case t.community_type
        when 'males' then 'MALE'
        when 'females' then 'FEMALE'
        when 'male_females' then 'BOTH'
        else null
        end as type,
    t.capacity,
    t.supervisor_name,
    t.supervisor_contact_number,
    t.contract_company_name,
    xfile.id as contract_file_id,
    xlic.id as license_id,
    xaddr.id as address_id,
    t.created_at,
    t.updated_at,
    t.establishment_number as created_by,
    t.establishment_number as updated_by,
    0 as version,
    t.establishment_number as establishment_id
from
    source_data.up_establishment_dormitory_licenses t
    join transf.xid_dormitory_license xlic on
        t.id = xlic.source_id
    join transf.xid_dormitory xdorm on
        t.id = xdorm.source_id
    join transf.xid_entity xe on
        t.establishment_number = xe.establishment_number
    left join source_data.up_establishment_license_locations loc on
        t.id = loc.dormitory_license_id
    left join transf.xid_address xaddr on
        loc.id = xaddr.source_id
    left join transf.xid_file xfile on
        t.contract_file_id = xfile.source_id
    -- DK: see IST-3662 - eliminate dormitory_licenses that
    -- do not have valid license_file_id
    join transf.xid_file xfile2 on
        t.license_file_id = xfile2.source_id
;
