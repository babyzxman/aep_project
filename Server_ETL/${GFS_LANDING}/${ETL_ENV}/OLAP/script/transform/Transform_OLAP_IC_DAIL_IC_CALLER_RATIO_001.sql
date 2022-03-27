/* #######################################################################
#  Script        :  Transform_OLAP_IC_DAIL_IC_CALLER_RATIO_001.sql
# /gfs_landing1/dtac/OLAP/script/transform/Transform_OLAP_IC_DAIL_IC_CALLER_RATIO_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Khachornpop Wongphakam
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPVTC.DAIL_IC_CALLER_RATIO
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
#  Version   Changed By            Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Khachornpop W.        2020-10-26         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */
/*
DELETE FROM DTPVTC.DAIL_IC_CALLER_RATIO
WHERE DAY_ID = DATE '2020-07-01' - INTERVAL '1' DAY ;
*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,AIS_GA_RATIO
      ,TMV_GA_RATIO
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
)
SELECT DATE '${DATE_DATE}' - INTERVAL '1' DAY AS DAY_ID
      ,SUM(CAST(DTAC_NSUBR AS DECIMAL(18,8)))/SUM(CAST(DTAC_AIS_NSUBR AS DECIMAL(18,8))) AS AIS_GA_RATIO
      ,SUM(CAST(DTAC_NSUBR AS DECIMAL(18,8)))/SUM(CAST(DTAC_TMV_NSUBR AS DECIMAL(18,8))) AS TMV_GA_RATIO
      ,TIMESTAMP'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,TIMESTAMP'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_TRG}.DAIL_IC_CALLER_GA_TMBN
WHERE DAY_ID BETWEEN (DATE '${DATE_DATE}' - INTERVAL '7' DAY) AND (DATE '${DATE_DATE}' - INTERVAL '1' DAY)
  AND PROVNC_NM NOT IN ('UNKNOWN','NATIONWIDE')
  AND GA_FLAG IN ('Y')
GROUP BY 1,4,5,6,7,8,9,10
;

