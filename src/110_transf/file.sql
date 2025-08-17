drop table if exists transf.file;
create table transf.file as
select
    x.id,
    xent.establishment_number as establishment_id,
    gen_random_uuid() as upload_id,
    fmd.original_filename as name,

    case
        when fmd.mime_type in ('image/jpeg', 'image/jpg', 'image/png') then 'IMAGE'
        when fmd.mime_type = 'application/pdf' then 'PDF'
        else 'UNCLASSIFIED'
        end as type,
    1 as size,
    'ACTIVE' as status,
    s3.target_file_path as storage_key,
    'https://axyoc73bayij.compat.objectstorage.me-jeddah-1.oraclecloud.com' as storage_url,

    fmd.created_at,
    fmd.updated_at,
    fmd.establishment_number as created_by,
    fmd.establishment_number as updated_by,
    0 as version
from
    source_data.up_files_file_meta_datas fmd
    join transf.xid_file x on
        fmd.id = x.source_id
    join transf.xid_entity xent on
        xent.establishment_number = fmd.establishment_number
    join transf.file_s3 s3 on
        x.id = s3.id
where fmd.id in (
    select dl.contract_file_id from source_data.up_establishment_dormitory_licenses dl where dl.contract_file_id is not null
    union
    select dl.license_file_id from source_data.up_establishment_dormitory_licenses dl where dl.license_file_id is not null
);
