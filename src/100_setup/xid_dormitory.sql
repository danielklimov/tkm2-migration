-- Used to generate dormitory ids
drop sequence if exists transf.dormitory_seq;
create sequence transf.dormitory_seq increment by 1 start with 1;
--
drop table if exists transf.xid_dormitory;
create table transf.xid_dormitory as
select
    -- Note: no uuid - source id is autoincr integer, but still
    -- we are generating our own new ids.
    t.id as source_id,
    nextval('transf.dormitory_seq')::bigint as id
from
    source_data.up_establishment_dormitory_licenses t
;
