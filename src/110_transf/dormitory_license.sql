drop table if exists transf.dormitory_license;
create table transf.dormitory_license as
-- Generation of dormitory license numbers.
-- 1. generate as many unique random numbers between 1 and 10^8
--    as there are rows in dormitory_licenses table.
with license_numbers_pool as (
select distinct
    floor(random() * 100000000)::int as rnd,
    -- row_number will be used for join
    row_number() over () as rn
from
    generate_series(1, (select count(1) from source_data.up_establishment_dormitory_licenses)) 
)
-- 2. row_number for each source record
, dorm_license_rownumbers as (
select
    row_number() over () as rn,
    id
from
    source_data.up_establishment_dormitory_licenses
)
-- Main query
select
    x.id,
    lpad(lnp.rnd::varchar, 8, '0') as number,
    xfile.id as file_id,
    case t.status
        when 'active' then 'VALID'
        else 'EXPIRED'
    end as status,
    t.license_start_date as issue_at,
    t.license_end_date as expiry_at,
    t.created_at as created_at,
    t.updated_at as updated_at,
    t.establishment_number as created_by,
    t.establishment_number as updated_by,
    0 as version
from
    source_data.up_establishment_dormitory_licenses t
    -- generated PKs
    join transf.xid_dormitory_license x on
        t.id = x.source_id
    -- row numbers
    join dorm_license_rownumbers lrn on
        t.id = lrn.id
    -- random series
    join license_numbers_pool lnp on
        lrn.rn = lnp.rn
    -- file id mapping
    join transf.xid_file xfile on
        t.license_file_id = xfile.source_id
where 1=1
;
