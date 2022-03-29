/*#######################################################################
#  Script               :  Transform_OLAP_SUB_SUB_DAIL_TDD_SEGMENT_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SUB_DAIL_TDD_SEGMENT
#  Team                 :  BI
#  Developer            :  Watcharin Ko.
#  SA                   :  Watcharin Ko.
#  Description          :  
#  --------------------------------------------------------------------
#  Purpose              :  
#  Target Table         :  ANALYTICS.DNA_WEB 
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin Ko.           2021-11-29          Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_H2V_TDD_SEGMENT;
CREATE EXTERNAL TABLE ${DB_STAGE}.TEMP_H2V_TDD_SEGMENT (
MSISDN VARCHAR(100),
FRST_DATE_ID VARCHAR(20)
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/temp_tdd_segment/*.parq' PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_TDD_SEGMENT;
CREATE TABLE ${DB_STAGE}.TEMP_TDD_SEGMENT AS (
SELECT MSISDN,
FRST_DATE_ID
FROM ${DB_STAGE}.TEMP_H2V_TDD_SEGMENT
GROUP BY 1,2
)SEGMENTED BY HASH(MSISDN) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_H2V_TDD_SEGMENT;
