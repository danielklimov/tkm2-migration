drop sequence if exists transf.file_seq;
create sequence transf.file_seq increment by 1 start with 1;
--
drop table if exists transf.xid_file;
create table transf.xid_file as
select
    -- Note: source id is integer file id from file_meta_datas
    -- we are generating our own new ids.
    fmd.id as source_id,
    nextval('transf.file_seq')::bigint as id
from
    source_data.up_files_file_meta_datas fmd;