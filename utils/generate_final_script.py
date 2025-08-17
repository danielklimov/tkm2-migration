# Generate the final migration script from scripts in ../src
# The resulting script is saved to ../dist/migrate.sql
import logging
import os
from datetime import datetime, timezone

# constants

SRC = 'src'
DIST = 'dist'
FINAL_SCRIPT_NAME = 'migration.sql'

HEADER = """-- Final migration script.
-- This script is generated automatically from the scripts in ../src directory
-- and it's subdirectories.
-- Generated on {}.

"""

# Assuming for now that this script is executed from this script's folder.
# All source scripts are in ../src
def generate_final_script():
    current_dir = os.getcwd()
    dir_one_level_up = '..'
    abs_root_path = os.path.abspath(dir_one_level_up)
    
    src_path = os.path.join(abs_root_path, SRC)

    # dist - distribution
    dist_path = os.path.join(abs_root_path, DIST)

    # get a sorted list of subdirectories of 'src'
    phases = sorted([d for d in os.listdir(src_path) if os.path.isdir(os.path.join(src_path, d))])
    #print(phases)

    # final script
    current_time_utc = datetime.now(timezone.utc)
    current_time_iso_format = current_time_utc.isoformat()
    script = HEADER.format(current_time_iso_format)
    for phase in phases:
        #print("phase: " + phase)
        script = script + "\n"
        script = script + "-------------------------------------\n"
        script = script + "-- Phase: " + phase + "\n"
        script = script + "-------------------------------------\n"
        logging.info("Phase: " + phase)

        # get all the sql files in the phase
        phasedir = os.path.join(src_path, phase)
        sql_files = sorted([f for f in os.listdir(phasedir) if f.endswith('.sql') and \
                os.path.isfile(os.path.join(phasedir, f))])

        for sql_file in sql_files:
            script = script + "\n-- File: " + sql_file
            logging.info("File: " + sql_file)
        
            sql_file_path = os.path.join(phasedir, sql_file)

            with open(sql_file_path, 'r', encoding='utf-8') as file:
                file_content = file.read()
                script = script + "\n\n" + file_content

    # write to target file
    target_file_path = os.path.join(dist_path, FINAL_SCRIPT_NAME)
    with open(target_file_path, 'w', encoding='utf-8') as file:
        file.write(script)

    logging.info("Output file: " + target_file_path)

if __name__ == "__main__":
    logging.basicConfig(
        level=logging.DEBUG,
        format="%(asctime)s:%(levelname)s:%(message)s"
        )
    generate_final_script()

