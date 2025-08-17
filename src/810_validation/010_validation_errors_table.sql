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
