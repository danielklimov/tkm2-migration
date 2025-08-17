drop sequence if exists transf.visa_seq;
create sequence transf.visa_seq increment by 1 start with 1;

drop table if exists transf.xid_visa;
create table transf.xid_visa as
select
    v.uuid as source_id,
    nextval('transf.visa_seq')::bigint as id
from
    source_data.up_e_services_visa v;