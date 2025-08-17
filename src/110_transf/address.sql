drop table if exists transf.address;
create table transf.address as
select
    x.id,
    null as code,
    null as district,
    jsonb_build_object('en', l.google_city_en, 'ar', l.google_city_ar) as city,
    jsonb_build_object('en', l.google_neighborhood_en, 'ar', l.google_neighborhood_ar) as neighbourhood,
    jsonb_build_object('en', l.google_area_en, 'ar', l.google_area_ar) as area,
    l.latitude,
    l.longitude,
    d.created_at::timestamp without time zone as created_at,
    -- No mapping. Default to created_at.
    d.created_at::timestamp without time zone as updated_at,
    d.establishment_number as created_by,
    d.establishment_number as updated_by,
    0 as version,
    null as street,
    null as building,
    null as postal_code,
    null as secondary,
    null::bigint as national_address_id,
    null::bigint as external_address_id
from
    source_data.up_establishment_license_locations l
        join source_data.up_establishment_dormitory_licenses d on d.id = l.dormitory_license_id
        join transf.xid_address x on l.id = x.source_id
;
