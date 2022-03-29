/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_D_ACCOUNT_INDIV_DEMO_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_D_ACCOUNT_INDIV_DEMO.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan C.
#  Description     :  Subscription account individual demo
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_D_ACCOUNT_INDIV_DEMO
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
#  1.0        Kanokwan R.        14-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_D_KEY_MAP_DAILY
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_KEY_MAP_DAILY ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT ACCT_ID
      ,PARTY_ID
FROM  ${DB_TRG}.SUB_D_KEY_MAP_DAILY 
WHERE DAY_ID = '${DATE_DATE}'::DATE; 

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DWR_CCB_CS_CUST
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_DWR_CCB_CS_CUST ON COMMIT PRESERVE ROWS AS 
SELECT KEY_MAP.ACCT_ID AS ACCT_ID
      ,KEY_MAP.PARTY_ID AS PARTY_ID
      ,CASE WHEN CS_CUST.GRUP_CODE = 0 AND CS_CUST.ID_TYPE <> '03' THEN 'INDIV'
            WHEN CS_CUST.GRUP_CODE <> 0 OR (CS_CUST.GRUP_CODE = 0 AND CS_CUST.ID_TYPE = '03') THEN 'ORG'
       END AS CUST_TYPE_CD      
      ,CS_CUST.NTNT_CODE AS NATLT
      ,CS_CUST.MARL_STTS AS MARITAL_STTS
      ,CS_CUST.SALR_LEVL AS SALARY_LV      
      ,CS_CUST.OCCP_CODE AS OCCP_CD
      ,CS_CUST.CHLD AS CHILD_AMT
      ,CS_CUST.FAML_MEMB AS FAML_MBR_AMT

FROM TEMP_SUB_D_KEY_MAP_DAILY KEY_MAP

INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST 
ON KEY_MAP.ACCT_ID = CS_CUST.CUST_NUMB 
AND GRUP_CODE = 0 
AND ID_TYPE <> '03';

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DIM_CCB_CS_OCPT 
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_DIM_CCB_CS_OCPT ON COMMIT PRESERVE ROWS AS 
SELECT CS_CUST.CUST_NUMB AS CUST_NUMB     
      ,CS_CUST.OCCP_CODE AS OCCP_CODE
      ,CS_OCCP.OCCP_DESC AS OCCP_DESC
      ,CS_OCCP.OCCP_TYPE AS OCCP_TYPE
      ,CS_OCPT.OCPT_DESC AS OCCP_TYPE_DESC 
      ,CS_OCPT.OCCP_TYPE AS OCCP_TYPE_CODE
	  
FROM ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST

INNER JOIN ${DB_ODS}.DIM_CCB_CS_OCCP CS_OCCP
ON CS_CUST.OCCP_CODE = CS_OCCP.OCCP_CODE
AND CS_CUST.FILE_DATE = CS_OCCP.FILE_DATE

INNER JOIN ${DB_ODS}.DIM_CCB_CS_OCPT CS_OCPT
ON CS_OCCP.OCCP_TYPE = CS_OCPT.OCCP_TYPE
AND CS_OCCP.FILE_DATE = CS_OCPT.FILE_DATE

WHERE GRUP_CODE = 0 
AND   ID_TYPE <> '03';

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DWR_CCB_CS_CUST_T1
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_DWR_CCB_CS_CUST_T1 ON COMMIT PRESERVE ROWS AS 
SELECT CS_CUST.*
      ,CS_OCPT_T1.OCCP_DESC AS OCCP
      ,CS_OCPT_T1.OCCP_TYPE_DESC AS OCCP_TYPE
      ,CS_OCPT_T1.OCCP_TYPE_CODE AS OCCP_TYPE_CD
	  
FROM TEMP_DWR_CCB_CS_CUST CS_CUST

LEFT JOIN TEMP_DIM_CCB_CS_OCPT CS_OCPT_T1 
ON CS_CUST.ACCT_ID = CS_OCPT_T1.CUST_NUMB ;

/* -------------------------------------------------------------
 --Insert/Update => SUB_D_ACCOUNT_INDIV_DEMO
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,PARTY_ID
,CUST_TYPE_CD      
,NATLT
,MARITAL_STTS
,SALARY_LV
,OCCP_TYPE
,OCCP_TYPE_CD
,OCCP
,OCCP_CD
,CHILD_AMT
,FAML_MBR_AMT
,BUSINESS_DATE
)
SELECT ACCT_ID
      ,PARTY_ID
      ,CUST_TYPE_CD      
      ,NATLT
      ,MARITAL_STTS
      ,SALARY_LV
      ,OCCP_TYPE
      ,OCCP_TYPE_CD
      ,OCCP
      ,OCCP_CD
      ,CHILD_AMT
      ,FAML_MBR_AMT
      ,'${DATE_DATE}'::date AS BUSINESS_DATE 
	  
FROM TEMP_DWR_CCB_CS_CUST_T1 ;

