-- OCCUPATION LOOKUP
drop table if exists transf.occupation_lookup;
create table transf.occupation_lookup as
select
    v.uuid,
    array[
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-BOTH-{"genders": ["MALE", "FEMALE"]}')::uuid,
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-BOTH-{"genders": ["' || vp.gender_name || '"]}')::uuid,
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-DOMESTIC-{"genders": ["MALE", "FEMALE"]}')::uuid,
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-DOMESTIC-{"genders": ["' || vp.gender_name || '"]}')::uuid,
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-BOTH')::uuid,
        md5('visa_lookups-' || v.job_code || '-OCCUPATION-PROFESSIONAL')::uuid
        ] as occ_ids
from source_data.up_e_services_visa v
         join source_data.up_e_services_visa_projection vp on v.uuid = vp.uuid
         join source_data.up_e_services_visa_request_projection vpr on v.visa_request_uuid = vpr.uuid;

-- NATIONALITY LOOKUP
drop table if exists transf.nationality_lookup;
create table transf.nationality_lookup as
select
    v.uuid,
    array[
        md5('visa_lookups-' || v.nationality_code || '-NATIONALITY-BOTH')::uuid,
        md5('visa_lookups-' || v.nationality_code || '-NATIONALITY-DOMESTIC')::uuid,
        md5('visa_lookups-' || v.nationality_code || '-NATIONALITY-PROFESSIONAL')::uuid
        ] as nat_ids
from source_data.up_e_services_visa v;

-- ORIGIN LOOKUP
drop table if exists transf.origin_lookup;
create table transf.origin_lookup as
select
    v.uuid,
    array[
        md5('visa_lookups-' || v.origin_code || '-ORIGIN-BOTH')::uuid,
        md5('visa_lookups-' || v.origin_code || '-ORIGIN-DOMESTIC')::uuid,
        md5('visa_lookups-' || v.origin_code || '-ORIGIN-PROFESSIONAL')::uuid
        ] as origin_ids
from source_data.up_e_services_visa v;

-- RELIGION LOOKUP
drop table if exists transf.religion_lookup;
create table transf.religion_lookup as
select
    v.uuid,
    md5('visa_lookups-' || v.religion || '-RELIGION-BOTH')::uuid as rel_id
from source_data.up_e_services_visa v;

drop table if exists transf.visa;
create table transf.visa as select
    xv.id,
    v.border_number,
    vp.status,
    vp.gender_name as gender,
    occ_lkp.id as occupation,
    nat_lkp.id as nationality,
    origin_lkp.id as origin_city,
    rel_lkp.id as religion,
    xvr.id as visa_request_id,
    r.created_at,
    r.created_at as updated_at,
    r.company_number as created_by,
    r.company_number as updated_by,
    0 as version,
    r.company_number as establishment_id
from source_data.up_e_services_visa v
         join transf.xid_visa xv on v.uuid = xv.source_id
         join source_data.up_e_services_visa_request r on v.visa_request_uuid = r.uuid
         join transf.xid_visa_request xvr on v.visa_request_uuid = xvr.source_id
         join transf.xid_entity xe on xe.establishment_number = r.company_number
         left join source_data.up_e_services_visa_projection vp on v.uuid = vp.uuid
         left join source_data.up_e_services_visa_request_projection vpr on v.visa_request_uuid = vpr.uuid

-- OCCUPATION
         left join (
    select distinct on (lk.uuid) lk.uuid,
                                 vl.id

    from transf.occupation_lookup lk
             join transf.visa_lookups vl on
        vl.id
            = ANY(lk.occ_ids)
    order by lk.uuid,
             vl.id

) occ_lkp on occ_lkp.uuid = v.uuid

-- NATIONALITY
         left join (
    select distinct on (lk.uuid) lk.uuid,
                                 vl.id

    from transf.nationality_lookup lk
             join transf.visa_lookups vl on
        vl.id
            = ANY(lk.nat_ids)
    order by lk.uuid,
             vl.id

) nat_lkp on nat_lkp.uuid = v.uuid

-- ORIGIN
         left join (
    select distinct on (lk.uuid) lk.uuid,
                                 vl.id

    from transf.origin_lookup lk
             join transf.visa_lookups vl on
        vl.id
            = ANY(lk.origin_ids)
    order by lk.uuid,
             vl.id

) origin_lkp on origin_lkp.uuid = v.uuid

-- RELIGION
         left join transf.religion_lookup lk_rel on lk_rel.uuid = v.uuid
         left join transf.visa_lookups rel_lkp on rel_lkp.id = lk_rel.rel_id;

-- CLEANUP
drop table if exists transf.occupation_lookup;
drop table if exists transf.nationality_lookup;
drop table if exists transf.origin_lookup;
drop table if exists transf.religion_lookup; 