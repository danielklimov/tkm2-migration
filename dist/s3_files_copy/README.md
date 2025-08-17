Copy files ETL
===============

Folder contents
-----------------------

ITEM           | DESCRIPTION
---------------|--------------------------------------
[data-in](data-in)              | Contains a csv file with source to target file path mappings
[data-out](data-out)            | A list of missing source files `missing_files.csv` is output here.
[zwergetl](zwergetl)            | Python library that is used to process files.
[s3copytest.py](s3copytest.py)  | The main script that does the ETL.
[s3cp1.sh](s3cp1.sh)  | A script for testing. It sets required environment variables and executes `s3copytest.py`.


How to Use
------------

Make this directory the current directory.

Run

```
python s3copytest.py
```

The progress of the task (how many files have been processed so far) is printed to stdout every 20 seconds.
Source files that were not found are written to `data-out/missing_files.csv`.

See comments in [s3copyfiles.py](s3copyfiles.py) for details.


Configuration
--------------

The script relies on environment variables:

VARIABLE           | DESCRIPTION
-------------------|--------------------------
`S3_ENDPOINT_URL`  | S3 endpoint, e.g. `https://axyoc73bayij.compat.objectstorage.me-jeddah-1.oraclecloud.com`
`S3_REGION`        | S3 region, e.g. `me-jeddah-1`
`S3_TGT_ACCESS_KEY_ID` | Access key to the TARGET bucket
`S3_TGT_SECRET_ACCESS_KEY` | Secret access key to the TARGET bucket
`S3_SRC_BUCKET`    | Source bucket:`stage-up-files`
`S3_TGT_BUCKET`    | Target bucket: `stage-istiqdam-api`


See [istiqdam.env](istiqdam.env) for an example of environment variables setup.

File mappings
--------------

The script reads a list of file path mappings from file `data/s3_files.csv`.
The file must have the following structure:

FIELD            | DESCRIPTION
-----------------|-------------------
source_file_path | Path to file in the source bucket, e.g. `source_folder/src_picture1.jpg`. It should not start with `/`.
target_file_path | The same for the target file path, e.g. `target_folder/2023-01-01T123500.123456/src_picture1.jpg`

The first line of the file should contain field names.

This file must be prepared manually by executing SQL query on the `istiqdam-<env>` database that returns
these two columns. See [select_files.sql](select_files.sql) for an example.

To prepare the file, use *Export Center* in bytebase - see image below.

![bytebase export](bytebase-export.png)

Save file as `data-in/s3_files.csv`.

ZwergETL Library
=========================

To move files between source and target buckets the 'ZwergETL' library is used.

This is an ETL library that was created and has been used for two purposes:

1. To simplify the creation of custom *operators* for [Apache Airflow](https://airflow.apache.org/).
2. To serve as a lightweight standalone ETL engine when no full-scale integration platform is available
   or desirable.

It has been created using the same approach that is used in [CloverDX](https://www.cloverdx.com/)
data integration platform. The difference is: CloverDX is written in java, ZwergETL is written in python
to make it more user-friendly for developers and allow for seamless integration with Airflow.

ZwergETL engine doesn't require any dependencies except standard python libraries.

ZwergETL can be installed either with `pip install` into python environment or it
can be copied into the current directory, which is how it is used here.

ZwergETL uses components or *plugins* which may require additional python libraries.
In this project the `S3CopyDirect` component is used, and it requires `boto3` library
to be installed in the python virtual environment.

ETL Job Architecture
-----------------------------

The root element of an ETL job is a *graph*.
The graph consists of *phases*. Phases are parts of the job that are executed
sequentially. If a phase fails, graph execution stops with an error.

Inside each phase there is a pipeline of *Nodes*. A node does one small piece of data processing, for example:

- read records from csv file and output them to the next node
- read file names from another node and copy files between S3 buckets
- read records from another node and load them into database table
- list directory contents and output results to the next node
- read parameters for SQL statements from another node and execute SQL statements
- etc.

Nodes can produce and consume *records*. Records are consumed through *input ports*
and produced through *output ports* of the node.

E.g.:

- `CsvReader` node reads a csv file and outputs it's records to the output port 0.
- `S3CopyDirect` reads records from input port 0 and copies files between S3 buckets - one file per one input record.
- `S3CopyDirect` also outputs one record to output port 1 for each source file that was not found.

The flow of data between nodes reminds of a `|` (pipe) operator in bash, e.g:

```
read_csv | s3_copy | output_missing_files
```

Records that flow between nodes have *metadata*. Metadata describes data types of record fields, input/output formats
and additional properties when required.

A node can have several output ports and several input ports,
which makes this architecture flexible enough to solve very complex transformation problems.

Several pipelines of nodes within 1 phase can run in parallel, they can split and join.
If any node fails, execution of other nodes in that phase are aborted by the engine and the graph execution stops.

In our case we have a simple graph:

```
Phase1
------

read_csv_file
|
+-- copy_each_file between s3 buckets
    |
    +-- output files that were not found to a csv file.

```
