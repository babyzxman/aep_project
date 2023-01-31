/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_AGENT_PROFILE_CALLCENTER_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_AGENT_PROFILE_CALLCENTER.sql
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  
#  Description     :  Master for FMC
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_AGENT_PROFILE_CALLCENTER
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
 INSERT TO TARGET TABLE > DWR_AGENT_PROFILE_CALLCENTER
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
     GLOBAL_ID
    ,EMP_FNAME_ENG
    ,EMP_LNAME_ENG
    ,USER_UID
    ,EMAIL
    ,MOBILE
    ,TEAM
    ,UNIT
    ,DEPARTMENT
    ,UPDATE_DATETIME
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
)
SELECT  GLOBAL_ID
    ,EMP_FNAME_ENG
    ,EMP_LNAME_ENG
    ,USER_UID
    ,EMAIL
    ,MOBILE
    ,TEAM
    ,UNIT
    ,DEPARTMENT
    ,UPDATE_DATETIME
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE AS RCRD_STRT_DT
	
FROM ${DB_ODS}.dim_agent_profile_callcenter
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;
