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