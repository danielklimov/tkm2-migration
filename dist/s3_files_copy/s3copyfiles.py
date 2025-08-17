# -*- coding: utf-8 -*-

import datetime
import logging
import os
import csv
from zwergetl.engine.graph import Graph
from zwergetl.engine.watchdog import WatchDog

from zwergetl.connections.s3.s3conn import S3Connection
from zwergetl.components.s3.s3copyfilesdirect import S3CopyFilesDirect
from zwergetl.components.base.csvreader import CsvReader
from zwergetl.components.base.csvwriter import CsvWriter

S3_ENDPOINT_URL=os.getenv('S3_ENDPOINT_URL')
S3_REGION=os.getenv('S3_REGION')
S3_ACCESS_KEY_ID=os.getenv('S3_TGT_ACCESS_KEY_ID')
S3_SECRET_ACCESS_KEY=os.getenv('S3_TGT_SECRET_ACCESS_KEY')

DATAIN_DIR = os.path.join(os.getcwd(), 'data-in')
DATAOUT_DIR = os.path.join(os.getcwd(), 'data-out')
INPUT_CSV_FILE = 's3_files.csv'
MISSING_FILES = 'missing_files.csv'

SRC_BUCKET_NAME = os.getenv('S3_SRC_BUCKET')
TGT_BUCKET_NAME = os.getenv('S3_TGT_BUCKET')


# definition for metada of the csv file that contains
# source to target mappings for each file.
INPUT_META = [
    {'name': 'source_file_path', 'type': 'string'},
    {'name': 'target_file_path', 'type': 'string'},
]

def copy_s3_files():

    # A graph is an object that describes the
    # data processing pipelne
    graph = Graph()

    # definition of the connection to s3
    conn = S3Connection(
        conn_id='s3',
        endpoint_url=S3_ENDPOINT_URL,
        region_name=S3_REGION,
        access_key_id=S3_ACCESS_KEY_ID,
        secret_access_key=S3_SECRET_ACCESS_KEY
    )
    
    # adding connection definition to the graph
    graph.add_connection(conn)

    # component that reads a csv file
    reader = CsvReader(
        node_id="csvreader",
        graph=graph,
        input_dir_name=DATAIN_DIR,
        input_file_name=INPUT_CSV_FILE,
        encoding="utf-8",
        delimiter=","
    )
    
    # The component that copies files from bucket to bucket
    # it receives records that specify source and target paths
    # where a file must be copied. One record specifies one file.
    # records come to the so-called input port of this component.
    copier = S3CopyFilesDirect(
        node_id="copier",
        graph=graph,
        s3_conn_id='s3', # reference to s3 connection definition 
        source_bucket_name=SRC_BUCKET_NAME,
        target_bucket_name=TGT_BUCKET_NAME,
    )

    # This component writes file names that were not found in the
    # source bucket to a separate csv file
    file_not_found = CsvWriter(
        node_id="file_not_found",
        graph=graph,
        output_dir_name=DATAOUT_DIR,
        output_file_name=MISSING_FILES,
        encoding="utf-8",
        delimiter=",",
        output_field_names=False
    )

    # connect output port of reader of csv files to 
    # the input port of the copying component
    # here we also specify metadata for the output records
    reader.set_output_node(copier, INPUT_META)

    # connect output port of copier to file_not_found
    copier.set_output_node_for_missing_files(file_not_found)

    # start the engine
    wd = WatchDog(graph, logging_interval=20)
    res = wd.run_graph()

    return res


if __name__ == "__main__":
    logging.basicConfig(
        #level=logging.INFO,
        level=logging.INFO,
        format="%(asctime)s:%(levelname)s:%(message)s"
        )
    copy_s3_files()

