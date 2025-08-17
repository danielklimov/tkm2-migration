-- Check for coordinate nulls (latitude and longitude)
insert into transf.xtt_validation_errors
select
    'coordinates' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null latitude or longitude' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (latitude is null or longitude is null)
;

-- Check for missing city information
insert into transf.xtt_validation_errors
select
    'city' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null city value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (city is null or city->>'en' is null or city->>'ar' is null)
;

-- Check for missing neighbourhood information
insert into transf.xtt_validation_errors
select
    'neighbourhood' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null neighbourhood value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (neighbourhood is null or neighbourhood->>'en' is null or neighbourhood->>'ar' is null)
;

-- Check for missing area information
insert into transf.xtt_validation_errors
select
    'area' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null area value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (area is null or area->>'en' is null or area->>'ar' is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and updated_by is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (created_at is null or updated_at is null)
;

-- Validate coordinates are within reasonable ranges (latitude: -90 to 90, longitude: -180 to 180)
insert into transf.xtt_validation_errors
select
    'coordinate_range' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'invalid coordinate range' as error_description,
    current_timestamp
from
    transf.address
where 1=1
  and latitude is not null
  and longitude is not null
  and latitude ~ '^-?[0-9]+\.?[0-9]*$'  -- Check if latitude is numeric
    and longitude ~ '^-?[0-9]+\.?[0-9]*$' -- Check if longitude is numeric
    and (
        latitude::numeric < -90 or latitude::numeric > 90 or
        longitude::numeric < -180 or longitude::numeric > 180
    )
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.address
)
select
    'id_uniqueness' as validation_name,
    'address' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;