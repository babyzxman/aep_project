/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_ORG_DEMO_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_ORG_DEMO
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan C.
#  Description     :  Truncate/Insert
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_ORG_DEMO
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
#  1.0		Kanokwan R.         2020-10-14	     INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/
/* -------------------------------------------------------------
 --Insert/Update => DIM_ORG_DEMO
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ORG_PARTY_ID
,ORG_NM
,AGENT_CD
,AGENT_NM
,CHIEF_CD
,CHIEF_NM
,SLMN_CD
,SLMN_NM
,SLTM_CD
,SLTM_NM
,CORP_SRVC
,CORP_SGMT
,CORP_CATG
,CORP_SUB_CATG
,INDSTY_CLASSF_CD
,INDSTY_CLASSF_NM
,BUS_CAT_CD
,BUS_CAT_NM
,CONTRACT_START_DT
,CONTRACT_END_DT
,DISC_CD
,DISC_NM
,DISC_PCT
,ORG_GRP_CD
,EDW_ORG_PARTY_ID
,BUSINESS_DATE 
)
SELECT CORP.ORG_PARTY_ID AS ORG_PARTY_ID
      ,CORP.ORG_NM AS ORG_NM
      ,CORP.CCS_AGENT_CD AS AGENT_CD
      ,CORP.CCS_AGENT_NM AS AGENT_NM
      ,CORP.CCS_CHIEF_CD AS CHIEF_CD
      ,CORP.CCS_CHIEF_NM AS CHIEF_NM
      ,CORP.SLMN_CD AS SLMN_CD
      ,CORP.SLMN_NM AS SLMN_NM
      ,CORP.SLTM_CD AS SLTM_CD
      ,CORP.SLTM_NM AS SLTM_NM
      ,CORP.CORP_CSTP_NM AS CORP_SRVC
      ,CAST(CORP.CORP_SGMT_NM AS CHAR(50)) AS CORP_SGMT
      ,CORP.CORP_CATG AS CORP_CATG
      ,CORP.CORP_SUB_CATG AS CORP_SUB_CATG
      ,CORP.SUB_BUS_TYPE_CD AS INDSTY_CLASSF_CD
      ,CORP.SUB_BUS_TYPE_NM AS INDSTY_CLASSF_NM
      ,CORP.BUS_TYPE_CD AS BUS_CAT_CD
      ,CORP.BUS_TYPE_NM AS BUS_CAT_NM
      ,null AS CONTRACT_START_DT
      ,null AS CONTRACT_END_DT
      ,CORP.CORP_DISC_CD AS DISC_CD
      ,CORP.CORP_DISC_DESC AS DISC_NM
      ,null AS DISC_PCT
      ,CORP.CORP_GRP_CD AS ORG_GRP_CD
      ,CORP.CCS_AGENT_CD AS EDW_ORG_PARTY_ID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.CORP_D_MAST_CORP_GROUP CORP

INNER JOIN ( SELECT DISTINCT CC.GRUP_CODE
             FROM   ${DB_COMMON}.SUB_D_KEY_MAP_DAILY KM
             INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST CC
             ON     KM.ACCT_ID = CC.CUST_NUMB 
             WHERE  KM.DAY_ID = '${DATE_DATE}'::DATE
           ) AS CSC
ON  CORP.ORG_PARTY_ID = CSC.GRUP_CODE

WHERE CORP.BUSINESS_DATE = '${DATE_DATE}'::DATE  
;