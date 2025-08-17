# Source code #

This directory contains source code (SQL scripts) used for transformations.

Transformations are divided into several logical steps:

 STEP                    | DESCRIPTION
-------------------------|------------------------------
[100_setup](100_setup)   | Creating sequences, creating mappings uuid -> bigint
[110_transf](110_transf) | Transformation scripts. One script per one target table. Each script creates a table in `transf` schema.
[810_validation](810_validation) | Scripts for data validation for tables in `transf` schema.
[900_final](110_transf)  | Final script(s). These scripts load tables created by scripts in `transf` schema to the target tables in `public` schema and set up sequences in `public` schema.

## 110_transf Directory ##

Each file name should match the name of the target table. E.g.: `quota.sql`, `visa.sql`.
Each script must drop/create a table and fill it up with required data.
E.g.:

```
drop table if exists transf.quota;
create table transf.quota as
select
    ...
from
    source_data.up_e_services_initial_quota
;
```
