-- check if the target table is not empty
insert into transf.xtt_validation_errors
with visa_count as (
    select count(1) as total_records
    from transf.visa
)
select
    'table_empty_check' as validation_name,
    'visa' as table_name,
    'none' as record_id,
    'Target table visa is empty' as error_description,
    current_timestamp as dtime_created
from
    visa_count
where 1=1
    and total_records = 0
;

-- border_number - null values check for the required field
insert into transf.xtt_validation_errors
select
    'border_number_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: border_number' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and border_number is null
;

-- status - null values check for the required field
insert into transf.xtt_validation_errors
select
    'status_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: status' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and status is null
;

-- gender - null values check for the required field
insert into transf.xtt_validation_errors
select
    'gender_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: gender' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and gender is null
;

-- visa_request_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'visa_request_id_fk_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'foreign key violation: visa_request_id not found in visa_request table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and visa_request_id is not null
    and visa_request_id not in (
        select id from transf.visa_request
    )
;

-- visa_request_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'visa_request_id_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: visa_request_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and visa_request_id is null
;

-- establishment_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'establishment_id_fk_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'foreign key violation: establishment_id not found in entity table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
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
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: establishment_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and establishment_id is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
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
        transf.visa
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- border_number uniqueness check
insert into transf.xtt_validation_errors
with border_number_duplicates as (
    select
        border_number,
        count(1) as duplicate_count
    from
        transf.visa
    where border_number is not null
    group by border_number
    having count(1) > 1
)
select
    'border_number_uniqueness_check' as validation_name,
    'visa' as table_name,
    'multiple' as record_id,
    'duplicate border_number found: ' || border_number::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    border_number_duplicates
;