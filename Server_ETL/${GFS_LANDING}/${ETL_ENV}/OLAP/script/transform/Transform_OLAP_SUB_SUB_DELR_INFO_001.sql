/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_DELR_INFO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DELR_INFO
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
 --Insert/Update => DTPVTC.DELR_INFO
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT 
DISTINCT
PRO_DEAL.DEAL_MAST AS DLER_ID
,PRO_DEAL.DEAL_MAST AS DLER_CD
,PRO_DEAL.DEAL_NM AS DLER_NM
,PRO_DEAL.ADDR_LN_1_TXT AS DELR_ADDR_1
,PRO_DEAL.ADDR_LN_2_TXT AS DELR_ADDR_2
,PRO_DEAL.CNTRY_CD AS DELR_CNTRY_CD
,PRO_DEAL.PSTL_CD AS DELR_PSTL_CD
,PRO_DEAL.DELR_TAX_ID AS DELR_TAX_ID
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











