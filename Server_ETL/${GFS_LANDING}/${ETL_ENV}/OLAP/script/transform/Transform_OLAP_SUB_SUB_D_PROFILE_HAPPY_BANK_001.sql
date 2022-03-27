/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_D_PROFILE_HAPPY_BANK_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_D_PROFILE_HAPPY_BANK.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan C.
#  Description     :  Subscription Account
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_D_PROFILE_HAPPY_BANK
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
#  1.0        Kanokwan R.        25-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_SUB_D_PROFILE_HAPPY_BANK
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_PROFILE_HAPPY_BANK ON COMMIT PRESERVE ROWS AS 
SELECT CS_PMPT.SBSCRPN_ID AS SBSCRPN_ID
      ,CS_PMPT.SUBR_NUMB AS MSISDN
      ,CS_CUST.DATE_OF_BRTH AS BIRTH_DATE
      ,CS_PMPT.STRT_DTTM AS REGS_DATE
      ,COALESCE(CS_PMPT.END_DTTM,CAST('9999-12-31' AS DATE)) AS EXPR_DATE
      ,NULL AS CHNL_ID
      ,CASE WHEN CS_PMPT.CRTD_BY IN ('ESERVICE' , 'IVR1020' , 'USSD280' , 'IVR1678' , 'IVROB1020') THEN CS_PMPT.CRTD_BY 
	   ELSE 'CCB' END AS CHNL_NM
      ,NULL AS PT_LOCTR_ID
      ,PARTY_ADDR.ADDR_LINE1 AS ADDR
      ,PARTY_ADDR.PVNC_CD AS PROVNC_ID
      ,PARTY_ADDR.PVNC_NM AS PROVNC_NM
      ,NULL AS PSTL_ID
      ,PARTY_ADDR.PSTL_CD AS PSTL_CD
      ,PARTY_ADDR.CNTRY_CD AS CNTRY_ID
      ,PARTY_ADDR.CNTRY_NM AS CNTRY_NM
      ,CS_CUST.EMAL_ADDR AS EMAIL_ADDR
      ,NULL AS OTHR_TELP_NUMB
      ,CS_CUST.COMP_CODE AS COMP_CD
	  
FROM  ${DB_BASE}.DWR_CCB_CS_PMPT_RWRD CS_PMPT

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
ON CS_CUST.CUST_NUMB = CS_PMPT.CUST_NUMB

LEFT JOIN ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST PARTY_ADDR
ON PARTY_ADDR.ACCT_ID = CS_PMPT.CUST_NUMB
; 

/* CREATE TABLE DTPVTC.SUB_D_PROFILE_HAPPY_BANK
(
    SBSCRPN_ID int,
    MSISDN varchar(30),
    BIRTH_DATE date,
    REGS_DATE date,
    EXPR_DATE date,
    CHNL_ID varchar(255),
    CHNL_NM varchar(180),
    PT_LOCTR_ID int,
    ADDR varchar(3000),
    PROVNC_ID int,
    PROVNC_NM varchar(150),
    PSTL_ID varchar(8),
    PSTL_CD int,
    CNTRY_ID int,
    CNTRY_NM varchar(150),
    EMAIL_ADDR varchar(200),
    OTHR_TELP_NUMB varchar(200),
    COMP_CD varchar(2),
   ,BUSINESS_DATE DATE
   ,EXECUTION_ID integer
   ,PROCESS_NAME varchar(600)
   ,DW_LAST_UPDATE_TIME timestamp(0)
) ; 
*/

/* -------------------------------------------------------------
 --TRUNCATE => SUB_D_PROFILE_HAPPY_BANK
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => SUB_D_PROFILE_HAPPY_BANK
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SBSCRPN_ID
,MSISDN
,BIRTH_DATE
,REGS_DATE
,EXPR_DATE
,CHNL_ID
,CHNL_NM
,PT_LOCTR_ID
,ADDR
,PROVNC_ID
,PROVNC_NM
,PSTL_ID
,PSTL_CD
,CNTRY_ID
,CNTRY_NM
,EMAIL_ADDR
,OTHR_TELP_NUMB
,COMP_CD
,BUSINESS_DATE
)
SELECT SBSCRPN_ID
      ,MSISDN
      ,BIRTH_DATE
      ,REGS_DATE
      ,EXPR_DATE
      ,CHNL_ID
      ,CHNL_NM
      ,PT_LOCTR_ID
      ,ADDR
      ,PROVNC_ID
      ,PROVNC_NM
      ,PSTL_ID
      ,PSTL_CD
      ,CNTRY_ID
      ,CNTRY_NM
      ,EMAIL_ADDR
      ,OTHR_TELP_NUMB
      ,COMP_CD
      ,'${DATE_DATE}'::date AS BUSINESS_DATE 
	  
FROM TEMP_SUB_D_PROFILE_HAPPY_BANK ;

