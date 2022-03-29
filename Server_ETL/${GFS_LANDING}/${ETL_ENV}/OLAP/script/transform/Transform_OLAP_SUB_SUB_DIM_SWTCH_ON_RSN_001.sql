/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_SWTCH_ON_RSN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_SWTCH_ON_RSN
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_SWTCH_ON_RSN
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
 --Insert/Update => DIM_SWTCH_ON_RSN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SWTCH_ON_RSN_CD
,SWTCH_ON_RSN_SRC_CD
,SWTCH_ON_RSN_DESC
,SWTCH_ON_RSN_TYPE
,SWTCH_ON_RSN_GRP
,SWTCH_ON_RSN_CAT_CD
,SWTCH_ON_RSN_CAT
,SWTCH_ON_RSN_CLASS
,BUSINESS_DATE 
)
SELECT SWON.SWON_RSN_CD AS SWTCH_ON_RSN_CD
      ,SWON.SWON_RSN_SRC_CD AS SWTCH_ON_RSN_SRC_CD
      ,SWON.SWON_RSN_NM AS SWTCH_ON_RSN_DESC
      ,SWON.SWON_RSN_TYPE_NM AS SWTCH_ON_RSN_TYPE
      ,SWON.SWON_ANLS_NM AS SWTCH_ON_RSN_GRP
      ,SWON.SWON_ANLS_GRP_CD AS SWTCH_ON_RSN_CAT_CD
      ,SWON.SWON_ANLS_GRP_NM AS SWTCH_ON_RSN_CAT
      ,SWON.SWON_RSN_CLASS AS SWTCH_ON_RSN_CLASS 
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_TRG}.SUB_D_SWITCH_ON_RSN SWON
;