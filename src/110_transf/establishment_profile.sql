drop sequence if exists transf.establishment_profile_seq;
create sequence transf.establishment_profile_seq start with 1 increment by 1;

drop table if exists transf.establishment_profile;

create table transf.establishment_profile as
select xid.id,
       e.tax_number,
       e.profile_establishment_email as email,
       e.profile_contact_number as contact_number,

       case
           when e.created_at is null then now()
           else e.created_at
           end as created_at,

       case
           when e.created_at is null then now()
           else e.created_at
           end as updated_at,

       e.establishment_number as created_by,
       e.establishment_number as updated_by,
       0 as version,
       xent.id as entity_id,
       null::bigint as address_id,
       null::bigint as billing_address_id,
       sz.id as establishment_size_id,
       nt.id as establishment_nitaqat_id,
       null::bigint as license_type_id
from source_data.up_establishment_establishments e
         join transf.xid_establishment_profile xid
              on e.establishment_number = xid.source_id
         left join source_data.up_establishment_nitaqs source_nitaqs
                   on e.id = source_nitaqs.establishment_id
         left join transf.xid_entity xent
                   on xent.establishment_number = e.establishment_number
         left join transf.xid_establishment_size sz
                   on sz.source_id = source_nitaqs.size_id
         left join transf.xid_establishment_nitaqat nt
                   on nt.source_id = source_nitaqs.color_id;
;
