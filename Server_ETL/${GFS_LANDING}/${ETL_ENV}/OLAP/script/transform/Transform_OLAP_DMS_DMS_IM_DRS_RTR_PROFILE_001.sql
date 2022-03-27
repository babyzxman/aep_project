/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_IM_DRS_RTR_PROFILE_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.IM_DRS_RTR_PROFILE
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
 --Insert/Update => DTPVTC.IM_DRS_RTR_PROFILE
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
REGION_CODE
,ZONE_CODE
,CLUSTER_CODE
,DMS_DTR_PRTNR_ID
,DTR_ID
,DTR_CODE
,DMS_RTR_PRTNR_ID
,RTR_ID
,RTR_CODE
,DEALER_CODE
,HOL_RTR_PRTNR_ID
,RTR_STATUS
,RS_CODE
,RS_NAME
,RSL_CODE
,RSL_NAME
,BC_CODE
,BC_NAME
,SVH_CODE
,SVH_NAME
,CBH_CODE
,CBH_NAME
,ZBH_CODE
,ZBH_NAME
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,FILE_ID
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS
,BUSINESS_DATE

)
SELECT DTR_PRO.REGION_CODE AS REGION_CODE
,DTR_PRO.ZONE_CODE AS ZONE_CODE
,DTR_PRO.CLUSTER_CODE AS CLUSTER_CODE
,DTR_PRO.DTR_ID AS DMS_DTR_PRTNR_ID
,DTR_PRO.DTR_ID AS DTR_ID
,DTR_PRO.DTR_CODE AS DTR_CODE
,DTR_PRO.RTR_ID AS DMS_RTR_PRTNR_ID
,DTR_PRO.RTR_ID AS RTR_ID
,DTR_PRO.RTR_CODE AS RTR_CODE
,DTR_PRO.DEALER_CODE AS DEALER_CODE
,DTR_PRO.DEALER_CODE AS HOL_RTR_PRTNR_ID
,DTR_PRO.RTR_STATUS AS RTR_STATUS
,DTR_PRO.RS_CODE AS RS_CODE
,DTR_PRO.RS_NAME AS RS_NAME
,DTR_PRO.RSL_CODE AS RSL_CODE
,DTR_PRO.RSL_NAME AS RSL_NAME
,DTR_PRO.BC_CODE AS BC_CODE
,DTR_PRO.BC_NAME AS BC_NAME
,DTR_PRO.SVH_CODE AS SVH_CODE
,DTR_PRO.SVH_NAME AS SVH_NAME
,DTR_PRO.CBH_CODE AS CBH_CODE
,DTR_PRO.CBH_NAME AS CBH_NAME
,DTR_PRO.ZBH_CODE AS ZBH_CODE
,DTR_PRO.ZBH_NAME AS ZBH_NAME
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
,DTR_PRO.BUSINESS_DATE AS BUSINESS_DATE


FROM ${DB_COMMON}.DRS_D_DTR_RTR_PROFILE DTR_PRO ;