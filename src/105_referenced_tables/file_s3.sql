drop table if exists transf.file_s3;
create table transf.file_s3 as
select
    x.id,
    concat(
        'up-establishment/',
    fmd.filename
    ) as source_file_path,
    concat(
            'istiqdam-api/',
            fmd.establishment_number,
            '/',
            case
                when fmd.mime_type in ('image/jpeg', 'image/jpg', 'image/png') then 'IMAGE'
                when fmd.mime_type = 'application/pdf' then 'PDF'
                else 'UNCLASSIFIED'
                end,
            '/',
            to_char(fmd.created_at, 'YYYY-MM-DD"T"HH24:MI:SS.US'),
            '/',
            fmd.original_filename
    ) as target_file_path
from
    source_data.up_files_file_meta_datas fmd
        join transf.xid_file x on fmd.id = x.source_id
where fmd.id in (
    select dl.contract_file_id from source_data.up_establishment_dormitory_licenses dl where dl.contract_file_id is not null
    union
    select dl.license_file_id from source_data.up_establishment_dormitory_licenses dl where dl.license_file_id is not null
);