/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USAG_PRP_REV_INFO_SUBR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_USAG_PRP_REV_INFO_SUBR
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_USAG_PRP_REV_INFO_SUBR
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USAG_PRP_REV_INFO_SUBR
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Ugrite H.            2021-02-27              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_SUBR_T01;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_SUBR_T01 AS
(
   SELECT
       NARU.CHRGD_SBSCRPN_ID
      ,CAST(NARU.START_DATE as DATE) AS START_DATE
      ,NARU.MNTH_ID
      ,NARU.CO_PARTY_ID
      ,1 AS NSUBR
   FROM ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_SUM NARU 
   GROUP BY 1,2,3,4
) SEGMENTED BY HASH(CHRGD_SBSCRPN_ID) ALL NODES KSAFE 1;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DAY_ID,
    MNTH_ID,
    PROD_NM,
    SBSCRPN_CLASS_NM,
    CO_PARTY_ID,
    NSUBR,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    EXECUTION_ID,
    PROCESS_NAME,
    BUSINESS_DATE
)
SELECT
     SUBR.START_DATE AS DAY_ID
    ,SUBR.MNTH_ID
    ,'Prepaid1800' AS PROD_NM
    ,CASE WHEN PROF.SUBR_TYPE = 'V' THEN 'VIP'
          WHEN PROF.SUBR_TYPE = 'S' THEN 'STAFF'
          ELSE 'Normal' END AS SBSCRPN_CLASS_NM
    ,SUBR.CO_PARTY_ID
    ,SUM(SUBR.NSUBR) AS  NSUBR
    ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
    ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP)  AS REC_END_DT
    ,CAST(0 as INT) AS REC_DELETED_FLAG	
    ,CAST('0' AS VARCHAR(10)) AS CTL_ID	
    ,NULL                     AS INS_PROC_NAME	
    ,NULL                     AS INS_TXF_BATCHID	
    ,NULL                     AS UPD_PROC_NAME	
    ,NULL                     AS UPD_TXF_BATCHID	
    ,CAST('${EXECUTION_ID}' AS BIGINT)       AS EXECUTION_ID	
    ,CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME	
    ,CAST('${DATE_DATE}' AS DATE)            AS BUSINESS_DATE	
FROM ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_SUBR_T01 SUBR
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS PROF
  ON SUBR.CHRGD_SBSCRPN_ID = PROF.SBSCRPN_ID
group by 1,2,3,4,5
;
