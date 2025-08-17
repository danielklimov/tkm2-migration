-- uniqueness of number field
insert into transf.xtt_validation_errors
with counts as (
select
  count(distinct number) unique_numbers,
  count(1) total_count
from
  transf.dormitory_license
where 1=1
)
select
  'number_uniqueness' as validation_name,
  'dormitory_license' as table_name,
  'none' as record_id,
  'Duplicate numbers count: ' || (total_count - unique_numbers)::varchar as error_description,
  current_timestamp as dtime_created
from
  counts
where 1=1
  and total_count > unique_numbers
;

-- uniqueness of file_id field
insert into transf.xtt_validation_errors
with file_id_counts as (
select
  count(distinct file_id) unique_file_ids,
  count(1) total_count
from
  transf.dormitory_license
where file_id is not null
)
select
  'file_id_uniqueness' as validation_name,
  'dormitory_license' as table_name,
  'none' as record_id,
  'Duplicate file_ids count: ' || (total_count - unique_file_ids)::varchar as error_description,
  current_timestamp as dtime_created
from
  file_id_counts
where 1=1
  and total_count > unique_file_ids
;
