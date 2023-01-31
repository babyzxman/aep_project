/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_ADDRESS_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DIM_ADDRESS.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan C.
#  Description     :  Subscription Account
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_ADDRESS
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
#  1.0        Kanokwan R.        07-10-2020       Initial Version
#  2.0        Weerasak M.        30-01-2023       ADDR_LN_3 change value from '-99' to NULL
#  ---------------------------------------------------------------------
########################################################################*/
/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_D_KEY_MAP_DAILY
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_KEY_MAP_DAILY ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT ACCT_ID

FROM  ${DB_COMMON}.SUB_D_KEY_MAP_DAILY 
WHERE DAY_ID = '${DATE_DATE}'::DATE ; 

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_ACCT_CUST_PARTY_ADDR
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_ACCT_CUST_PARTY_ADDR ON COMMIT PRESERVE ROWS AS 
( SELECT ACCT_ID     AS ACCT_ID
        ,ADDR_TYP    AS ADDR_TYP
        ,ACCT_CTGRY  AS ACCT_CTGRY
        ,ADDR_LINE1  AS ADDR_LINE1
        ,ADDR_LINE2  AS ADDR_LINE2
        ,ADDR_LINE3  AS ADDR_LINE3
        ,CNTRY_CD    AS CNTRY_CD
        ,CNTRY_NM    AS CNTRY_NM
        ,AMPR_CD     AS AMPR_CD
        ,AMPR_NM     AS AMPR_NM
        ,PVNC_CD     AS PVNC_CD
        ,PVNC_NM     AS PVNC_NM
        ,PSTL_CD     AS PSTL_CD
        ,REGN_CD     AS REGN_CD
        ,REGN_NM     AS REGN_NM

FROM ${DB_BASE}.DWR_ACCT_BILLING_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT
UNION
SELECT ACCT_ID      AS ACCT_ID
      ,ADDR_TYP     AS ADDR_TYP
      ,ACCT_CTGRY   AS ACCT_CTGRY
      ,ADDR_LINE1   AS ADDR_LINE1
      ,ADDR_LINE2   AS ADDR_LINE2
      ,ADDR_LINE3   AS ADDR_LINE3
      ,CNTRY_CD     AS CNTRY_CD
      ,CNTRY_NM     AS CNTRY_NM
      ,AMPR_CD      AS AMPR_CD
      ,AMPR_NM      AS AMPR_NM
      ,PVNC_CD      AS PVNC_CD
      ,PVNC_NM      AS PVNC_NM
      ,PSTL_CD      AS PSTL_CD
      ,REGN_CD      AS REGN_CD
      ,REGN_NM      AS REGN_NM

FROM ${DB_BASE}.DWR_ACCT_DUAL_BILLING_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT )
UNION
( SELECT ACCT_ID     AS ACCT_ID
        ,CASE WHEN ADDR_TYP = '01' OR ADDR_TYP = 'Legal Address' THEN 'LEGAL ADDRESS' ELSE '' END AS ADDR_TYP
        ,ACCT_CTGRY  AS ACCT_CTGRY
        ,ADDR_LINE1  AS ADDR_LINE1
        ,ADDR_LINE2  AS ADDR_LINE2
        ,ADDR_LINE3  AS ADDR_LINE3
        ,CNTRY_CD    AS CNTRY_CD
        ,CNTRY_NM    AS CNTRY_NM
        ,AMPR_CD     AS AMPR_CD
        ,AMPR_NM     AS AMPR_NM
        ,PVNC_CD     AS PVNC_CD
        ,PVNC_NM     AS PVNC_NM
        ,PSTL_CD     AS PSTL_CD
        ,REGN_CD     AS REGN_CD
        ,REGN_NM     AS REGN_NM
	  
FROM ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT
UNION
SELECT ACCT_ID    AS ACCT_ID
      ,CASE WHEN ADDR_TYP = '01' OR ADDR_TYP = 'Legal Address' THEN 'LEGAL ADDRESS' ELSE '' END AS ADDR_TYP
      ,ACCT_CTGRY AS ACCT_CTGRY
      ,ADDR_LINE1 AS ADDR_LINE1
      ,ADDR_LINE2 AS ADDR_LINE2
      ,ADDR_LINE3 AS ADDR_LINE3
      ,CNTRY_CD   AS CNTRY_CD
      ,CNTRY_NM   AS CNTRY_NM
      ,AMPR_CD    AS AMPR_CD
      ,AMPR_NM    AS AMPR_NM
      ,PVNC_CD    AS PVNC_CD
      ,PVNC_NM    AS PVNC_NM
      ,PSTL_CD    AS PSTL_CD
      ,REGN_CD    AS REGN_CD
      ,REGN_NM    AS REGN_NM
	  
FROM ${DB_BASE}.DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST
WHERE '${DATE_DATE}'::DATE BETWEEN RCRD_STRT_DT AND RCRD_END_DT )
;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_DIM_ADDRESS
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_DIM_ADDRESS ON COMMIT PRESERVE ROWS AS 
SELECT CAST(KEY_MAP.ACCT_ID AS INT) AS ADDR_ID
      ,ACCT_CUST.ADDR_TYP   AS ADDR_TYPE
      ,ACCT_CUST.ACCT_CTGRY AS ACCT_CTGRY
      ,ACCT_CUST.ADDR_LINE1 AS ADDR_LN_1
      ,ACCT_CUST.ADDR_LINE2 AS ADDR_LN_2
      ,ACCT_CUST.ADDR_LINE3 AS ADDR_LN_3
      ,ACCT_CUST.CNTRY_CD   AS CNTRY_CD
      ,ACCT_CUST.CNTRY_NM   AS CNTRY_NM
      ,ACCT_CUST.AMPR_CD    AS AMPHUR_CD
      ,ACCT_CUST.AMPR_NM    AS AMPHUR_NM
      ,ACCT_CUST.PVNC_CD    AS PROVNC_CD
      ,ACCT_CUST.PVNC_NM    AS PROVNC_NM
      ,ACCT_CUST.PSTL_CD    AS PSTL_CD
      ,ACCT_CUST.REGN_CD    AS REGION_CD
      ,ACCT_CUST.REGN_NM    AS REGION_NM

FROM TEMP_SUB_D_KEY_MAP_DAILY KEY_MAP

INNER JOIN TEMP_ACCT_CUST_PARTY_ADDR ACCT_CUST
ON KEY_MAP.ACCT_ID = ACCT_CUST.ACCT_ID ;

/* -------------------------------------------------------------
 --Insert/Update => DIM_ADDRESS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ADDR_ID
,ADDR_TYPE
,ACCT_CTGRY
,ADDR_LN_1
,ADDR_LN_2
,ADDR_LN_3
,CNTRY_CD
,CNTRY_NM
,TMBN_CD
,TMBN_NM
,AMPHUR_CD
,AMPHUR_NM
,PROVNC_CD
,PROVNC_NM
,PSTL_CD
,REGION_CD
,REGION_NM
,BUSINESS_DATE
)
SELECT DIM_ADD.ADDR_ID     AS ADDR_ID
      ,DIM_ADD.ADDR_TYPE   AS ADDR_TYPE
      ,DIM_ADD.ACCT_CTGRY  AS ACCT_CTGRY
      ,DIM_ADD.ADDR_LN_1   AS ADDR_LN_1
      ,DIM_ADD.ADDR_LN_2   AS ADDR_LN_2
<<<<<<< HEAD
      ,CASE WHEN DIM_ADD.ADDR_LN_3 = '-99' THEN NULL ELSE DIM_ADD.ADDR_LN_3 END AS ADDR_LN_3
=======
      ,CASE WHEN DIM_ADD.ADDR_LN_3='-99' THEN NULL ELSE DIM_ADD.ADDR_LN_3 END AS ADDR_LN_3
>>>>>>> feature/CR2301007
      ,DIM_ADD.CNTRY_CD    AS CNTRY_CD
      ,DIM_ADD.CNTRY_NM    AS CNTRY_NM
      ,CAST(NULL AS INT)   AS TMBN_CD 
      ,NULL                AS TMBN_NM  
      ,DIM_ADD.AMPHUR_CD   AS AMPHUR_CD
      ,DIM_ADD.AMPHUR_NM   AS AMPHUR_NM
      ,DIM_ADD.PROVNC_CD   AS PROVNC_CD
      ,DIM_ADD.PROVNC_NM   AS PROVNC_NM
      ,DIM_ADD.PSTL_CD     AS PSTL_CD  
      ,DIM_ADD.REGION_CD   AS REGION_CD
      ,DIM_ADD.REGION_NM   AS REGION_NM
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
	  
FROM TEMP_SUB_DIM_ADDRESS DIM_ADD
;