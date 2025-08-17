-- community_type - null values
insert into transf.xtt_validation_errors
select
    'community_type' as validation_name,
    'dormitory' as table_name,
    id::varchar as record_id,
    'null value' as error_description,
    current_timestamp
from
    transf.dormitory
where 1=1
    and type is null
;

-- license_id - existence of primary key record
insert into transf.xtt_validation_errors
select
    'license_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and license_id not in (
        select id from transf.dormitory_license
    )
;

-- valid establishment_id
insert into transf.xtt_validation_errors
select
    'establishment_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and establishment_id not in (
        select number from transf.entity
    )
;

-- valid address_id
insert into transf.xtt_validation_errors
select
    'address_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and address_id not in (
        select id from transf.address
    )
;

-- uniqueness of contract_file_id
insert into transf.xtt_validation_errors
with contract_file_id_counts as (
    select
        count(distinct contract_file_id) unique_contract_file_ids,
        count(1) total_count
    from
        transf.dormitory
    where contract_file_id is not null
)
select
    'contract_file_id_uniqueness' as validation_name,
    'dormitory' as table_name,
    'none' as record_id,
    'Duplicate contract_file_ids count: ' || (total_count - unique_contract_file_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    contract_file_id_counts
where 1=1
    and total_count > unique_contract_file_ids
;