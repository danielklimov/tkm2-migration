-- This query selects mappings of source file paths to target file paths.
select
  t.source_file_path,
  t.target_file_path
FROM
    transf.file_s3 t
where 1=1
order by 1
;
