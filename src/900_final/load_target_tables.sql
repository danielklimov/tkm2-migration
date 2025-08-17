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