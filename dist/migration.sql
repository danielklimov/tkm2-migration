-- Final migration script.
-- This script is generated automatically from the scripts in ../src directory
-- and it's subdirectories.
-- Generated on 2025-08-12T09:00:56.177711+00:00.


-------------------------------------
-- Phase: 100_setup
-------------------------------------

-- File: xid_address.sql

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

-- File: xid_dormitory.sql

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

-- File: xid_dormitory_license.sql

-- Used to generate address ids
drop sequence if exists transf.dormitory_license_seq;
create sequence transf.dormitory_license_seq increment by 1 start with 1;
--
drop table if exists transf.xid_dormitory_license;
create table transf.xid_dormitory_license as
select
    -- Note: no uuid - source id is autoincr integer, but still
    -- we are generating our own new ids.
    t.id as source_id,
    nextval('transf.dormitory_license_seq')::bigint as id
from
    source_data.up_establishment_dormitory_licenses t
;

-- File: xid_entity.sql

drop sequence if exists transf.entity_seq;
create sequence transf.entity_seq increment by 1 start with 1;

drop table if exists transf.xid_entity;
create table transf.xid_entity as
select e.id as source_id,
       e.establishment_number,
       nextval('transf.entity_seq')::bigint as id
from source_data.up_establishment_establishments e;

-- File: xid_establishment_nitaqat.sql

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
-- File: xid_establishment_profile.sql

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
-- File: xid_establishment_size.sql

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
-- File: xid_file.sql

drop sequence if exists transf.file_seq;
create sequence transf.file_seq increment by 1 start with 1;
--
drop table if exists transf.xid_file;
create table transf.xid_file as
select
    -- Note: source id is integer file id from file_meta_datas
    -- we are generating our own new ids.
    fmd.id as source_id,
    nextval('transf.file_seq')::bigint as id
from
    source_data.up_files_file_meta_datas fmd;
-- File: xid_quota.sql

drop sequence if exists transf.quota_seq;
create sequence transf.quota_seq increment by 1 start with 1;
--
drop table if exists transf.xid_quota;
create table transf.xid_quota as
select
    t.uuid::varchar(80) as uuid,
        nextval('transf.quota_seq')::bigint as id
from (
         select uuid from source_data.up_e_services_mhrsd_quota
         union
         select uuid from source_data.up_e_services_initial_quota
     ) t;

-- File: xid_sub_economic_activity.sql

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

-- File: xid_visa.sql

drop sequence if exists transf.visa_seq;
create sequence transf.visa_seq increment by 1 start with 1;

drop table if exists transf.xid_visa;
create table transf.xid_visa as
select
    v.uuid as source_id,
    nextval('transf.visa_seq')::bigint as id
from
    source_data.up_e_services_visa v;
-- File: xid_visa_request.sql

drop sequence if exists transf.visa_request_seq;
create sequence transf.visa_request_seq increment by 1 start with 1;

drop table if exists transf.xid_visa_request;
create table transf.xid_visa_request as
select
    r.uuid as source_id,
    nextval('transf.visa_request_seq')::bigint as id
from
    source_data.up_e_services_visa_request r;
-------------------------------------
-- Phase: 105_referenced_tables
-------------------------------------

-- File: establishment_nitaqat.sql

drop table if exists transf.establishment_nitaqat;

create table transf.establishment_nitaqat as
select
    xid.id,
    jsonb_build_object(
            'ar', n.nitaqat_color,
            'en',
            case trim(n.nitaqat_color)
                when 'مستبعد' then 'EXCLUDED'
                when 'احمر صغير (فئة أ)' then 'LITTLE_RED'
                when 'احمر' then 'RED'
                when 'اخضر صغير (فئة أ)' then 'LITTLE_GREEN'
                when 'اخضر منخفض' then 'LOW_GREEN'
                when 'اخضر متوسط' then 'MEDIUM_GREEN'
                when 'اخضر مرتفع' then 'HIGH_GREEN'
                when 'بلاتيني' then 'PLATINUM'
                else 'MIGRATION ERROR'
                end
    )::jsonb as name,
    n.color_id::bigint as code,
    now() as created_at,
    now() as updated_at,
    'SYSTEM' as created_by,
    'SYSTEM' as updated_by,
    0 as version
from (
         select distinct on (color_id) *
         from source_data.up_establishment_nitaqs
         where nitaqat_color is not null and color_id is not null
         order by color_id, created_at
     ) n
         join transf.xid_establishment_nitaqat xid
              on n.color_id = xid.source_id;

-- File: establishment_size.sql

drop table if exists transf.establishment_size;
create table transf.establishment_size as
select distinct on (n.size_id)
    xid.id,
    jsonb_build_object(
                          'ar', n.size_name,
                          'en', case n.size_name
                          when 'صغيرة (فئة أ)' then 'Small-1'
                          when 'صغيرة (فئة ب)' then 'Small-2'
                          when 'متوسطة (فئة أ)' then 'Medium-1'
                          when 'متوسطة (فئة ب)' then 'Medium-2'
                          when 'متوسطة (فئة ج)' then 'Medium-3'
                          when 'كبيرة'         then 'Large'
                          when 'عملاقة'        then 'Very Large'
                          else 'MIGRATION ERROR'
                          end
                      )::jsonb as name,
    n.size_id::bigint as code,
    now() as created_at,
    now() as updated_at,
    'SYSTEM' as created_by,
    'SYSTEM' as updated_by,
    0 as version

    from source_data.up_establishment_nitaqs n
    join transf.xid_establishment_size xid on n.size_id = xid.source_id
    where n.size_id is not null
    order by n.size_id, n.size_name;
-- File: file_s3.sql

drop table if exists transf.file_s3;
create table transf.file_s3 as
select
    x.id,
    concat(
        'up-establishment/',
    fmd.filename
    ) as source_file_path,
    concat(
            'istiqdam-api/',
            fmd.establishment_number,
            '/',
            case
                when fmd.mime_type in ('image/jpeg', 'image/jpg', 'image/png') then 'IMAGE'
                when fmd.mime_type = 'application/pdf' then 'PDF'
                else 'UNCLASSIFIED'
                end,
            '/',
            to_char(fmd.created_at, 'YYYY-MM-DD"T"HH24:MI:SS.US'),
            '/',
            fmd.original_filename
    ) as target_file_path
from
    source_data.up_files_file_meta_datas fmd
        join transf.xid_file x on fmd.id = x.source_id
where fmd.id in (
    select dl.contract_file_id from source_data.up_establishment_dormitory_licenses dl where dl.contract_file_id is not null
    union
    select dl.license_file_id from source_data.up_establishment_dormitory_licenses dl where dl.license_file_id is not null
);
-- File: visa_lookups.sql

-- target table
-- id: uuid
-- name: varchar(255)
-- code: varchar(255)
-- type: varchar(50) - NATIONALITY, OCCUPATION, ORIGIN, RELIGION
-- branch: varchar(50)
-- created_at: timestamptz
-- updated_at: timestamptz
-- data: jsonb
-- is_soft_deleted: boolean -- this will be new column needed to store historical entries

DROP TABLE IF EXISTS transf.tmp_visa_lookups;
CREATE TABLE transf.tmp_visa_lookups AS
-- Nationality Visa Lookup
-- We are dropping support for splitting it between genders. Currently we take first unique code and its name for both male and female
--   then for male, then for female
SELECT *
FROM (
         SELECT DISTINCT ON (t.code, branch)
             md5('visa_lookups-'
                     || t.code
                     || '-NATIONALITY-'
                 || CASE
                        WHEN t.branch = 'domestic' THEN 'DOMESTIC'
                        ELSE 'PROFESSIONAL'
                     END)::uuid AS id, -- md5('visa_lookups-4352-NATIONALITY-PROFESSIONAL')::uuid
             t.arabic_name AS name,
             t.code AS code,
             'NATIONALITY' AS type,

             CASE
                 WHEN t.branch = 'domestic' THEN 'DOMESTIC'
                 ELSE 'PROFESSIONAL'
                 END AS branch,

             CASE
                 WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
                 ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
                 END AS created_at,

             CASE
                 WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
                 ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
                 END AS updated_at,

             null::jsonb AS data,
             false AS is_soft_deleted
         FROM source_data.up_e_services_nationalities t
         ORDER BY t.code, branch, CASE
                              WHEN t.is_male = true AND t.is_female = true THEN 1 -- highest priority to have common name (for both genders)
                              WHEN t.is_male = true AND t.is_female = false THEN 2 -- then we choose male (if a record was split into 2 records for male and female to differenciate their names)
                              WHEN t.is_male = false AND t.is_female = true THEN 3 -- if there's nothing left that was not in 'male', then we select female version
                              ELSE 4
                          END
     ) AS nationality_lookup

UNION ALL

-- Occupation Visa Lookup
SELECT
    md5('visa_lookups-'
            || t.code
            || '-OCCUPATION-'
            || CASE
               WHEN t.branch = 'domestic' THEN 'DOMESTIC'
               ELSE 'PROFESSIONAL'
            END
            || CASE
                   WHEN t.branch = 'domestic' AND t.is_male = TRUE AND t.is_female = TRUE THEN '-{"genders": ["MALE", "FEMALE"]}'
                   WHEN t.branch = 'domestic' AND t.is_male = TRUE AND t.is_female = FALSE THEN '-{"genders": ["MALE"]}'
                   WHEN t.branch = 'domestic' AND t.is_male = FALSE AND t.is_female = TRUE THEN '-{"genders": ["FEMALE"]}'
                ELSE ''
            END)::uuid AS id, -- visa_lookups-655-OCCUPATION-DOMESTIC-{"genders": ["MALE", "FEMALE"]}
    t.arabic_name AS name,
    t.code AS code,
    'OCCUPATION' AS type,
    CASE
        WHEN t.branch = 'domestic' THEN 'DOMESTIC'
        ELSE 'PROFESSIONAL'
        END AS branch,

    CASE
        WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
        ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
        END AS created_at,

    CASE
        WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
        ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
        END AS updated_at,

    CASE
        WHEN t.branch = 'domestic' AND t.is_male = TRUE AND t.is_female = TRUE THEN '{"genders": ["MALE", "FEMALE"]}'::jsonb
        WHEN t.branch = 'domestic' AND t.is_male = TRUE AND t.is_female = FALSE THEN '{"genders": ["MALE"]}'::jsonb
        WHEN t.branch = 'domestic' AND t.is_male = FALSE AND t.is_female = TRUE THEN '{"genders": ["FEMALE"]}'::jsonb
        END AS data,
    false AS is_soft_deleted

FROM source_data.up_e_services_occupations t

UNION ALL

-- Origin Visa Lookup
SELECT
    md5('visa_lookups-'
            || t.code
            || '-ORIGIN-'
        || CASE
               WHEN t.branch = 'domestic' THEN 'DOMESTIC'
               ELSE 'PROFESSIONAL'
            END)::uuid AS id, -- visa_lookups-3213-ORIGIN-PROFESSIONAL
    t.arabic_name AS name,
    t.code AS code,
    'ORIGIN' AS type,
    CASE
        WHEN t.branch = 'domestic' THEN 'DOMESTIC'
        ELSE 'PROFESSIONAL'
        END AS branch,

    CASE
        WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
        ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
        END AS created_at,

    CASE
        WHEN t.updated_at IS NULL THEN (now() AT TIME ZONE 'UTC')::timestamptz
        ELSE t.updated_at::timestamp AT TIME ZONE 'Asia/Riyadh' AT TIME ZONE 'UTC'
        END AS updated_at,

    null as data,
    false AS is_soft_deleted

FROM source_data.up_e_services_origins t;


-- Religion Visa Lookup
INSERT INTO transf.tmp_visa_lookups(id, name, code, type, branch, created_at, updated_at, data, is_soft_deleted)
VALUES 
    (md5('visa_lookups-0-RELIGION-BOTH')::uuid, 'أخرى', 0, 'RELIGION', 'BOTH', now(), now(), null, true), -- OTHER
    (md5('visa_lookups-1-RELIGION-BOTH')::uuid, 'مسلم', 1, 'RELIGION', 'BOTH', now(), now(), null, false), -- MUSLIM
    (md5('visa_lookups-2-RELIGION-BOTH')::uuid, 'مسيحي', 2, 'RELIGION', 'BOTH', now(), now(), null, false), -- CHRISTIAN
    (md5('visa_lookups-3-RELIGION-BOTH')::uuid, 'مفتوحة', 3, 'RELIGION', 'BOTH', now(), now(), null, false), -- OPEN
    (md5('visa_lookups-4-RELIGION-BOTH')::uuid, 'هندوسي', 4, 'RELIGION', 'BOTH', now(), now(), null, false), -- HINDU
    (md5('visa_lookups-6-RELIGION-BOTH')::uuid, 'بوذي', 6, 'RELIGION', 'BOTH', now(), now(), null, false), -- BUDDHIST
    (md5('visa_lookups-7-RELIGION-BOTH')::uuid, 'اليهودية', 7, 'RELIGION', 'BOTH', now(), now(), null, true), -- JUDAISM (stage only)
    (md5('visa_lookups-8-RELIGION-BOTH')::uuid, 'زرادشتي',8, 'RELIGION', 'BOTH', now(), now(), null, false), -- ZOROASTRIANISM
    (md5('visa_lookups-9-RELIGION-BOTH')::uuid, 'شيوعي',9, 'RELIGION', 'BOTH', now(), now(), null, false), -- COMMUNISM
    (md5('visa_lookups-10-RELIGION-BOTH')::uuid, 'سيخي',10, 'RELIGION', 'BOTH', now(), now(), null, false), -- SIKH
    (md5('visa_lookups-11-RELIGION-BOTH')::uuid, 'بدون ديانة',11, 'RELIGION', 'BOTH', now(), now(), null, false); -- WITHOUT_RELIGION
    

-- Professional Occupations without duplicates (if already exists in Visa Lookups)
INSERT INTO transf.tmp_visa_lookups (id, name, code, type, branch, created_at, updated_at, data, is_soft_deleted)
SELECT DISTINCT ON (v.job_code, branch)
    md5('visa_lookups-' || v.job_code || '-OCCUPATION-PROFESSIONAL')::uuid AS id,
    vp.job_name_arabic AS name,
    v.job_code AS code,

    'OCCUPATION' AS type,
    'PROFESSIONAL' AS branch,
    (now() AT TIME ZONE 'UTC')::timestamptz AS created_at,
    (now() AT TIME ZONE 'UTC')::timestamptz AS updated_at,

    null AS data,
    true AS is_soft_deleted

FROM source_data.up_e_services_visa v -- code
        JOIN source_data.up_e_services_visa_projection vp ON v.uuid = vp.uuid -- arabic name
        JOIN source_data.up_e_services_visa_request_projection vrp ON v.visa_request_uuid = vrp.uuid -- reason (domestic / professional)
         LEFT JOIN transf.tmp_visa_lookups vl ON v.job_code = vl.code AND vl.type = 'OCCUPATION' AND vl.branch = 'PROFESSIONAL'
WHERE vrp.visa_reason != 'DOMESTIC_WORKERS' -- everything that isn't domestic should be professional
  AND vl.code IS NULL -- exclude existing codes based on the LEFT JOIN
ORDER BY v.job_code, branch, vrp.created_at DESC; -- sort by visa request projection's created_at to select the newest name for the latest used visa lookup

-- Domestic Occupations without duplicates (if already exists in Visa Lookups)
INSERT INTO transf.tmp_visa_lookups (id, name, code, type, branch, created_at, updated_at, data, is_soft_deleted)
SELECT DISTINCT ON (v.job_code, vp.gender_name, branch)
    md5('visa_lookups-'
            || v.job_code
            || '-OCCUPATION-DOMESTIC-'
        || CASE
               WHEN v.gender = '1' THEN '{"genders": ["MALE"]}'
               WHEN v.gender = '2' THEN '{"genders": ["FEMALE"]}'
            END)::uuid AS id,
    vp.job_name_arabic AS name,
    v.job_code AS code,

    'OCCUPATION' AS type,
    'DOMESTIC' AS branch,
    (now() AT TIME ZONE 'UTC')::timestamptz AS created_at,
    (now() AT TIME ZONE 'UTC')::timestamptz AS updated_at,

    CASE
        WHEN v.gender = '1' THEN '{"genders": ["MALE"]}'::jsonb
        WHEN v.gender = '2' THEN '{"genders": ["FEMALE"]}'::jsonb
        END AS data,
    true AS is_soft_deleted

FROM source_data.up_e_services_visa v
         JOIN source_data.up_e_services_visa_projection vp ON v.uuid = vp.uuid
         JOIN source_data.up_e_services_visa_request_projection vrp ON v.visa_request_uuid = vrp.uuid
         LEFT JOIN transf.tmp_visa_lookups vl ON v.job_code = vl.code 
                                                 AND vl.type = 'OCCUPATION' 
                                                 AND vl.branch = 'DOMESTIC'
                                                 AND ((v.gender = '1' AND vl.data -> 'genders' @> '["MALE"]'::jsonb)
                                                        OR (v.gender = '2' AND vl.data -> 'genders' @> '["FEMALE"]'::jsonb))
WHERE vrp.visa_reason = 'DOMESTIC_WORKERS'
  AND vl.code IS NULL -- exclude existing codes
ORDER BY v.job_code, vp.gender_name, branch, vrp.created_at DESC; -- sort by visa request projection's created_at to select the newest name for the latest used visa lookup


-- Unique Nationality without duplicates (if already exists in Visa Lookups)
INSERT INTO transf.tmp_visa_lookups (id, name, code, type, branch, created_at, updated_at, data, is_soft_deleted)
SELECT DISTINCT ON (v.nationality_code, branch)
    md5('visa_lookups-'
            || v.nationality_code
            || '-NATIONALITY-'
        || CASE
               WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
               ELSE 'PROFESSIONAL'
            END)::uuid AS id,
    vp.nationality_name_arabic AS name,
    v.nationality_code AS code,

    'NATIONALITY' AS type,
    CASE
        WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
        ELSE 'PROFESSIONAL'
        END AS branch,
    (now() AT TIME ZONE 'UTC')::timestamptz AS created_at,
    (now() AT TIME ZONE 'UTC')::timestamptz AS updated_at,
    null AS data,
    true AS is_soft_deleted

FROM source_data.up_e_services_visa v
         JOIN source_data.up_e_services_visa_projection vp ON v.uuid = vp.uuid
         JOIN source_data.up_e_services_visa_request_projection vrp ON v.visa_request_uuid = vrp.uuid
         LEFT JOIN transf.tmp_visa_lookups vl ON v.nationality_code = vl.code AND vl.type = 'NATIONALITY' AND vl.branch = CASE
                                                                                                                              WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
                                                                                                                              ELSE 'PROFESSIONAL' 
                                                                                                                          END -- excludes existing codes
WHERE vl.code IS NULL -- excludes existing codes based on the LEFT JOIN
ORDER BY v.nationality_code, branch, vrp.created_at DESC; -- sort by visa request projection's created_at to select the newest name for the latest used visa lookup

-- Unique Origin without duplicates (if already exists in Visa Lookups)
INSERT INTO transf.tmp_visa_lookups (id, name, code, type, branch, created_at, updated_at, data, is_soft_deleted)
SELECT DISTINCT ON (v.origin_code, branch) -- by branch because can be BOTH
    md5('visa_lookups-'
    || v.origin_code
    || '-ORIGIN-'
    || CASE
         WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
         ELSE 'PROFESSIONAL'
       END)::uuid AS id,
    vp.origin_name_arabic AS name,
    v.origin_code AS code,

    'ORIGIN' AS type,
    CASE
        WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
        ELSE 'PROFESSIONAL'
    END AS branch,
    (now() AT TIME ZONE 'UTC')::timestamptz AS created_at,
    (now() AT TIME ZONE 'UTC')::timestamptz AS updated_at,
    null AS data,
    true AS is_soft_deleted

FROM source_data.up_e_services_visa v
         JOIN source_data.up_e_services_visa_projection vp ON v.uuid = vp.uuid
         JOIN source_data.up_e_services_visa_request_projection vrp ON v.visa_request_uuid = vrp.uuid
         LEFT JOIN transf.tmp_visa_lookups vl ON vl.type = 'ORIGIN' AND v.origin_code = vl.code AND vl.branch = CASE
                                                                                                                    WHEN vrp.visa_reason = 'DOMESTIC_WORKERS' THEN 'DOMESTIC'
                                                                                                                    ELSE 'PROFESSIONAL'
                                                                                                                END -- excludes existing codes
WHERE vl.code IS NULL -- excludes existing codes based on the LEFT join
ORDER BY v.origin_code, branch, vrp.created_at DESC; -- sort by visa request projection' created_at to select the newest name for the latest used visa lookup

-- Merging branches and cleaning up stale rows:

-- copy previous table to process data for a final table
DROP TABLE IF EXISTS transf.visa_lookups;
CREATE TABLE IF NOT EXISTS transf.visa_lookups AS
    TABLE transf.tmp_visa_lookups;
-- update visa lookups for branches
-- Step 1: Update the most recent of duplicated (DOMESTIC/PROFESSIONAL/BOTH) entries to BOTH
WITH duplicated_branches AS (
    SELECT code, name, type
    FROM transf.visa_lookups
    WHERE is_soft_deleted = false
    GROUP BY code, name, type
    HAVING COUNT(DISTINCT branch) >= 2
),
     candidates AS (
         SELECT v.*,
                ROW_NUMBER() OVER (
                    PARTITION BY code, name, type
                    ORDER BY id DESC
                    ) AS rn
         FROM transf.visa_lookups v
                  JOIN duplicated_branches db USING (code, name, type)
         WHERE is_soft_deleted = false
     )
UPDATE transf.visa_lookups v
SET branch = 'BOTH'
FROM candidates c
WHERE v.id = c.id AND c.rn = 1
  AND v.is_soft_deleted = false;

-- Step 2: Delete the other (older) duplicate entries
WITH ranked_duplicates AS (
    SELECT v.id,
           v.branch,
           ROW_NUMBER() OVER (
               PARTITION BY code, name, type
               ORDER BY id DESC
               ) AS rn
    FROM transf.visa_lookups v
    WHERE v.is_soft_deleted = false
),
     candidates_to_delete AS (
         SELECT id
         FROM ranked_duplicates
         WHERE rn > 1
     )
DELETE FROM transf.visa_lookups v
    USING candidates_to_delete d
WHERE v.id = d.id
  AND v.is_soft_deleted = false;

UPDATE transf.visa_lookups
SET id = md5('visa_lookups-' || code || '-' || type || '-' || branch
    || CASE
           WHEN data is not null THEN '-' || data::varchar
           ELSE ''
                 END)::uuid;

ALTER TABLE transf.visa_lookups
    ADD CONSTRAINT visa_lookups_pk
        PRIMARY KEY (id);
-------------------------------------
-- Phase: 110_transf
-------------------------------------

-- File: address.sql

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

-- File: dormitory.sql

drop table if exists transf.dormitory;
create table transf.dormitory as
select
    xdorm.id as id,
    case t.community_type
        when 'males' then 'MALE'
        when 'females' then 'FEMALE'
        when 'male_females' then 'BOTH'
        else null
        end as type,
    t.capacity,
    t.supervisor_name,
    t.supervisor_contact_number,
    t.contract_company_name,
    xfile.id as contract_file_id,
    xlic.id as license_id,
    xaddr.id as address_id,
    t.created_at,
    t.updated_at,
    t.establishment_number as created_by,
    t.establishment_number as updated_by,
    0 as version,
    t.establishment_number as establishment_id
from
    source_data.up_establishment_dormitory_licenses t
    join transf.xid_dormitory_license xlic on
        t.id = xlic.source_id
    join transf.xid_dormitory xdorm on
        t.id = xdorm.source_id
    join transf.xid_entity xe on
        t.establishment_number = xe.establishment_number
    left join source_data.up_establishment_license_locations loc on
        t.id = loc.dormitory_license_id
    left join transf.xid_address xaddr on
        loc.id = xaddr.source_id
    left join transf.xid_file xfile on
        t.contract_file_id = xfile.source_id
    -- DK: see IST-3662 - eliminate dormitory_licenses that
    -- do not have valid license_file_id
    join transf.xid_file xfile2 on
        t.license_file_id = xfile2.source_id
;

-- File: dormitory_license.sql

drop table if exists transf.dormitory_license;
create table transf.dormitory_license as
-- Generation of dormitory license numbers.
-- 1. generate as many unique random numbers between 1 and 10^8
--    as there are rows in dormitory_licenses table.
with license_numbers_pool as (
select distinct
    floor(random() * 100000000)::int as rnd,
    -- row_number will be used for join
    row_number() over () as rn
from
    generate_series(1, (select count(1) from source_data.up_establishment_dormitory_licenses)) 
)
-- 2. row_number for each source record
, dorm_license_rownumbers as (
select
    row_number() over () as rn,
    id
from
    source_data.up_establishment_dormitory_licenses
)
-- Main query
select
    x.id,
    lpad(lnp.rnd::varchar, 8, '0') as number,
    xfile.id as file_id,
    case t.status
        when 'active' then 'VALID'
        else 'EXPIRED'
    end as status,
    t.license_start_date as issue_at,
    t.license_end_date as expiry_at,
    t.created_at as created_at,
    t.updated_at as updated_at,
    t.establishment_number as created_by,
    t.establishment_number as updated_by,
    0 as version
from
    source_data.up_establishment_dormitory_licenses t
    -- generated PKs
    join transf.xid_dormitory_license x on
        t.id = x.source_id
    -- row numbers
    join dorm_license_rownumbers lrn on
        t.id = lrn.id
    -- random series
    join license_numbers_pool lnp on
        lrn.rn = lnp.rn
    -- file id mapping
    join transf.xid_file xfile on
        t.license_file_id = xfile.source_id
where 1=1
;

-- File: entity.sql

drop table if exists transf.entity;
create table transf.entity as
select
    x.id,
    e.establishment_number as number,
    case
        when e.establishment_name_ar is null then 'default establishment name'
        else e.establishment_name_ar
        end as name,
    'ESTABLISHMENT' as type,

    case
        when e.establishment_status_id = '1' then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    e.seven_hundred_number,
    e.unified_national_number,
    e.unified_number_id,
    case
        when e.cr_number ~ '^[0-9]+$' then cast(e.cr_number as bigint)
        else null
        end as cr_number,

    case
        when e.cr_status_code = '1' then 'ACTIVE'
        else 'INACTIVE'
        end as cr_status,

    case
        when e.created_at is null then now()
        else e.created_at
        end as created_at,

    --  No mapping. Default to created_at.
    e.created_at as updated_at,

    e.establishment_number as created_by,
    e.establishment_number as updated_by,
    0 as version,
    xsea.id as sub_economic_activity_id
from
    source_data.up_establishment_establishments e
        join transf.xid_entity x on e.id = x.source_id
        join transf.xid_sub_economic_activity xsea on xsea.code = e.sub_economic_activity_id::bigint
where
    e.status = 'active'
;

-- File: establishment_profile.sql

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

-- File: file.sql

drop table if exists transf.file;
create table transf.file as
select
    x.id,
    xent.establishment_number as establishment_id,
    gen_random_uuid() as upload_id,
    fmd.original_filename as name,

    case
        when fmd.mime_type in ('image/jpeg', 'image/jpg', 'image/png') then 'IMAGE'
        when fmd.mime_type = 'application/pdf' then 'PDF'
        else 'UNCLASSIFIED'
        end as type,
    1 as size,
    'ACTIVE' as status,
    s3.target_file_path as storage_key,
    'https://axyoc73bayij.compat.objectstorage.me-jeddah-1.oraclecloud.com' as storage_url,

    fmd.created_at,
    fmd.updated_at,
    fmd.establishment_number as created_by,
    fmd.establishment_number as updated_by,
    0 as version
from
    source_data.up_files_file_meta_datas fmd
    join transf.xid_file x on
        fmd.id = x.source_id
    join transf.xid_entity xent on
        xent.establishment_number = fmd.establishment_number
    join transf.file_s3 s3 on
        x.id = s3.id
where fmd.id in (
    select dl.contract_file_id from source_data.up_establishment_dormitory_licenses dl where dl.contract_file_id is not null
    union
    select dl.license_file_id from source_data.up_establishment_dormitory_licenses dl where dl.license_file_id is not null
);

-- File: quota.sql

drop table if exists transf.quota;
create table transf.quota as
select
    x.id,
    q.value,
    'MHRSD' as type,

    case
        when q.expiration_date < now() then 'EXPIRED'
        when q.expiration_date >= now() and q.value > 0 then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    q.expiration_date as expires_at,

    case
        when q.created_at is null then now()
        else q.created_at
        end as created_at,

    q.created_at as updated_at,

    q.company_identity as created_by,
    q.company_identity as updated_by,

    0 as version,
    0 as reserved_value,

    q.company_identity as establishment_id
from source_data.up_e_services_mhrsd_quota q
    join transf.xid_quota x on q.uuid::varchar(80) = x.uuid
    join transf.xid_entity xe on xe.establishment_number = q.company_identity;


insert into transf.quota (
    id, value, type, status, expires_at, created_at, updated_at, created_by, updated_by, version, reserved_value, establishment_id
)
select
    x.id,
    q.value,
    'INITIAL' as type,

    case
        when q.expiration_date < now() then 'EXPIRED'
        when q.expiration_date >= now() and q.value > 0 then 'ACTIVE'
        else 'INACTIVE'
        end as status,

    q.expiration_date as expires_at,

    case
        when q.created_at is null then now()
        else q.created_at
        end as created_at,

    q.created_at as updated_at,

    q.company_identity as created_by,
    q.company_identity as updated_by,

    0 as version,
    0 as reserved_value,

    q.company_identity as establishment_id
from source_data.up_e_services_initial_quota q
     join transf.xid_quota x on q.uuid::varchar(80) = x.uuid
     join transf.xid_entity xe on xe.establishment_number = q.company_identity
;

-- File: sub_economic_activity.sql

drop table if exists transf.sub_economic_activity;
create table transf.sub_economic_activity as
select xid.id,
       jsonb_build_object(
               'ar', e.sub_economic_activity,
               'en', case xid.code::bigint when 781011 then 'Mediation in the recruitment of expatriate workers'
                      when 781012 then 'Mediation in the employment of Saudis'
                      when 782001 then 'Activities of temporary employment agencies for domestic labor services'
                      when 782002 then 'Activities of temporary employment agencies for expatriate labor services'
                      when 782003 then 'Activities of temporary employment agencies for Saudis'
                      else 'Untranslated'
                end
       )::jsonb as name,
       xid.code::bigint as code,
       now()    as created_at,
       now()    as updated_at,
       'SYSTEM' as created_by,
       'SYSTEM' as updated_by,
       0        as version
from (select distinct
      on (sub_economic_activity_id)
          sub_economic_activity_id::bigint,
          sub_economic_activity,
          created_at
      from source_data.up_establishment_establishments
      where sub_economic_activity_id is not null
        and sub_economic_activity is not null
      order by sub_economic_activity_id, created_at) e
         join transf.xid_sub_economic_activity xid
              on e.sub_economic_activity_id = xid.code;
;

-- File: visa.sql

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
-- File: visa_request.sql

drop table if exists transf.visa_request;
create table transf.visa_request as
select
    x.id,
    r.number,
    'CREATED' as status,
    (
        select count(*)
        from source_data.up_e_services_visa v
        where v.visa_request_uuid = r.uuid
    )::bigint as total,
    r.expires_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as expires_at,
    r.created_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as created_at,
    r.created_at::timestamp at time zone 'Asia/Riyadh' at time zone 'UTC' as updated_at,
    r.company_number as created_by,
    r.company_number as updated_by,
    0 as version,
    r.company_number as establishment_id
from
    source_data.up_e_services_visa_request r
        join transf.xid_visa_request x on r.uuid = x.source_id
        join transf.xid_entity xe on xe.establishment_number = r.company_number;

-------------------------------------
-- Phase: 810_validation
-------------------------------------

-- File: 010_validation_errors_table.sql

-- create a table to store validation results.
-- Prefix 'xtt' stands for 'eXtension - Technical Table'.
drop table if exists transf.xtt_validation_errors;
create table transf.xtt_validation_errors (
    validation_name varchar(100) not null,
    table_name varchar(100) not null,
    record_id varchar(100) not null,
    error_description text,
    dtime_created timestamp(0)
);
-- Primary key
create unique index ux_xtt_validation_errors on transf.xtt_validation_errors(
    validation_name, table_name, record_id
);

-- File: address.sql

-- Check for coordinate nulls (latitude and longitude)
insert into transf.xtt_validation_errors
select
    'coordinates' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null latitude or longitude' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (latitude is null or longitude is null)
;

-- Check for missing city information
insert into transf.xtt_validation_errors
select
    'city' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null city value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (city is null or city->>'en' is null or city->>'ar' is null)
;

-- Check for missing neighbourhood information
insert into transf.xtt_validation_errors
select
    'neighbourhood' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null neighbourhood value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (neighbourhood is null or neighbourhood->>'en' is null or neighbourhood->>'ar' is null)
;

-- Check for missing area information
insert into transf.xtt_validation_errors
select
    'area' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null area value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (area is null or area->>'en' is null or area->>'ar' is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and updated_by is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.address
where 1=1
    and (created_at is null or updated_at is null)
;

-- Validate coordinates are within reasonable ranges (latitude: -90 to 90, longitude: -180 to 180)
insert into transf.xtt_validation_errors
select
    'coordinate_range' as validation_name,
    'address' as table_name,
    id::varchar as record_id,
    'invalid coordinate range' as error_description,
    current_timestamp
from
    transf.address
where 1=1
  and latitude is not null
  and longitude is not null
  and latitude ~ '^-?[0-9]+\.?[0-9]*$'  -- Check if latitude is numeric
    and longitude ~ '^-?[0-9]+\.?[0-9]*$' -- Check if longitude is numeric
    and (
        latitude::numeric < -90 or latitude::numeric > 90 or
        longitude::numeric < -180 or longitude::numeric > 180
    )
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.address
)
select
    'id_uniqueness' as validation_name,
    'address' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;
-- File: dormitory.sql

-- community_type - null values
insert into transf.xtt_validation_errors
select
    'community_type' as validation_name,
    'dormitory' as table_name,
    id::varchar as record_id,
    'null value' as error_description,
    current_timestamp
from
    transf.dormitory
where 1=1
    and type is null
;

-- license_id - existence of primary key record
insert into transf.xtt_validation_errors
select
    'license_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and license_id not in (
        select id from transf.dormitory_license
    )
;

-- valid establishment_id
insert into transf.xtt_validation_errors
select
    'establishment_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and establishment_id not in (
        select number from transf.entity
    )
;

-- valid address_id
insert into transf.xtt_validation_errors
select
    'address_id',
    'dormitory',
    id::varchar as record_id,
    'primary key is missing',
    current_timestamp
from
    transf.dormitory
where 1=1
    and address_id not in (
        select id from transf.address
    )
;

-- uniqueness of contract_file_id
insert into transf.xtt_validation_errors
with contract_file_id_counts as (
    select
        count(distinct contract_file_id) unique_contract_file_ids,
        count(1) total_count
    from
        transf.dormitory
    where contract_file_id is not null
)
select
    'contract_file_id_uniqueness' as validation_name,
    'dormitory' as table_name,
    'none' as record_id,
    'Duplicate contract_file_ids count: ' || (total_count - unique_contract_file_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    contract_file_id_counts
where 1=1
    and total_count > unique_contract_file_ids
;
-- File: dormitory_license.sql

-- uniqueness of number field
insert into transf.xtt_validation_errors
with counts as (
select
  count(distinct number) unique_numbers,
  count(1) total_count
from
  transf.dormitory_license
where 1=1
)
select
  'number_uniqueness' as validation_name,
  'dormitory_license' as table_name,
  'none' as record_id,
  'Duplicate numbers count: ' || (total_count - unique_numbers)::varchar as error_description,
  current_timestamp as dtime_created
from
  counts
where 1=1
  and total_count > unique_numbers
;

-- uniqueness of file_id field
insert into transf.xtt_validation_errors
with file_id_counts as (
select
  count(distinct file_id) unique_file_ids,
  count(1) total_count
from
  transf.dormitory_license
where file_id is not null
)
select
  'file_id_uniqueness' as validation_name,
  'dormitory_license' as table_name,
  'none' as record_id,
  'Duplicate file_ids count: ' || (total_count - unique_file_ids)::varchar as error_description,
  current_timestamp as dtime_created
from
  file_id_counts
where 1=1
  and total_count > unique_file_ids
;

-- File: entity.sql

-- Check for missing entity name
insert into transf.xtt_validation_errors
select
    'name' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null or default entity name' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and (name is null or name = 'default establishment name');

-- Check for entity number
insert into transf.xtt_validation_errors
select
    'number' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity number' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and number is null
;

-- Check for missing entity type
insert into transf.xtt_validation_errors
select
    'type' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity type' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and type is null
;

-- Check for missing entity status
insert into transf.xtt_validation_errors
select
    'status' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null entity status' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and status is null
;

-- Check for missing CR number
insert into transf.xtt_validation_errors
select
    'cr_number' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null CR number' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and cr_number is null
;

-- Check for missing CR status
insert into transf.xtt_validation_errors
select
    'cr_status' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null CR status' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and cr_status is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and updated_by is null
;

-- Check for missing sub_economic_activity_id
insert into transf.xtt_validation_errors
select
    'sub_economic_activity_id' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'null sub_economic_activity_id value' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and sub_economic_activity_id is null
;

-- Check for unified numbers consistency
insert into transf.xtt_validation_errors
select
    'unified_numbers' as validation_name,
    'entity' as table_name,
    id::varchar as record_id,
    'both unified numbers are null' as error_description,
    current_timestamp
from
    transf.entity
where 1=1
    and unified_national_number is null
    and unified_number_id is null
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.entity
)
select
    'id_uniqueness' as validation_name,
    'entity' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;

-- File: establishment_profile.sql

-- Check for missing tax number
insert into transf.xtt_validation_errors
select
    'tax_number' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null tax number' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and tax_number is null
;

-- Check for missing email
insert into transf.xtt_validation_errors
select
    'email' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null email value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and email is null
;

-- Check for invalid email format
insert into transf.xtt_validation_errors
select
    'email_format' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'invalid email format' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and email is not null
    and email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
;

-- Check for missing contact number
insert into transf.xtt_validation_errors
select
    'contact_number' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null contact number' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and contact_number is null
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and updated_by is null
;

-- Check for missing entity_id
insert into transf.xtt_validation_errors
select
    'entity_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null entity_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and entity_id is null
;

-- Check for missing establishment_size_id
insert into transf.xtt_validation_errors
select
    'establishment_size_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null establishment_size_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and establishment_size_id is null
;

-- Check for missing establishment_nitaqat_id
insert into transf.xtt_validation_errors
select
    'establishment_nitaqat_id' as validation_name,
    'establishment_profile' as table_name,
    id::varchar as record_id,
    'null establishment_nitaqat_id value' as error_description,
    current_timestamp
from
    transf.establishment_profile
where 1=1
    and establishment_nitaqat_id is null
;

-- Check for foreign key integrity with entity table
insert into transf.xtt_validation_errors
select
    'entity_fk' as validation_name,
    'establishment_profile' as table_name,
    ep.id::varchar as record_id,
    'entity_id references non-existent entity' as error_description,
    current_timestamp
from
    transf.establishment_profile ep
left join
    transf.entity e on ep.entity_id = e.id
where 1=1
    and ep.entity_id is not null
    and e.id is null
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.establishment_profile
)
select
    'id_uniqueness' as validation_name,
    'establishment_profile' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;

-- File: file.sql

-- Check for missing establishment_id
insert into transf.xtt_validation_errors
select
    'establishment_id' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null establishment_id' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and establishment_id is null
;

-- Check for missing upload_id
insert into transf.xtt_validation_errors
select
    'upload_id' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null upload_id' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and upload_id is null
;

-- Check for missing file name
insert into transf.xtt_validation_errors
select
    'name' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file name' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and name is null
;

-- Check for missing file type
insert into transf.xtt_validation_errors
select
    'type' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file type' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and type is null
;

-- Check for missing file size
insert into transf.xtt_validation_errors
select
    'size' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'zero or null file size' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and (size is null or size <= 0)
;

-- Check for missing file status
insert into transf.xtt_validation_errors
select
    'status' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null file status' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and status is null
;

-- Check for missing storage_key
insert into transf.xtt_validation_errors
select
    'storage_key' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null storage_key' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_key is null
;

-- Check for missing storage_url
insert into transf.xtt_validation_errors
select
    'storage_url' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null storage_url' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_url is null
;

-- Check for invalid storage URLs
insert into transf.xtt_validation_errors
select
    'storage_url_format' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid storage_url format' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and storage_url is not null
    and storage_url !~ '^https?://'
;

-- Check for missing timestamps (created_at, updated_at)
insert into transf.xtt_validation_errors
select
    'timestamps' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null timestamp value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and (created_at is null or updated_at is null)
;

-- Check for missing created_by
insert into transf.xtt_validation_errors
select
    'created_by' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null created_by value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and created_by is null
;

-- Check for missing updated_by
insert into transf.xtt_validation_errors
select
    'updated_by' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'null updated_by value' as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and updated_by is null
;

-- Check for valid file types
insert into transf.xtt_validation_errors
select
    'valid_file_type' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid file type: ' || type as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and type is not null
    and type not in ('IMAGE', 'PDF', 'UNCLASSIFIED')
;

-- Check for valid status values
insert into transf.xtt_validation_errors
select
    'valid_status' as validation_name,
    'file' as table_name,
    id::varchar as record_id,
    'invalid status: ' || status as error_description,
    current_timestamp
from
    transf.file
where 1=1
    and status is not null
    and status not in ('ACTIVE', 'INACTIVE', 'DELETED')
;

-- Check that the id is unique
insert into transf.xtt_validation_errors
with id_counts as (
select
    count(distinct id) unique_ids,
    count(1) total_count
from
    transf.file
)
select
    'id_uniqueness' as validation_name,
    'file' as table_name,
    'none' as record_id,
    'Duplicate ids count: ' || (total_count - unique_ids)::varchar as error_description,
    current_timestamp as dtime_created
from
    id_counts
where 1=1
    and total_count > unique_ids
;

-- File: quota.sql

-- check if the target table is not empty
insert into transf.xtt_validation_errors
with quota_count as (
    select count(1) as total_records
    from transf.quota
)
select
    'table_empty_check' as validation_name,
    'quota' as table_name,
    'none' as record_id,
    'Target table quota is empty' as error_description,
    current_timestamp as dtime_created
from
    quota_count
where 1=1
    and total_records = 0
;

-- value - null values check for the required field
insert into transf.xtt_validation_errors
select
    'value_null_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'null value in required field: value' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and value is null
;

-- type - null values check for the required field
insert into transf.xtt_validation_errors
select
    'type_null_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'null value in required field: type' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and type is null
;

-- status - null values check for the required field
insert into transf.xtt_validation_errors
select
    'status_null_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'null value in required field: status' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and status is null
;

-- establishment_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'establishment_id_fk_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'foreign key violation: establishment_id not found in entity table' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and establishment_id is not null
    and establishment_id not in (
        select number from transf.entity
    )
;

-- establishment_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'establishment_id_null_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: establishment_id' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and establishment_id is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.quota
where 1=1
    and created_at is null
;

-- id uniqueness check
insert into transf.xtt_validation_errors
with id_duplicates as (
    select
        id,
        count(1) as duplicate_count
    from
        transf.quota
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'quota' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;
-- File: sub_economic_activity.sql

-- check if the target table is not empty
insert into transf.xtt_validation_errors
with sub_economic_activity_count as (
    select count(1) as total_records
    from transf.sub_economic_activity
)
select
    'table_empty_check' as validation_name,
    'sub_economic_activity' as table_name,
    'none' as record_id,
    'Target table sub_economic_activity is empty' as error_description,
    current_timestamp as dtime_created
from
    sub_economic_activity_count
where 1=1
    and total_records = 0
;

-- name - null values check for the required field
insert into transf.xtt_validation_errors
select
    'name_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: name' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
where 1=1
    and name is null
;

-- code - null values check for the required field
insert into transf.xtt_validation_errors
select
    'code_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: code' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
where 1=1
    and code is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.sub_economic_activity
where 1=1
    and created_at is null
;

-- id uniqueness check
insert into transf.xtt_validation_errors
with id_duplicates as (
    select
        id,
        count(1) as duplicate_count
    from
        transf.sub_economic_activity
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'sub_economic_activity' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- code uniqueness check
insert into transf.xtt_validation_errors
with code_duplicates as (
    select
        code,
        count(1) as duplicate_count
    from
        transf.sub_economic_activity
    group by code
    having count(1) > 1
)
select
    'code_uniqueness_check' as validation_name,
    'sub_economic_activity' as table_name,
    'multiple' as record_id,
    'duplicate code found: ' || code::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    code_duplicates
;
-- File: visa.sql

-- check if the target table is not empty
insert into transf.xtt_validation_errors
with visa_count as (
    select count(1) as total_records
    from transf.visa
)
select
    'table_empty_check' as validation_name,
    'visa' as table_name,
    'none' as record_id,
    'Target table visa is empty' as error_description,
    current_timestamp as dtime_created
from
    visa_count
where 1=1
    and total_records = 0
;

-- border_number - null values check for the required field
insert into transf.xtt_validation_errors
select
    'border_number_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: border_number' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and border_number is null
;

-- status - null values check for the required field
insert into transf.xtt_validation_errors
select
    'status_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: status' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and status is null
;

-- gender - null values check for the required field
insert into transf.xtt_validation_errors
select
    'gender_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: gender' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and gender is null
;

-- visa_request_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'visa_request_id_fk_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'foreign key violation: visa_request_id not found in visa_request table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and visa_request_id is not null
    and visa_request_id not in (
        select id from transf.visa_request
    )
;

-- visa_request_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'visa_request_id_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: visa_request_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and visa_request_id is null
;

-- establishment_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'establishment_id_fk_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'foreign key violation: establishment_id not found in entity table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and establishment_id is not null
    and establishment_id not in (
        select number from transf.entity
    )
;

-- establishment_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'establishment_id_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: establishment_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and establishment_id is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.visa
where 1=1
    and created_at is null
;

-- id uniqueness check
insert into transf.xtt_validation_errors
with id_duplicates as (
    select
        id,
        count(1) as duplicate_count
    from
        transf.visa
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'visa' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- border_number uniqueness check
insert into transf.xtt_validation_errors
with border_number_duplicates as (
    select
        border_number,
        count(1) as duplicate_count
    from
        transf.visa
    where border_number is not null
    group by border_number
    having count(1) > 1
)
select
    'border_number_uniqueness_check' as validation_name,
    'visa' as table_name,
    'multiple' as record_id,
    'duplicate border_number found: ' || border_number::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    border_number_duplicates
;
-- File: visa_request.sql

-- check if the target table is not empty
insert into transf.xtt_validation_errors
with visa_request_count as (
    select count(1) as total_records
    from transf.visa_request
)
select
    'table_empty_check' as validation_name,
    'visa_request' as table_name,
    'none' as record_id,
    'Target table visa_request is empty' as error_description,
    current_timestamp as dtime_created
from
    visa_request_count
where 1=1
    and total_records = 0
;

-- number - null values check for the required field
insert into transf.xtt_validation_errors
select
    'number_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: number' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and number is null
;

-- status - null values check for the required field
insert into transf.xtt_validation_errors
select
    'status_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: status' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and status is null
;

-- total - null values check for the required field
insert into transf.xtt_validation_errors
select
    'total_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: total' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and total is null
;

-- establishment_id - foreign key validation
insert into transf.xtt_validation_errors
select
    'establishment_id_fk_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'foreign key violation: establishment_id not found in entity table' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and establishment_id is not null
    and establishment_id not in (
        select number from transf.entity
    )
;

-- establishment_id - null values check for a required foreign key
insert into transf.xtt_validation_errors
select
    'establishment_id_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required foreign key: establishment_id' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and establishment_id is null
;

-- created_at - null values check for the required field
insert into transf.xtt_validation_errors
select
    'created_at_null_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'null value in required field: created_at' as error_description,
    current_timestamp as dtime_created
from
    transf.visa_request
where 1=1
    and created_at is null
;

-- id uniqueness check
insert into transf.xtt_validation_errors
with id_duplicates as (
    select
        id,
        count(1) as duplicate_count
    from
        transf.visa_request
    group by id
    having count(1) > 1
)
select
    'id_uniqueness_check' as validation_name,
    'visa_request' as table_name,
    id::varchar as record_id,
    'duplicate id found, count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    id_duplicates
;

-- number uniqueness check
insert into transf.xtt_validation_errors
with number_duplicates as (
    select
        number,
        count(1) as duplicate_count
    from
        transf.visa_request
    group by number
    having count(1) > 1
)
select
    'number_uniqueness_check' as validation_name,
    'visa_request' as table_name,
    'multiple' as record_id,
    'duplicate number found: ' || number::varchar || ', count: ' || duplicate_count::varchar as error_description,
    current_timestamp as dtime_created
from
    number_duplicates
;
-------------------------------------
-- Phase: 900_final
-------------------------------------

-- File: load_target_tables.sql

-- Drop existing backup tables if they exist
DROP TABLE IF EXISTS transf.xbk_file CASCADE;
DROP TABLE IF EXISTS transf.xbk_address CASCADE;
DROP TABLE IF EXISTS transf.xbk_visa_lookups CASCADE;
DROP TABLE IF EXISTS transf.xbk_sub_economic_activity CASCADE;
DROP TABLE IF EXISTS transf.xbk_establishment_nitaqat CASCADE;
DROP TABLE IF EXISTS transf.xbk_establishment_size CASCADE;
DROP TABLE IF EXISTS transf.xbk_entity CASCADE;
DROP TABLE IF EXISTS transf.xbk_establishment_profile CASCADE;
DROP TABLE IF EXISTS transf.xbk_dormitory_license CASCADE;
DROP TABLE IF EXISTS transf.xbk_dormitory CASCADE;
DROP TABLE IF EXISTS transf.xbk_quota CASCADE;
DROP TABLE IF EXISTS transf.xbk_visa_request CASCADE;
DROP TABLE IF EXISTS transf.xbk_visa CASCADE;

-- Create backup tables
CREATE TABLE transf.xbk_file AS SELECT * FROM public.file;
CREATE TABLE transf.xbk_address AS SELECT * FROM public.address;
CREATE TABLE transf.xbk_visa_lookups AS SELECT * FROM public.visa_lookups;
CREATE TABLE transf.xbk_sub_economic_activity AS SELECT * FROM public.sub_economic_activity;
CREATE TABLE transf.xbk_establishment_nitaqat AS SELECT * FROM public.establishment_nitaqat;
CREATE TABLE transf.xbk_establishment_size AS SELECT * FROM public.establishment_size;
CREATE TABLE transf.xbk_entity AS SELECT * FROM public.entity;
CREATE TABLE transf.xbk_establishment_profile AS SELECT * FROM public.establishment_profile;
CREATE TABLE transf.xbk_dormitory_license AS SELECT * FROM public.dormitory_license;
CREATE TABLE transf.xbk_dormitory AS SELECT * FROM public.dormitory;
CREATE TABLE transf.xbk_quota AS SELECT * FROM public.quota;
CREATE TABLE transf.xbk_visa_request AS SELECT * FROM public.visa_request;
CREATE TABLE transf.xbk_visa AS SELECT * FROM public.visa;

-- 4. SUB-ECONOMIC ACTIVITY (no dependencies)
TRUNCATE TABLE public.sub_economic_activity RESTART IDENTITY CASCADE;
INSERT INTO public.sub_economic_activity SELECT * FROM transf.sub_economic_activity;
SELECT setval('transf.sub_economic_activity_seq', COALESCE((SELECT MAX(id) FROM public.sub_economic_activity), 0) + 1, false);
SELECT setval('sub_economic_activity_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.sub_economic_activity));

-- 7. ENTITY TABLE (references sub_economic_activity)
TRUNCATE TABLE public.entity RESTART IDENTITY CASCADE;
INSERT INTO public.entity SELECT * FROM transf.entity;
SELECT setval('transf.entity_seq', COALESCE((SELECT MAX(id) FROM public.entity), 0) + 1, false);
SELECT setval('entity_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.entity));

-- 1. FILE TABLE (no dependencies)
TRUNCATE TABLE public.file RESTART IDENTITY CASCADE;
INSERT INTO public.file SELECT * FROM transf.file;
SELECT setval('transf.file_seq', COALESCE((SELECT MAX(id) FROM public.file), 0) + 1, false);
SELECT setval('file_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.file));

-- 2. ADDRESS TABLE (no dependencies)
TRUNCATE TABLE public.address RESTART IDENTITY CASCADE;
INSERT INTO public.address SELECT * FROM transf.address;
SELECT setval('transf.address_seq', COALESCE((SELECT MAX(id) FROM public.address), 0) + 1, false);
SELECT setval('address_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.address));

-- 3. VISA LOOKUPS (no dependencies)
TRUNCATE TABLE public.visa_lookups RESTART IDENTITY CASCADE;
INSERT INTO public.visa_lookups SELECT * FROM transf.visa_lookups;
-- Note: visa_lookups doesn't use a sequence

-- 5. ESTABLISHMENT NITAQAT (no dependencies)
TRUNCATE TABLE public.establishment_nitaqat RESTART IDENTITY CASCADE;
INSERT INTO public.establishment_nitaqat SELECT * FROM transf.establishment_nitaqat;
SELECT setval('establishment_nitaqat_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.establishment_nitaqat));
-- Note: establishment_nitaqat doesn't use a sequence

-- 6. ESTABLISHMENT_SIZE TABLE (lookup table, no dependencies)
TRUNCATE TABLE public.establishment_size RESTART IDENTITY CASCADE;
INSERT INTO public.establishment_size SELECT * FROM transf.establishment_size;
SELECT setval('establishment_size_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.establishment_size));
-- Note: establishment_size doesn't use a sequence

-- 8. ESTABLISHMENT PROFILE (depends on entity, establishment_size, establishment_nitaqat)
TRUNCATE TABLE public.establishment_profile RESTART IDENTITY CASCADE;
INSERT INTO public.establishment_profile SELECT * FROM transf.establishment_profile;
SELECT setval('transf.establishment_profile_seq', COALESCE((SELECT MAX(id) FROM public.establishment_profile), 0) + 1, false);
SELECT setval('establishment_profile_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.establishment_profile));

-- 9. DORMITORY_LICENSE TABLE (depends on file)
TRUNCATE TABLE public.dormitory_license RESTART IDENTITY CASCADE;
INSERT INTO public.dormitory_license SELECT * FROM transf.dormitory_license;
SELECT setval('transf.dormitory_license_seq', COALESCE((SELECT MAX(id) FROM public.dormitory_license), 0) + 1, false);
SELECT setval('dormitory_license_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.dormitory_license));

-- 11. QUOTA TABLE (references entity by company_identity, no FK constraint)
TRUNCATE TABLE public.quota RESTART IDENTITY CASCADE;
INSERT INTO public.quota SELECT * FROM transf.quota;
SELECT setval('transf.quota_seq', COALESCE((SELECT MAX(id) FROM public.quota), 0) + 1, false);
SELECT setval('quota_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.quota));

-- 10. DORMITORY TABLE (depends on file, dormitory_license, address, entity)
TRUNCATE TABLE public.dormitory RESTART IDENTITY CASCADE;
INSERT INTO public.dormitory SELECT * FROM transf.dormitory;
SELECT setval('transf.dormitory_seq', COALESCE((SELECT MAX(id) FROM public.dormitory), 0) + 1, false);
SELECT setval('dormitory_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.dormitory));

-- 12. VISA_REQUEST TABLE (references entity by establishment_id)
TRUNCATE TABLE public.visa_request RESTART IDENTITY CASCADE;
INSERT INTO public.visa_request SELECT * FROM transf.visa_request;
SELECT setval('transf.visa_request_seq', COALESCE((SELECT MAX(id) FROM public.visa_request), 0) + 1, false);
SELECT setval('visa_request_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.visa_request));

-- 13. VISA TABLE (references visa_request by visa_request_uuid)
TRUNCATE TABLE public.visa RESTART IDENTITY CASCADE;
INSERT INTO public.visa SELECT * FROM transf.visa;
SELECT setval('transf.visa_seq', COALESCE((SELECT MAX(id) FROM public.visa), 0) + 1, false);
SELECT setval('visa_id_seq',(SELECT COALESCE(MAX(id),0) FROM public.visa));