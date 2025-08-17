-- check if the target table is not empty
insert into transf.xtt_validation_errors
with sub_economic_activity_count as (
    select count(1) as total_records
    from transf.sub_economic_activity
)
select
    'table_empty_check' as validation_name,
    'sub_economic_activity' as table_name,
    'none' as record_id,
    'Target table sub_economic_activity is empty' as error_description,
    current_timestamp as dtime_created
from
    sub_economic_activity_count
where 1=1
    and total_records = 0
;

-- name - null values check for the required field
insert into transf.xtt_validation_errors
select
    'name_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: name' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
where 1=1
    and name is null
;

-- code - null values check for the required field
insert into transf.xtt_validation_errors
select
    'code_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: code' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
where 1=1
    and code is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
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
        transf.sub_economic_activity
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- code uniqueness check
insert into transf.xtt_validation_errors
with code_duplicates as (
    select
        code,
        count(1) as duplicate_count
    from
        transf.sub_economic_activity
    group by code
    having count(1) > 1
)
select
    'code_uniqueness_check' as validation_name,
    'sub_economic_activity' as table_name,
    'multiple' as record_id,
    'duplicate code found: ' || code::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    code_duplicates
;