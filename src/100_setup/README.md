Pre-transformations
====================

Each SQL script creates a sequence for each target table,
creates a table `xid_<table_name>` and fills it up with
mappings of source uuid to bigint value produced by the sequence.

Prefix `xid_` is used to group all these tables together in bytebase
and apear below main transformation tables.
