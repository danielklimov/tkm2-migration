drop sequence if exists transf.sub_economic_activity_seq;
create sequence transf.sub_economic_activity_seq start with 1 increment by 1;

drop table if exists transf.xid_sub_economic_activity;
create table transf.xid_sub_economic_activity as
select
    sub_economic_activity_id::bigint as code,
    nextval('transf.sub_economic_activity_seq') as id
from (
         select distinct sub_economic_activity_id
         from source_data.up_establishment_establishments
         where sub_economic_activity_id is not null
     ) sub;
