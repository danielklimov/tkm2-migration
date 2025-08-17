drop sequence if exists transf.establishment_profile_seq;
create sequence transf.establishment_profile_seq start with 1 increment by 1;

drop table if exists transf.xid_establishment_profile;
create table transf.xid_establishment_profile as
select
    establishment_number as source_id,
    nextval('transf.establishment_profile_seq') as id
from (
         select distinct establishment_number
         from source_data.up_establishment_establishments
         where establishment_number is not null
         and status = 'active'
     ) e;