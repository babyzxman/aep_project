/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_D_ADDRESS_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_D_ADDRESS.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  Subscription Account
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_D_ADDRESS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  ${DB_BASE}
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Kanokwan R.        25-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_D_KEY_MAP_DAILY
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_KEY_MAP_DAILY ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT ACCT_ID
      ,PARTY_ID
FROM  ${DB_TRG}.SUB_D_KEY_MAP_DAILY 
WHERE DAY_ID = '${DATE_DATE}'::DATE ; 

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_ACCT_CUST_PARTY_ADDR
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_ACCT_CUST_PARTY_ADDR ON COMMIT PRESERVE ROWS AS 
( SELECT NULL AS ADDR_ID
      ,ADDR_TYP
      ,ACCT_CTGRY
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,REGN_CD
      ,REGN_NM
      ,CNTRY_CD
      ,CNTRY_NM
	  ,ACCT_ID

FROM ${DB_BASE}.DWR_ACCT_BILLING_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT
UNION
SELECT NULL AS ADDR_ID
      ,ADDR_TYP
      ,ACCT_CTGRY
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,REGN_CD
      ,REGN_NM
      ,CNTRY_CD
      ,CNTRY_NM
	  ,ACCT_ID

FROM ${DB_BASE}.DWR_ACCT_DUAL_BILLING_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT )
UNION
( SELECT NULL AS ADDR_ID
      ,ADDR_TYP
      ,ACCT_CTGRY
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,REGN_CD
      ,REGN_NM
      ,CNTRY_CD
      ,CNTRY_NM
	  ,ACCT_ID

FROM ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT
UNION
SELECT NULL AS ADDR_ID
      ,ADDR_TYP
      ,ACCT_CTGRY
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,REGN_CD
      ,REGN_NM
      ,CNTRY_CD
      ,CNTRY_NM
	  ,ACCT_ID

FROM ${DB_BASE}.DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT )
;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_DIM_ADDRESS
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_DIM_ADDRESS ON COMMIT PRESERVE ROWS AS 
SELECT KEY_MAP.*
      ,ACCT_CUST.ADDR_ID AS ADDR_ID
      ,ACCT_CUST.ADDR_TYP AS ADDR_TYPE
      ,ACCT_CUST.ACCT_CTGRY AS ACCT_CTGRY
      ,ACCT_CUST.ADDR_LINE1 AS ADDR_LN_1
      ,ACCT_CUST.ADDR_LINE2 AS ADDR_LN_2
      ,ACCT_CUST.ADDR_LINE3 AS ADDR_LN_3
      ,ACCT_CUST.AMPR_CD AS AMPHUR_CD
      ,ACCT_CUST.AMPR_NM AS AMPHUR_NM
      ,ACCT_CUST.PVNC_CD AS PROVNC_CD
      ,ACCT_CUST.PVNC_NM AS PROVNC_NM
      ,ACCT_CUST.PSTL_CD AS PSTL_CD
      ,ACCT_CUST.REGN_CD AS REGION_CD
      ,ACCT_CUST.REGN_NM AS REGION_NM
      ,ACCT_CUST.CNTRY_CD AS CNTRY_CD
      ,ACCT_CUST.CNTRY_NM AS CNTRY_NM
	  ,NULL AS TMBN_CD 
      ,NULL AS TMBN_NM 

FROM TEMP_SUB_D_KEY_MAP_DAILY KEY_MAP

INNER JOIN TEMP_ACCT_CUST_PARTY_ADDR ACCT_CUST
ON KEY_MAP.ACCT_ID = ACCT_CUST.ACCT_ID ;

/* CREATE TABLE ${DB_TRG}.SUB_D_ADDRESS 
(  ACCT_ID INTEGER
  ,PARTY_ID INTEGER
  ,ADDR_ID VARCHAR(8)
  ,ADDR_TYPE VARCHAR(20)
  ,ACCT_CTGRY VARCHAR(8) 
  ,ADDR_LINE1 VARCHAR(320)
  ,ADDR_LINE2 VARCHAR(320)
  ,ADDR_LINE3 VARCHAR(8)
  ,AMPHUR_CD VARCHAR(80) 
  ,AMPHUR_DESC VARCHAR(160)
  ,PROVINCE_CD VARCHAR(8) 
  ,PROVINCE_DESC VARCHAR(160)
  ,POSTCODE_CD VARCHAR(32)
  ,REGION_CD VARCHAR(8)
  ,REGION_DESC VARCHAR(8)
  ,COUNTRY_CD VARCHAR(32)
  ,COUNTRY_DESC VARCHAR(120)
  ,BUSINESS_DATE DATE
  ,EXECUTION_ID integer
  ,PROCESS_NAME varchar(600)
  ,DW_LAST_UPDATE_TIME timestamp(0)
) ; */


/* -------------------------------------------------------------
 --TRUNCATE => SUB_D_ADDRESS
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => SUB_D_ADDRESS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,PARTY_ID
,ADDR_ID
,ADDR_TYPE
,ACCT_CTGRY
,ADDR_LINE1
,ADDR_LINE2
,ADDR_LINE3
,AMPHUR_CD
,AMPHUR_DESC
,PROVINCE_CD
,PROVINCE_DESC
,POSTCODE_CD
,REGION_CD
,REGION_DESC
,COUNTRY_CD
,COUNTRY_DESC
,BUSINESS_DATE
)
SELECT ACCT_ID
      ,PARTY_ID
      ,ADDR_ID
      ,ADDR_TYPE
      ,ACCT_CTGRY
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPHUR_CD
      ,AMPHUR_DESC
      ,PROVINCE_CD
      ,PROVINCE_DESC
      ,POSTCODE_CD
      ,REGION_CD
      ,REGION_DESC
      ,COUNTRY_CD
      ,COUNTRY_DESC
      ,'${DATE_DATE}'::date AS BUSINESS_DATE 
	  
FROM TEMP_SUB_D_ADDRESS ;
