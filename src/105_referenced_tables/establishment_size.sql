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