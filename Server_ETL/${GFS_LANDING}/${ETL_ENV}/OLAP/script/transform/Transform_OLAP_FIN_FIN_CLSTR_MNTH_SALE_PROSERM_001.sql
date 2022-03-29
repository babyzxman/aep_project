/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_CLSTR_MNTH_SALE_PROSERM_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_CLSTR_MNTH_SALE_PROSERM 
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  FSQL Script for load data to semantic table CLSTR_MNTH_SALE_PROSERM
#  Target Table  :  DTPVTA.CLSTR_MNTH_SALE_PROSERM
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.        2020-11-30         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

SELECT DROP_PARTITIONS('${DB_AGG}.CLSTR_MNTH_SALE_PROSERM','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.CLSTR_MNTH_SALE_PROSERM');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      MNTH_ID,
       PROVNC_CD,
       AMPHUR_CD,
       TMBN_CD,
       CHNL,
       PROSERM_CHNL,
       PACK_CD,
       PACK_NM,
       COMP_CD,
       ACCT_TYPE_CD,
       ACCT_CLASS_CD, 
       AOU_SEG,       
       DMS_DTR_ID,
       DMS_RTR_ID,
       HOL_DTR_ID,
       HOL_RTR_ID,
       STS_DTR_CD,
       STS_DTR_NM,
       STS_RTR_CD,
       STS_RTR_NM,
       PP_USSD_PROSERM_UNT,
       PP_USSD_PROSERM_AMT,
       PP_CCB_PROSERM_UNT,
       PP_CCB_PROSERM_AMT,
       PO_USSD_PROSERM_UNT,
       PO_USSD_PROSERM_AMT,
       PO_CCB_PROSERM_UNT,
       PO_CCB_PROSERM_AMT,
       REC_START_DT,
       REC_END_DT,
       INS_PROC_NAME,
       INS_TXF_BATCHID,
       CTL_ID,
       REC_DELETED_FLAG,
       UPD_PROC_NAME,
       UPD_TXF_BATCHID,
       BUSINESS_DATE
)
SELECT ${MONTH_ID} AS MNTH_ID,
       PROVNC_CD,
       AMPHUR_CD,
       TMBN_CD,
       CHNL,
       PROSERM_CHNL,
       PACK_CD,
       PACK_NM,
       COMP_CD,
       ACCT_TYPE_CD,
       ACCT_CLASS_CD,
       AOU_SEG,
       DMS_DTR_ID,
       DMS_RTR_ID,
       HOL_DTR_ID,
       HOL_RTR_ID::INT AS HOL_RTR_ID,
       STS_DTR_CD,
       STS_DTR_NM,
       STS_RTR_CD,
       STS_RTR_NM,
       SUM(PP_USSD_PROSERM_UNT),
       SUM(PP_USSD_PROSERM_AMT),
       SUM(PP_CCB_PROSERM_UNT),
       SUM(PP_CCB_PROSERM_AMT),
       SUM(PO_USSD_PROSERM_UNT),
       SUM(PO_USSD_PROSERM_AMT),
       SUM(PO_CCB_PROSERM_UNT),
       SUM(PO_CCB_PROSERM_AMT),
       CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT,
       CAST('9999-12-31 23:59:59' AS TIMESTAMP(6))  AS REC_END_DT,
       0 AS REC_DELETED_FLAG,
       NULL AS CTL_ID,
       NULL AS INS_PROC_NAME,
       NULL AS INS_TXF_BATCHID,
       NULL AS UPD_PROC_NAME,
       NULL AS UPD_TXF_BATCHID, 
       DATE '${MONTH_LDATE}' AS BUSINESS_DATE     
FROM ${DB_AGG}.CLSTR_DAIL_SALE_PROSERM
WHERE DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}' 
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20;
