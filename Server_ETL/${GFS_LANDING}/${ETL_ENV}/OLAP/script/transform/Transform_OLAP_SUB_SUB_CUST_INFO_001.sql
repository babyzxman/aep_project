/***********************************************************************
#######################################################################
#
#  Project    :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_CUST_INFO_001.sql
#  Team  :  BI
#  
#  --------------------------------------------------------------------
#  Purpose    :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.CUST_INFO
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
# ${DB_RUNNING}  =  VERTICA
# ${DB_STAGE}    =  DTPVTT
# ${DB_ODS} =  DTPVTO
# ${DB_AGG} =  DTPVTA
# ${DB_TRG} =  DTPVTC
# ${DB_COMMON}   =  DTPVTC
# ${DB_BASE} =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By  Date  Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	  02-10-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.CUST_INFO
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT SUB_CUST.PARTY_ID AS PARTY_ID
,cast(SUB_CUST.CUST_INDIV_ORG_FLAG as int) AS CUST_INDIV_ORG_FLAG
,SUB_CUST.CUST_TITLE_NM      AS CUST_TITLE_NM
,SUB_CUST.CUST_FIRST_NM      AS CUST_FRST_NM
,SUB_CUST.CUST_LAST_NM       AS CUST_LST_NM
,SUB_CUST.CUST_LANG_TYPE     AS LANG_TYPE_CD
,SUB_CUST.CUST_IDFCN_TYPE_CD    AS PARTY_IDFCN_TYPE_CD
,SUB_CUST.CUST_IDFCN_NUM     AS PARTY_IDFCN_NUM
,SUB_CUST.INDIV_ORG_TYPE     AS CUST_GNDR_TYPE_CD
,SUB_CUST.CUST_BIRTH_DT      AS CUST_BIRTH_DT
,SUB_CUST.NATLT_DEMOG_CD AS NATLT_DEMOG_CD
,NULL AS NATLT_DEMOG_VAL_CD
,SUB_CUST.MARITAL_DEMOG_CD AS MARITAL_DEMOG_CD
,NULL AS MARITAL_DEMOG_VAL_CD
,SUB_CUST.SALARY_DEMOG_CD AS SALARY_DEMOG_CD
,NULL AS SALARY_DEMOG_VAL_CD
,SUB_CUST.OCCP_DEMOG_CD AS OCCP_DEMOG_CD
,SUB_CUST.OCCP_DEMOG_VAL_CD AS OCCP_DEMOG_VAL_CD
,SUB_CUST.CHILD_DEMOG_CD AS CHILD_DEMOG_CD
,NULL AS CHILD_DEMOG_VAL_CD
,SUB_CUST.FAML_DEMOG_CD AS FAML_DEMOG_CD
,NULL AS FAML_DEMOG_VAL_CD
,SUB_CUST.ADDR_LINE1 AS ADDR_LN_1_TXT
,SUB_CUST.ADDR_LINE2 AS ADDR_LN_2_TXT
,SUB_CUST.ADDR_LINE3 AS ADDR_LN_3_TXT
,Null AS TMBN_ID
,SUB_CUST.AMPHUR_CD AS AMPHUR_ID
,SUB_CUST.PROVINCE_CD AS PROVNC_ID
,SUB_CUST.POSTCODE_CD AS PSTL_ID
,SUB_CUST.HOME_TEL   AS CUST_HOME_TEL
,SUB_CUST.HOME_FAX   AS CUST_HOME_FAX
,SUB_CUST.OFFC_TEL   AS CUST_OFFC_TEL
,SUB_CUST.OFFC_FAX   AS CUST_OFFC_FAX
,SUB_CUST.EMAIL AS CUST_EMAIL
,cast(SUB_CUST.CUST_CRDT_DT as timestamp) AS CUST_CRDT_DT
,SUB_CUST.ORG_PARTY_ID AS CORP_GRP_ID
,NULL as CUST_CRTD_DT 
,NULL as CUST_CRTD_BY_CD 
,NULL as CUST_CRTD_BY_NM
,NULL as EDW_CORP_GRP_ID
,NULL as EDW_TMBN_ID
,NULL as EDW_AMPHUR_ID
,NULL as EDW_PROVNC_ID
,NULL as EDW_PSTL_ID
,NULL as EDW_PARTY_IDFCN_TYPE_CD
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DATE
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS REC_END_DATE
,'0' AS REC_DELETED_FLAG
,'0' AS CTL_ID
,NULL AS INS_PROC_NAME
,NULL AS INS_TXF_BATCHID
,NULL AS UPD_PROC_NAME
,NULL AS UPD_TXF_BATCHID
,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM DTPVTC.SUB_D_PROFILE_CUSTOMER_PARTY_DAILY SUB_CUST WHERE DAY_ID = '${DATE_DATE}'::DATE)































