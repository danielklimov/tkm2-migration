drop sequence if exists transf.quota_seq;
create sequence transf.quota_seq increment by 1 start with 1;
--
drop table if exists transf.xid_quota;
create table transf.xid_quota as
select
    t.uuid::varchar(80) as uuid,
        nextval('transf.quota_seq')::bigint as id
from (
         select uuid from source_data.up_e_services_mhrsd_quota
         union
         select uuid from source_data.up_e_services_initial_quota
     ) t;
