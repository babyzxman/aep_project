/*#######################################################################
#  Script          :  Transform_OLAP_SCD1_SCD1_DWR_T_SUMMARY_NPS_001.sql 
#  Project         :  
#  Process name    :  SCD1_DWR_T_SUMMARY_NPS
#  Team            :  BI
#  Developer       :  Watcharin KO.
#  SA              :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Source table    :  DTPVTO.DWO_T_SUMMARY_NPS
#  Target Table    :  DTPVTB.DWR_T_SUMMARY_NPS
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
#  1.0       Watcharin KO.         2023-07-20      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 


/* -------------------------------------------------------------
 --TRUNCATE => DTDVTT.DWR_T_SUMMARY_NPS_TEMP
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTT.DWR_T_SUMMARY_NPS_TEMP
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
     MNTH_ID
    ,LAST_SEND_DT
    ,DATA_LVL
    ,ZONE_ITEM
    ,ZONE_EN
    ,PROVINCE_EN
    ,NO_ACTV_CALLER
    ,NPS_SCORE
    ,FILE_NAME
    ,FILE_DATE
    ,BUSINESS_DATE
)
SELECT
     NPS.MNTH_ID
    ,NPS.LAST_SEND_DT
    ,NPS.DATA_LVL
    ,NPS.ZONE_ITEM
    ,NPS.ZONE_EN
    ,NPS.PROVINCE_EN
    ,NPS.NO_ACTV_CALLER
    ,NPS.NPS_SCORE
    ,NPS.FILE_NAME        AS FILE_NAME
    ,NPS.FILE_DATE        AS FILE_DATE
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_T_SUMMARY_NPS NPS
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE ;
