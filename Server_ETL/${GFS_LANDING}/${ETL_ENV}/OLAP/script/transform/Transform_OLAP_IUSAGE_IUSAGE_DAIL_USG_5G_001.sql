/* #######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_5G_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  IUSAGE_DAIL_USG_5G
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :
#  Description   :  Prepare cdr usage 5g
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IUSAGE_DAIL_USG_5G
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-06-07        Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_5G;
CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_5G
(
      SUBR_NUMB VARCHAR(12),
      CALL_STRT_DTTM VARCHAR(30),
      ORGT_SWID VARCHAR(15),
      IMEI_NUMB VARCHAR(20),
      MD_DURN INTEGER,
      DURN INTEGER,
      ROWNUMBER INTEGER
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|' LINES TERMINATED BY '\n'
WITH SERDEPROPERTIES ('field.delim'='|', 'line.delim'='\n', 'serialization.format'='|')
STORED AS PARQUET;

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SUBR_NUMB
      ,CALL_STRT_DTTM
      ,ORGT_SWID
      ,IMEI_NUMB
      ,MD_DURN
      ,DURN
      ,ROWNUMBER
)
SELECT 
       UE5G.SUBR_NUMB
      ,CAST(CONCAT(UE5G.CALL_STRT_DATE,' '
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,1,2),':'
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,3,2),':'
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,5,2)) AS VARCHAR(30)) AS CALL_STRT_DTTM
      ,UE5G.ORGT_SWID
      ,UE5G.IMEI_NUMB
      ,UE5G.MD_DURN
      ,CAST(UE5G.DURN AS INTEGER) AS DURN
      ,CAST(ROW_NUMBER() OVER(PARTITION BY UE5G.EL_FILE_PREFIX, UE5G.SUBR_NUMB,UE5G.DIAL_DIGT, UE5G.CALL_STRT_DATE, UE5G.CALL_STRT_TIME
                             ORDER BY UE5G.RCRD_TYPE, UE5G.IMSI_NUMB, UE5G.IMEI_NUMB, UE5G.ARTM_TYPE, UE5G.APPL_ID, UE5G.ORGT_SWID
                                    , UE5G.ORGT_CELL_ID, UE5G.TERM_CELL_ID, UE5G.MD_DURN, UE5G.DURN, UE5G.DROP_CALL_FLAG
                                    , UE5G.PIN_FLAG, UE5G.DRTN, UE5G.CDR_CLSE_RESN, UE5G.CDR_STTS, UE5G.RATTYPE, UE5G.FILE_SEQUENCE, UE5G.FILE_RCRD_SEQN ASC) AS INT) AS ROWNUMBER 
FROM  ${DB_ODS}.DWO_MD_USAGE_5G AS UE5G  
WHERE UE5G.FILE_DATE = '${DATE_DATE}'
AND   UE5G.RATING_GROUP <> '2' /*RG 2= DNS free of charge*/
UNION ALL
SELECT
       UE5G.SUBR_NUMB
      ,CAST(CONCAT(UE5G.CALL_STRT_DATE,' '
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,1,2),':'
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,3,2),':'
                  ,SUBSTRING(UE5G.CALL_STRT_TIME,5,2)) AS VARCHAR(30)) AS CALL_STRT_DTTM
      ,UE5G.ORGT_SWID
      ,UE5G.IMEI_NUMB
      ,UE5G.MD_DURN
      ,CAST(UE5G.DURN AS INT) AS DURN
      ,CAST(ROW_NUMBER() OVER(PARTITION BY UE5G.EL_FILE_PREFIX, UE5G.SUBR_NUMB,UE5G.DIAL_DIGT, UE5G.CALL_STRT_DATE, UE5G.CALL_STRT_TIME
                             ORDER BY UE5G.RCRD_TYPE, UE5G.IMSI_NUMB, UE5G.IMEI_NUMB, UE5G.ARTM_TYPE, UE5G.APPL_ID, UE5G.ORGT_SWID
                                    , UE5G.ORGT_CELL_ID, UE5G.TERM_CELL_ID, UE5G.MD_DURN, UE5G.DURN, UE5G.DROP_CALL_FLAG
                                    , UE5G.PIN_FLAG, UE5G.DRTN, UE5G.CDR_CLSE_RESN, UE5G.CDR_STTS, UE5G.RATTYPE, UE5G.FILE_SEQUENCE, UE5G.FILE_RCRD_SEQN ASC) AS INT) AS ROWNUMBER

FROM  ${DB_ODS}.DWO_MD_OUSAGE_5G AS UE5G
WHERE UE5G.FILE_DATE = '${DATE_DATE}'
AND   UE5G.RATING_GROUP <> '2' /*RG 2= DNS free of charge*/
;

