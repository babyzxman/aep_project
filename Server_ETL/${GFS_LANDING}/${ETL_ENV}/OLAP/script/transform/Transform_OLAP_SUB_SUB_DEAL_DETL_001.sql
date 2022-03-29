/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_DEAL_DETL_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DEAL_DETL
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           21-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.DEAL_DETL
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT PRO_DEAL.DEAL_ID AS DEAL_NUMB
,PRO_DEAL.DEAL_MAST AS DEAL_MAST
,PRO_DEAL.DEAL_NM AS DEAL_NAME
,PRO_DEAL.DEAL_PARENT_CD  AS PRET_DEAL_NUMB
,PRO_DEAL.BLPD_CODE AS BLPD_CODE
,PRO_DEAL.BLPD_DESC AS BLPD_DESC
,PRO_DEAL.DEALER_TYPE_CD AS DEAL_TYPE
,PRO_DEAL.DEALER_TYPE_DESC AS DEAL_TYPE_DESC
,PRO_DEAL.DEAL_BRCH_CD AS BRNC_CODE
,PRO_DEAL.DEAL_BRCH_DESC AS BRNC_DESC
,PRO_DEAL.PRNT_CONX AS PRNT_CONX
,PRO_DEAL.PRNT_DPST AS PRNT_DPST
,PRO_DEAL.AE_CODE AS AE_CODE
,PRO_DEAL.EFFC_DATE AS EFFC_DATE
,PRO_DEAL.EXPR_DATE AS EXPR_DATE
,PRO_DEAL.REMK AS REMK
,PRO_DEAL.SECR_BLPD_CODE AS SECR_BLPD_CODE
,PRO_DEAL.SECR_DEAL_NUMB AS SECR_DEAL_NUMB
,PRO_DEAL.SECR_BRNC_CODE AS SECR_BRNC_CODE
,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
,'0' AS REC_DELETED_FLAG
,'0' AS CTL_ID
,NULL AS INS_PROC_NAME
,NULL AS INS_TXF_BATCHID
,NULL AS UPD_PROC_NAME
,NULL AS UPD_TXF_BATCHID
,'${DATE_DATE}'::DATE AS BUSINESS_DATE 

from DTPVTC.SUB_D_PROFILE_DEALER PRO_DEAL )
