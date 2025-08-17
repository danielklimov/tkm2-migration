drop table if exists transf.xid_establishment_nitaqat;
create table transf.xid_establishment_nitaqat as
select
    color_id as source_id,
    row_number() over (order by color_id) as id
from (
         select distinct color_id
         from source_data.up_establishment_nitaqs
         where color_id is not null
     ) sub;