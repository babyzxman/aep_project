/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_PRTNR_HRCY_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_PRTNR_HRCY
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
 --Insert/Update => DTPVTC.MAST_DMS_PRTNR_HRCY
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
 PRTNR_ID,
 SF_ID,
 SF_CD,
 SF_NM,
 RTR_ID,
 RTR_CD,
 RTR_NM,
 DTR_ID,
 DTR_CD,
 DTR_NM,
 START_DATE,
 END_DATE,
 RECORD_DELETED_FLAG,
 CTL_ID,
 FILE_ID,
 PROCESS_ID,
 UPDATE_PROCESS_NAME,
 UPDATE_PROCESS_ID,
 START_TS,
 END_TS,
 BUSINESS_DATE
)
SELECT PART_HRCY.PARTNER_ID AS PRTNR_ID
,PART_HRCY.PARTNER_ID AS SF_ID
,PART_HRCY.PARTNER_CODE AS SF_CD
,PART_HRCY.PARTNER_NAME AS SF_NM
,COALESCE(cast(PART_HRCY.RTR_ID_HRCY as varchar),PART_HRCY.PARTNER_ID) AS RTR_ID
,COALESCE(PART_HRCY.RTR_CODE_HRCY,PART_HRCY.PARTNER_CODE) AS RTR_CD
,COALESCE(PART_HRCY.RTR_NAME_HRCY,PART_HRCY.PARTNER_NAME) AS RTR_NM
,COALESCE(cast(PART_HRCY.DTR_ID_HRCY as varchar),PART_HRCY.PARTNER_ID) AS DTR_ID
,COALESCE(PART_HRCY.DTR_CODE_HRCY,PART_HRCY.PARTNER_CODE) AS DTR_CD
,COALESCE(PART_HRCY.DTR_NAME_HRCY,PART_HRCY.PARTNER_NAME) AS DTR_NM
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


FROM DTPVTC.DMS_D_PARTNER_INFO PART_HRCY
