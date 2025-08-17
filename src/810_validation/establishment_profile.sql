-- Check for missing tax number
insert into transf.xtt_validation_errors
select
    'tax_number' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null tax number' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and tax_number is null
;

-- Check for missing email
insert into transf.xtt_validation_errors
select
    'email' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null email value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and email is null
;

-- Check for invalid email format
insert into transf.xtt_validation_errors
select
    'email_format' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'invalid email format' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and email is not null
    and email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
;

-- Check for missing contact number
insert into transf.xtt_validation_errors
select
    'contact_number' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null contact number' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and contact_number is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and updated_by is null
;

-- Check for missing entity_id
insert into transf.xtt_validation_errors
select
    'entity_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null entity_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and entity_id is null
;

-- Check for missing establishment_size_id
insert into transf.xtt_validation_errors
select
    'establishment_size_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null establishment_size_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and establishment_size_id is null
;

-- Check for missing establishment_nitaqat_id
insert into transf.xtt_validation_errors
select
    'establishment_nitaqat_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null establishment_nitaqat_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and establishment_nitaqat_id is null
;

-- Check for foreign key integrity with entity table
insert into transf.xtt_validation_errors
select
    'entity_fk' as validation_name,
    'establishment_profile' as table_name,
    ep.id::varchar as record_id,
    'entity_id references non-existent entity' as error_description,
    current_timestamp
from
    transf.establishment_profile ep
left join
    transf.entity e on ep.entity_id = e.id
where 1=1
    and ep.entity_id is not null
    and e.id is null
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.establishment_profile
)
select
    'id_uniqueness' as validation_name,
    'establishment_profile' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;
