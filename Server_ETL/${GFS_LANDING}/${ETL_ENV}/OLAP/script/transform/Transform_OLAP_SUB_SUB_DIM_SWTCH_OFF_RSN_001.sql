/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_SWTCH_OFF_RSN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_SWTCH_OFF_RSN
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_SWTCH_OFF_RSN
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
#  1.0		Kanokwan R.          2020-10-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DIM_SWTCH_OFF_RSN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SWTCH_OFF_RSN_CD
,SWTCH_OFF_RSN_SRC_CD
,SWTCH_OFF_RSN_DESC
,SWTCH_OFF_RSN_GRP
,SWTCH_OFF_RSN_CAT
,BUSINESS_DATE 
)
SELECT SWOF.SWOF_RSN_CD AS SWTCH_OFF_RSN_CD
      ,SWOF.SWOF_RSN_SRC_CD AS SWTCH_OFF_RSN_SRC_CD
      ,SWOF.SWOF_RSN_TYPE_NM AS SWTCH_OFF_RSN_DESC
      ,SWOF.SWOF_RSN_ANLS_NM AS SWTCH_OFF_RSN_GRP
      ,SWOF.SWOF_RSN_ANLS_GRP_NM AS SWTCH_OFF_RSN_CAT
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_TRG}.SUB_D_SWITCH_OFF_RSN SWOF
;