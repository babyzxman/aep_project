/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_DIM_INDIV_DEMO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DIM_INDIV_DEMO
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
#  1.0		Krailas S.	           25-09-2020	   Initial Version
#
########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.DIM_INDIV_DEMO 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
 PARTY_ID,
 NATLT,
 MARITAL_STTS,
 SALARY_LV,
 OCCP_TYPE,
 OCCP_TYPE_CD,
 OCCP,
 OCCP_CD,
 CHILD_AMT,
 FAML_MBR_AMT,
 EDW_PARTY_ID,
 BUSINESS_DATE
)
SELECT ACC_INV.PARTY_ID AS PARTY_ID    
,ACC_INV.NATLT AS NATLT
,ACC_INV.MARITAL_STTS AS MARITAL_STTS
,ACC_INV.SALARY_LV AS SALARY_LV
,ACC_INV.OCCP_TYPE AS OCCP_TYPE
,ACC_INV.OCCP_TYPE_CD AS OCCP_TYPE_CD
,ACC_INV.OCCP AS OCCP
,ACC_INV.OCCP_CD AS OCCP_CD
,ACC_INV.CHILD_AMT AS CHILD_AMT
,ACC_INV.FAML_MBR_AMT AS FAML_MBR_AMT
,NULL::INT AS EDW_PARTY_ID
,ACC_INV.BUSINESS_DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.SUB_D_ACCOUNT_INDIV_DEMO ACC_INV ;