drop sequence if exists transf.visa_request_seq;
create sequence transf.visa_request_seq increment by 1 start with 1;

drop table if exists transf.xid_visa_request;
create table transf.xid_visa_request as
select
    r.uuid as source_id,
    nextval('transf.visa_request_seq')::bigint as id
from
    source_data.up_e_services_visa_request r;