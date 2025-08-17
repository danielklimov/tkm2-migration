-- check if the target table is not empty
insert into transf.xtt_validation_errors
with visa_request_count as (
    select count(1) as total_records
    from transf.visa_request
)
select
    'table_empty_check' as validation_name,
    'visa_request' as table_name,
    'none' as record_id,
    'Target table visa_request is empty' as error_description,
    current_timestamp as dtime_created
from
    visa_request_count
where 1=1
    and total_records = 0
;

-- number - null values check for the required field
insert into transf.xtt_validation_errors
select
    'number_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: number' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and number is null
;

-- status - null values check for the required field
insert into transf.xtt_validation_errors
select
    'status_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: status' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and status is null
;

-- total - null values check for the required field
insert into transf.xtt_validation_errors
select
    'total_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: total' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and total is null
;

-- establishment_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'establishment_id_fk_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'foreign key violation: establishment_id not found in entity table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and establishment_id is not null
    and establishment_id not in (
        select number from transf.entity
    )
;

-- establishment_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'establishment_id_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: establishment_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and establishment_id is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and created_at is null
;

-- id uniqueness check
insert into transf.xtt_validation_errors
with id_duplicates as (
    select
        id,
        count(1) as duplicate_count
    from
        transf.visa_request
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- number uniqueness check
insert into transf.xtt_validation_errors
with number_duplicates as (
    select
        number,
        count(1) as duplicate_count
    from
        transf.visa_request
    group by number
    having count(1) > 1
)
select
    'number_uniqueness_check' as validation_name,
    'visa_request' as table_name,
    'multiple' as record_id,
    'duplicate number found: ' || number::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    number_duplicates
;