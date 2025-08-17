-- Used to generate address ids
drop sequence if exists transf.address_seq;
create sequence transf.address_seq increment by 1 start with 1;
--
drop table if exists transf.xid_address;
create table transf.xid_address as
select
    -- Note: no uuid - source id is autoincr integer, but still
    -- we are generating our own new ids.
    t.id as source_id,
    nextval('transf.address_seq')::bigint as id
from
    source_data.up_establishment_license_locations t
;
