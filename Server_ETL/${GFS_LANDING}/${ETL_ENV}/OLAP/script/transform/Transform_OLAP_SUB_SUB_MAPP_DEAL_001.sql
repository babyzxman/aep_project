/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_MAPP_DEAL_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAPP_DEAL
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
 --Insert/Update => DTPVTC.MAPP_DEAL
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT cast(PRO_DEAL.DEAL_ID as int) AS DEAL_ID
,PRO_DEAL.DEAL_CD AS DEAL_CD
,PRO_DEAL.DEAL_PARENT_CD  AS DEAL_PARENT_CD 
,PRO_DEAL.DEAL_NM AS DEAL_NM
,PRO_DEAL.DEALER_TYPE_CD AS DEALER_TYPE_CD
,PRO_DEAL.DEALER_TYPE_DESC AS DEALER_TYPE_DESC
,PRO_DEAL.DEAL_BRCH_CD AS DEAL_BRCH_CD
,PRO_DEAL.DEAL_BRCH_DESC AS DEAL_BRCH_DESC
,PRO_DEAL.ADDR_LN_1_TXT AS ADDR_LN_1_TXT
,PRO_DEAL.ADDR_LN_2_TXT AS ADDR_LN_2_TXT
,NULL AS ADDR_LN_3_TXT
,NULL AS TMBN_NM 
,PRO_DEAL.AMPHUR_NM AS AMPHUR_NM
,PRO_DEAL.PROVNC_CD AS PROVNC_CD
,PRO_DEAL.PROVNC_NM AS PROVNC_NM
,PRO_DEAL.PSTL_CD AS PSTL_CD
,PRO_DEAL.CNTRY_NM AS CNTRY_NM
,PRO_DEAL.REGION_NM AS REGION_NM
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