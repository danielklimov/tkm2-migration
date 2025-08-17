-- Check for missing establishment_id
insert into transf.xtt_validation_errors
select
    'establishment_id' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null establishment_id' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and establishment_id is null
;

-- Check for missing upload_id
insert into transf.xtt_validation_errors
select
    'upload_id' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null upload_id' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and upload_id is null
;

-- Check for missing file name
insert into transf.xtt_validation_errors
select
    'name' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file name' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and name is null
;

-- Check for missing file type
insert into transf.xtt_validation_errors
select
    'type' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file type' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and type is null
;

-- Check for missing file size
insert into transf.xtt_validation_errors
select
    'size' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'zero or null file size' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and (size is null or size <= 0)
;

-- Check for missing file status
insert into transf.xtt_validation_errors
select
    'status' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file status' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and status is null
;

-- Check for missing storage_key
insert into transf.xtt_validation_errors
select
    'storage_key' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null storage_key' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_key is null
;

-- Check for missing storage_url
insert into transf.xtt_validation_errors
select
    'storage_url' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null storage_url' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_url is null
;

-- Check for invalid storage URLs
insert into transf.xtt_validation_errors
select
    'storage_url_format' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid storage_url format' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_url is not null
    and storage_url !~ '^https?://'
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and updated_by is null
;

-- Check for valid file types
insert into transf.xtt_validation_errors
select
    'valid_file_type' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid file type: ' || type as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and type is not null
    and type not in ('IMAGE', 'PDF', 'UNCLASSIFIED')
;

-- Check for valid status values
insert into transf.xtt_validation_errors
select
    'valid_status' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid status: ' || status as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and status is not null
    and status not in ('ACTIVE', 'INACTIVE', 'DELETED')
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.file
)
select
    'id_uniqueness' as validation_name,
    'file' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;
