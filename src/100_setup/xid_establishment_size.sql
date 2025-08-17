drop table if exists transf.xid_establishment_size;
create table transf.xid_establishment_size as
select
    size_id as source_id,
    row_number() over (order by size_id)::bigint as id
from (
         select distinct n.size_id
         from source_data.up_establishment_nitaqs n
         where n.size_id is not null
     ) sub;