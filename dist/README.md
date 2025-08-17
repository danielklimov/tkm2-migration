Data Migration Step by Step
============================

Overview
--------------

Data migration process consists of the following steps:

1. Load raw data from required tables in source databases to the *staging* tables in the target database.
2. Perform all data transformations and load the target tables.
3. Migrate files from the source S3 storage to the target S3 storage.

Each step in more detail:

### Load Raw Data from Sources

During this step Takamol data team loads (copies) data from source
databases to `source_data` schema in the target database - `istiqdam-<env>`, where `<env>` is environment - 
`stage`, `uat` or `prod`. The tools that are used for this step are provided by
Takamol data team and are not stored in this repositoryand and are not described here.

### Perform Transformations

The transformation script - [migration.sql](migration.sql) performs all the steps from
reading data from tables in `source_data` schema to loading transformed data into the target tables in `public` schema
of the same database.

The steps:

1. Helper tables are created in `transf` schema.
2. *Business layer* (BL) tables are created in `transf` schema. 
   Each BL table has the same structure as the target table in `public` schema.
3. BL tables are loaded with data from tables in `source_data`.
   The required transformations are performed during this step.
4. Data quality checks (validations) are run on tables in BL. If validations are successful,
   the next steps are performed. If there are validation errors, the process stops with error after this step.
   Validation errors can be checked in `transf.xtt_validation_errors` table.
5. Backup tables for tables in `public` schema are created in `transf` schema.
6. Target tables in `public` schema are truncated and reloaded with data from BL tables in `transf` schema.

### Migrating S3 files

It is required to migrate some files that are stored in the source S3 storage bucket.
The required files are referenced in the `transf.file_s3` target table.
Steps to migrate files:

1. Run the provided SQL script ([select_files.sql](s3_files_copy/select_files.sql)) to get a list of required source to target *mappings*
   for files from the target database.
2. Copy files from one S3 bucket to another using the provided python script - [s3copyfiles](s3_files_copy/s3copyfiles.py).
   A detailed description of how `s3copyfiles.py` works can be found [here](s3_files_copy/README.md).

Step By Step Migration Guide
----------------------------

### Load Raw Data from Sources

Load data from source databases to `istiqdam-<env>`, schema `source_data`.

### Transformations

1. Go to gitlab project `istiqdam-api`. 
2. Switch to the branch `feature-IST-3457-migration`. This is the main branch of the migration project.
3. Copy [migration.sql](migration.sql). Paste it in bytebase. Run it. Check for errors.

### Migrating S3 files

Get a list of file mappings: execute [select_files.sql](s3_files_copy/select_files.sql)
in bytebase using  *Export Center* - see image below.

![bytebase export](s3_files_copy/bytebase-export.png).

Save results as csv file to `s3_files_copy/data_in/s3_files.csv`.

Set up environment before running `s3copyfiles.py`:

1. Set up local python environment. Python version required: >= 3.6.
   Install boto3 module: `pip install boto3`.

2. Set up environment variables. Use [istiqdam.env](s3_files_copy/istiqdam.env) as a template
   or edit the file and set `S3_TGT_ACCESS_KEY_ID` and `S3_TGT_SECRET_ACCESS_KEY` to the
   correct values.

3. Change directory to `s3_files_copy`.

4. Run: `python s3copyfiles.py`. The script uses `s3_files.csv` as a list of file path mappings.
   The script uses environment variables from the previous step to connect to source and target S3 buckets.
   Every 20 seconds the script outputs to stdout information on how many files have been processed so far.
   Check if there are any errors. There is a helper script - [s3cp1.sh](s3_files_copy/s3cp1.sh).
   It is a wrapper that sets environment variables and calls `python s3copyfiles.py`.

If there are no errors, the migration is done. You may check the `s3_files_copy/data-out/missing_files.csv` file
for files that were not found in the source bucket.

