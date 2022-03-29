/*#######################################################################
#  Script          :  Transform_OLAP_IREFILL_IREFILL_DWT_RFLL_TOPUP_USSD_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  IREFILL_DWT_RFLL_TOPUP_USSD.sql
#  Team            :  BI
#  Developer       :  Parit T.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DWT_RFLL_TOPUP_USSD
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#      [Fix Schema]   =  dtpv2htb 
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Parit.t            2021-01-07      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
--Step 1 : Set Memory and Drop Temp Table--
SET MEM_LIMIT = 20gb;

REFRESH ${DB_ODS}.DWO_USSD_CDR;

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_RFLL_TOPUP_USSD  ;

--Step 2 : Create Temp Table--
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_RFLL_TOPUP_USSD (
	SUBR_NUMB VARCHAR(12),
	ORGT_CELL_ID VARCHAR(52),
	CALL_STRT_DATE STRING,
	CALL_STRT_TIME VARCHAR(6)
)PARTITIONED BY ( date_id STRING )
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.DWT_RFLL_TOPUP_USSD;

--Step 3 : Insert Data To Table--
REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT  SUBR_NUMB ,
        CAST(
        CASE WHEN SUBSTR(TRIM(ORGT_SWID),1,5) IN ('52018','52005')
            THEN TRIM(ORGT_SWID)
            END AS VARCHAR(52))  AS ORGT_CELL_ID,
        CALL_STRT_DATE,
        CAST(CALL_STRT_TIME AS VARCHAR(6)),
		'${DATE_DATE}' AS DATE_ID

FROM  DTPHTO.DWO_USSD_CDR
WHERE FILE_DATE_P = '${DATE_DATE}';

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};

