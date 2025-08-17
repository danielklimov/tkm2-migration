Validation scripts
===================

This directory contains SQL scripts that do validation checks on tables in `transf` schema.

Each `*.sql` file contains validations for one table. The name
of the file must be the same as the name of the table being validated.

There can be multiple validation checks per one table. E.g.:

1. Check for null values in one field.
2. Check existence of a primary key for a foreign key field.
3. Check for incorrect values in another field.
4. Check for uniqueness of values in another field.
5. Check that if field1 = value 1, then field2 must be either value2 or value3.
6. Any other business rule...

Each validation check must produce one record for each record in the
validated table that has an error. These records must be inserted
into `transf.xtt_validation_errors` table.

The validation error record has the following fields:

FIELD NAME           | DESCRIPTION
---------------------|-------------------
`validation_name`    | (PK) The name that identifies this validation check.
`table_name`         | (PK) The name of the target table being validated.
`record_id`          | (PK) Primary key of the record. See note below.
`error_description`  | Text that describes the error.
`current_timestamp`  | Date and time when the check was made.

### Note: ###

In certain cases the whole table is being checked, not individual records.
For example:

1. Uniqueness of the field.
2. Existence of certain types of records.
3. Number of records not less than number of records in another table, etc.

In that case, `record_id` must be set to 'none'.
