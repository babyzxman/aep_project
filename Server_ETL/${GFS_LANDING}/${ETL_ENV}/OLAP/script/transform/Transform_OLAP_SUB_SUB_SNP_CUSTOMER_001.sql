/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_SNP_CUSTOMER_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTA.SNP_CUSTOMER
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
#  1.0		Krailas S.	           21-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTA.SNP_CUSTOMER
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} ( 
DAY_ID,
 PARTY_ID,
 ORG_PARTY_ID,
 CUST_TYPE_CD,
 CUST_TYPE_NM,
 CUST_TITLE_NM,
 CUST_FIRST_NM,
 CUST_LAST_NM,
 CUST_LANG_TYPE,
 CUST_IDFCN_SRC_TYPE_CD,
 CUST_IDFCN_TYPE_NM,
 CUST_IDFCN_NUM,
 CUST_BIRTH_DT,
 INDIV_ORG_TYPE,
 INDIV_ORG_TYPE_NM,
 REGL_ADDR_ID,
 HOME_TEL,
 HOME_FAX,
 OFFC_TEL,
 OFFC_FAX,
 EMAIL,
 SWTCH_ON_DT,
 FRST_ACTVE_ACCT_CRTD_DT,
 EDW_ORG_PARTY_ID,
 BUSINESS_DATE
)
SELECT SNP_CUS.DAY_ID             AS DAY_ID
      ,SNP_CUS.PARTY_ID::INT      AS PARTY_ID
      ,SNP_CUS.ORG_PARTY_ID       AS ORG_PARTY_ID  
      ,SNP_CUS.CUST_TYPE_CD       AS CUST_TYPE_CD   
      ,SNP_CUS.CUST_TYPE_NM       AS CUST_TYPE_NM   
      ,SNP_CUS.CUST_TITLE_NM      AS CUST_TITLE_NM  
      ,SNP_CUS.CUST_FIRST_NM      AS CUST_FIRST_NM  
      ,SNP_CUS.CUST_LAST_NM       AS CUST_LAST_NM   
      ,SNP_CUS.CUST_LANG_TYPE     AS CUST_LANG_TYPE
      ,SNP_CUS.CUST_IDFCN_TYPE_CD AS CUST_IDFCN_SRC_TYPE_CD 
      ,SNP_CUS.CUST_IDFCN_TYPE_NM AS CUST_IDFCN_TYPE_NM
      ,SNP_CUS.CUST_IDFCN_NUM     AS CUST_IDFCN_NUM 
      ,SNP_CUS.CUST_BIRTH_DT      AS CUST_BIRTH_DT  
      ,SNP_CUS.INDIV_ORG_TYPE     AS INDIV_ORG_TYPE 
      ,SNP_CUS.INDIV_ORG_TYPE_NM  AS INDIV_ORG_TYPE_NM 
      ,NULL       AS REGL_ADDR_ID   
      ,SNP_CUS.HOME_TEL           AS HOME_TEL  
      ,SNP_CUS.HOME_FAX           AS HOME_FAX  
      ,SNP_CUS.OFFC_TEL           AS OFFC_TEL  
      ,SNP_CUS.OFFC_FAX           AS OFFC_FAX  
      ,SNP_CUS.EMAIL              AS EMAIL
      ,SNP_CUS.SWTCH_ON_DT        AS SWTCH_ON_DT 
      ,SNP_CUS.FRST_ACTVE_ACCT_CRTD_DT AS FRST_ACTVE_ACCT_CRTD_DT
      ,NULL::int                  AS EDW_ORG_PARTY_ID
      ,'${DATE_DATE}'::DATE       AS BUSINESS_DATE

FROM ${DB_TRG}.SUB_D_PROFILE_CUSTOMER_PARTY_DAILY SNP_CUS
WHERE DAY_ID = '${DATE_DATE}'::DATE ;