-- Check for missing entity name
insert into transf.xtt_validation_errors
select
    'name' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null or default entity name' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and (name is null or name = 'default establishment name');

-- Check for entity number
insert into transf.xtt_validation_errors
select
    'number' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity number' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and number is null
;

-- Check for missing entity type
insert into transf.xtt_validation_errors
select
    'type' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity type' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and type is null
;

-- Check for missing entity status
insert into transf.xtt_validation_errors
select
    'status' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity status' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and status is null
;

-- Check for missing CR number
insert into transf.xtt_validation_errors
select
    'cr_number' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null CR number' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and cr_number is null
;

-- Check for missing CR status
insert into transf.xtt_validation_errors
select
    'cr_status' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null CR status' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and cr_status is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and updated_by is null
;

-- Check for missing sub_economic_activity_id
insert into transf.xtt_validation_errors
select
    'sub_economic_activity_id' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null sub_economic_activity_id value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and sub_economic_activity_id is null
;

-- Check for unified numbers consistency
insert into transf.xtt_validation_errors
select
    'unified_numbers' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'both unified numbers are null' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and unified_national_number is null
    and unified_number_id is null
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.entity
)
select
    'id_uniqueness' as validation_name,
    'entity' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;
