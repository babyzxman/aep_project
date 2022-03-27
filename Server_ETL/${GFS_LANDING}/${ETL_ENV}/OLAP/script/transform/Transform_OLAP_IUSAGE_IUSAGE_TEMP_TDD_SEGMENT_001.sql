/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_TEMP_TDD_SEGMENT_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_TEMP_TDD_SEGMENT
#  Team                 :  BI
#  Developer            :  Watcharin Ko.
#  SA                   :  Watcharin Ko.
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  
#  Source Table         :  ANALYTICS.DNA_WEB
#                          ANALYTICS.DNA_APP
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin Ko.           2021-11-29          Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_TDD_SEGMENT;

CREATE TABLE ${DB_STAGE}.TEMP_TDD_SEGMENT 
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
( 
SELECT MSISDN, MIN(FRST_DATE_ID) AS FRST_DATE_ID
FROM 
(
SELECT MSISDN, FRST_DATE_ID
FROM (SELECT MSISDN, 'App' AS SRC, MIN(DATE_ID) AS FRST_DATE_ID
FROM ANALYTICS.DNA_APP 
WHERE CELL_NAME LIKE 'L07-%'
AND DATE_ID >= from_timestamp(date_Add(date_sub(cast('${DATE_DATE}' as timestamp), interval 1 months), interval 1 day),'yyyyMMdd')
AND DATE_ID <= '${DATE_ID}'
GROUP BY 1 ) APP
UNION ALL
SELECT MSISDN, FRST_DATE_ID
FROM (SELECT MSISDN, 'Web' AS SRC, MIN(DATE_ID) AS FRST_DATE_ID
FROM ANALYTICS.DNA_WEB
WHERE CELL_NAME LIKE 'L07-%'
AND DATE_ID >= from_timestamp(date_Add(date_sub(cast('${DATE_DATE}' as timestamp), interval 1 months), interval 1 day),'yyyyMMdd')
AND DATE_ID <= '${DATE_ID}'
GROUP BY 1) WEB
) AS MM
GROUP BY 1
);

-- --------------------------------------------------
-- MERGING PROCESS.
-- --------------------------------------------------
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
-- --------------------------------------------------
-- INSERT DATA INTO RTG_TABLE_NAME
-- --------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 MSISDN
,FRST_DATE_ID
)
SELECT 
 MSISDN
,FRST_DATE_ID
FROM ${DB_STAGE}.TEMP_TDD_SEGMENT ;
