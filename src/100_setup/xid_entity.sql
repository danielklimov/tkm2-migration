drop sequence if exists transf.entity_seq;
create sequence transf.entity_seq increment by 1 start with 1;

drop table if exists transf.xid_entity;
create table transf.xid_entity as
select e.id as source_id,
       e.establishment_number,
       nextval('transf.entity_seq')::bigint as id
from source_data.up_establishment_establishments e;
