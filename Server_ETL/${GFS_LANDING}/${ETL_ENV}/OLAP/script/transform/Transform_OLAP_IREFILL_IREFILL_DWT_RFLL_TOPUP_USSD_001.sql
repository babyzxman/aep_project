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
#  2.0       Nathawoot K.       2023-01-31      Add new condition from table ${DB_ODS}.DWO_UMB_USSD_4G and edit condition column CALL_STRT_TIME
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
	CALL_STRT_TIME varchar(6)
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
        cast(lpad(cast(CALL_STRT_TIME as varchar(6)),6,'0')as varchar(6)) as CALL_STRT_TIME,
                '${DATE_DATE}' AS DATE_ID
FROM  dtdhto.DWO_USSD_CDR
--WHERE FILE_DATE_P = '${DATE_DATE}'

UNION ALL

SELECT cast(A.MSISDN as varchar(12)) AS SUBR_NUMB
,CAST(CONCAT(A.MCC,CONCAT(A.MNC,CONCAT(LPAD(CAST(A.LAC AS STRING),5,'0'),LPAD(CAST(A.ACCESS_NETWORK_INFO_CELLID_CGI AS STRING),5,'0')))) as VARCHAR(52)) AS ORGT_CELL_ID 
,CAST(A.TIME_STAMP AS VARCHAR FORMAT 'YYYY-MM-DD') AS CALL_STRT_DATE
,cast(CAST(A.TIME_STAMP AS VARCHAR FORMAT 'HHMMSS')as varchar(6)) AS CALL_STRT_TIME
,A.FILE_DATE AS DATE_ID
FROM dtthto.DWO_UMB_USSD_4G A
INNER JOIN dtthto.DWO_UMB_USSD_4G B
ON A.CALL_ID_SESSION_ID = B.CALL_ID_SESSION_ID
AND A.cdr_seq_no +1 = B.cdr_seq_no
AND B.EVENT_ID = 863
AND COALESCE (B.SENT_NFT,0)=0
AND COALESCE (B.SENT_NFC,0)=0
AND COALESCE (B.SENT_NER,0)=0
WHERE A.EVENT_ID = 862
AND A.MSISDN IS NOT NULL
AND A.FILE_DATE_P = '${DATE_DATE}' ;


REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};

