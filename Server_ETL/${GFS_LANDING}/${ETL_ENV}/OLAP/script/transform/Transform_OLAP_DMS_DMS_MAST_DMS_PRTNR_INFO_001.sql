/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_PRTNR_INFO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_PRTNR_INFO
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
#  1.0		Krailas S.	           29-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.MAST_DMS_PRTNR_INFO
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT CAST(PART_INFO.PARTNER_ID AS VARCHAR(50)) AS PRTNR_ID
,PART_INFO.PARTNER_CODE AS PRTNR_CD
,PART_INFO.PARTNER_NAME AS PRTNR_NM
,PART_INFO.PARTNER_TYPE AS PRTNR_TYPE
,PART_INFO.PARTNER_STATUS AS PRTNR_STAT
,PART_INFO.PARTNER_CHNL_TYPE AS PRTNR_CHNL_TYPE
,PART_INFO.PARTNER_CHNL_SUB_TYPE AS PRTNR_CHNL_SUB_TYPE
,PART_INFO.PARTNER_COMP_NAME AS PRTNR_COMP_NM
,PART_INFO.DTR_CLASS AS DTR_CLASS
,PART_INFO.RTR_SIM_CLASS AS RTR_SIM_CLASS
,PART_INFO.RTR_RFLL_CLASS AS RTR_RFLL_CLASS
,PART_INFO.RTR_DVC_CLASS AS RTR_DVC_CLASS
,PART_INFO.RTR_SIZE AS RTR_SIZE
,PART_INFO.RTR_TYPE AS RTR_TYPE
,PART_INFO.RTR_SUB_TYPE AS RTR_SUB_TYPE
,PART_INFO.KPI_FLAG AS KPI_FLAG
,PART_INFO.COMMSN_FLAG AS COMMSN_FLAG
,PART_INFO.CMPG_FLAG AS CMPG_FLAG
,PART_INFO.SALE_ID AS SALE_ID
,PART_INFO.KA_SALE_ID AS KA_SALE_ID
,PART_INFO.LOCATION_ID AS LOCATION_ID
,PART_INFO.LOGICAL_ID AS LOGICAL_ID
,PART_INFO.SELR_ID AS SELR_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_DATE
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_DATE
,'0' AS RECORD_DELETED_FLAG
,'0' AS CTL_ID
,'0' AS FILE_ID
,null AS PROCESS_ID
,null AS UPDATE_PROCESS_NAME
,null AS UPDATE_PROCESS_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_TS
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_TS
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DTPVTC.DMS_D_PARTNER_INFO PART_INFO)