/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_CLSTR_MNTH_SUBR_PP_REVN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_CLSTR_MNTH_SUBR_PP_REVN 
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for load data to semantic table CLSTR_MNTH_SUBR_PP_REVN
#  Target Table  :  DTPVTA.CLSTR_MNTH_SUBR_PP_REVN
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
#  1.0       Puvade I.        2020-10-26         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

SELECT DROP_PARTITIONS('${DB_AGG}.CLSTR_MNTH_SUBR_PP_REVN','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.CLSTR_MNTH_SUBR_PP_REVN');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 ( MNTH_ID,
   PROVNC_CD,
   AMPHUR_CD,
   TMBN_CD,
   COMP_CD,
   ACCT_CLASS_CD,
   AOU_SEG,
   SVC_REVN_SPCL_TYPE_CD,
   TOURIST_SIM_SVC_REVN_AMT,
   OTHER_SIM_SVC_REVN_AMT,
   REVN,
   VC_REVN,
   VC_USG_REVN,
   VC_FEE_REVN,
   DATA_REVN,
   DATA_USG_REVN,
   DATA_FEE_REVN,
   OTH_REVN,
   USG_RFND,
   IR_USG_REVN,
   SMS_USG_REVN,
   MMS_USG_REVN,
   CONTNT_USG_REVN,
   AUDIO_TEXT_REVN,  
   CARRIER_BILLING_REVN,  
   INTER_AIRTM_TOP_UP_REVN,
   FEE_REVN,
   EXPR_BLNC_REVN,
   PRELOAD_BONS_REVN,
   BONS_IN_MAIN_REVN,
   CARRIER_BILLING_RFND,
   INTER_AIRTM_TOP_UP_RFND,
   REC_START_DT,
   REC_END_DT,
   REC_DELETED_FLAG,
   CTL_ID,
   INS_PROC_NAME,
   INS_TXF_BATCHID,
   UPD_PROC_NAME,
   UPD_TXF_BATCHID,
   BUSINESS_DATE
 )
SELECT  
	${MONTH_ID} AS MNTH_ID
   ,PROVNC_CD
   ,AMPHUR_CD
   ,TMBN_CD
   ,COMP_CD
   ,ACCT_CLASS_CD
   ,AOU_SEG
   ,SVC_REVN_SPCL_TYPE_CD
   ,SUM(TOURIST_SIM_SVC_REVN_AMT) as TOURIST_SIM_SVC_REVN_AMT
   ,SUM(OTHER_SIM_SVC_REVN_AMT) as OTHER_SIM_SVC_REVN_AMT
   ,SUM(REVN) AS REVN
   ,SUM(VC_REVN) AS VC_REVN
   ,SUM(VC_USG_REVN) AS VC_USG_REVN
   ,SUM(VC_FEE_REVN) AS VC_FEE_REVN
   ,SUM(DATA_REVN) AS DATA_REVN
   ,SUM(DATA_USG_REVN) AS DATA_USG_REVN
   ,SUM(DATA_FEE_REVN) AS DATA_FEE_REVN
   ,SUM(OTH_REVN) AS OTH_REVN
   ,SUM(USG_RFND) AS USG_RFND
   ,SUM(IR_USG_REVN) AS IR_USG_REVN
   ,SUM(SMS_USG_REVN) AS SMS_USG_REVN
   ,SUM(MMS_USG_REVN) AS MMS_USG_REVN
   ,SUM(CONTNT_USG_REVN) AS CONTNT_USG_REVN
   ,SUM(AUDIO_TEXT_REVN) AS AUDIO_TEXT_REVN --Q104827 : Add New Column
   ,SUM(CARRIER_BILLING_REVN) AS CONTENT_NOVAT_REVN --Q104827 : Add New Colum
   ,SUM(INTER_AIRTM_TOP_UP_REVN) AS INTER_AIRTM_TOP_UP_REVN
   ,SUM(FEE_REVN) AS FEE_REVN
   ,SUM(EXPR_BLNC_REVN) AS EXPR_BLNC_REVN
   ,SUM(PRELOAD_BONS_REVN) AS PRELOAD_BONS_REVN
   ,SUM(BONS_IN_MAIN_REVN) AS BONS_IN_MAIN_REVN
   ,SUM(CARRIER_BILLING_RFND) AS CARRIER_BILLING_RFND 
   ,SUM(INTER_AIRTM_TOP_UP_RFND) AS INTER_AIRTM_TOP_UP_RFND
   ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6))AS REC_START_DT
   ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
   ,0 AS REC_DELETED_FLAG
   ,NULL AS CTL_ID
   ,NULL AS INS_PROC_NAME
   ,NULL AS INS_TXF_BATCHID
   ,NULL AS UPD_PROC_NAME
   ,NULL AS UPD_TXF_BATCHID
   ,DATE '${MONTH_LDATE}' AS BUSINESS_DATE

FROM ${DB_AGG}.CLSTR_DAIL_SUBR_PP_REVN
WHERE DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8;
