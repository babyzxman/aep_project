/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_AGENT_PROFILE_BRANED_VAN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_AGENT_PROFILE_BRANED_VAN.sql
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  
#  Description     :  Master for FMC
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_AGENT_PROFILE_BRANED_VAN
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
#  1.0       Kanokwan R.        2023-01-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_AGENT_PROFILE_BRANED_VAN
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	USER_LAN
    ,PARTNER_CODE
    ,EMAIL
    ,LOCATION_CODE
    ,LOCATION_NAME
    ,AGENT_CODE
    ,SELLER_ID
    ,FIRST_NAME
    ,LAST_NAME
    ,LOCAL_ID
    ,GLOBAL_ID
    ,AGENT_STATUS
    ,START_DATE
    ,RESIGN_DATE
    ,EFFECTIVE_DATE
    ,CHANNEL
    ,RECORD_DATE
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
)
SELECT 	USER_LAN
    ,PARTNER_CODE
    ,EMAIL
    ,LOCATION_CODE
    ,LOCATION_NAME
    ,AGENT_CODE
    ,SELLER_ID
    ,FIRST_NAME
    ,LAST_NAME
    ,LOCAL_ID
    ,GLOBAL_ID
    ,AGENT_STATUS
    ,START_DATE
    ,RESIGN_DATE
    ,EFFECTIVE_DATE
    ,CHANNEL
    ,RECORD_DATE
	,FILE_NAME
	,FILE_DATE 
	,'${DATE_DATE}'::DATE AS RCRD_STRT_DT
	
FROM ${DB_ODS}.dim_agent_profile_braned_van
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;
