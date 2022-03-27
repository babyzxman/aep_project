 /*------------------------------------------------------------------------------
-- Script Name    : Export_OB_MNTH_PMT_HIST.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Phornlaphatsiri Viriyakaowna
-- Created Date   : 2016-05-25
-- Change Log :
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header
 SELECT
     'Customer Number'       ,
     'Subscriber Number'     ,
     'Subscriber Status'     ,
     'First Switch On Date'  ,
     'Invoice Number'        ,
     'Settlement Date'       ,
     'Settlement Amount'     ,
     'Company Code'          ,
     'Current Switch On Date',
     'DTAC Customer Number'  ,
     'Customer Type'         ,
     'Transaction Date'
 ;

--Data
SELECT
	COALESCE(CAST(CUST_NUMB AS VARCHAR(255)),'') AS CUST_NUMB
	,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'') AS SUBR_NUMB
	,COALESCE(CAST(SBSCRPN_STAT_CD AS VARCHAR(255)),'') AS SBSCRPN_STAT_CD	
	,COALESCE(CAST(TO_CHAR(CAST(FRST_SWON_DT AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS FRST_SWON_DT
	,COALESCE(CAST(INV_NUM AS VARCHAR(255)),'') AS INV_NUM
	,COALESCE(CAST(TO_CHAR(CAST(STMT_DT AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS STMT_DT
	,COALESCE(CAST(TO_CHAR(STMT_AMT,'FM9999999999.90') AS VARCHAR(255)),'') as STMT_AMT
	,COALESCE(CAST(COMP_CD AS VARCHAR(255)),'') AS COMP_CD
	,COALESCE(CAST(TO_CHAR(CAST(CURR_SWON_DT AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS CURR_SWON_DT
	,COALESCE(CAST(PREV_DTAC_CUST_NUMB AS VARCHAR(255)),'') AS PREV_DTAC_CUST_NUMB
	,COALESCE(CAST(ACCT_CLASS_NM AS VARCHAR(255)),'') AS ACCT_CLASS_NM
	,COALESCE(CAST(TO_CHAR(CAST(TRNS_DATE AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') as TRNS_DATE
FROM ${TGTVWDB}.OB_MNTH_PMT_HIST OB
WHERE OB.FRST_SWON_DT BETWEEN ADD_MONTHS(TO_CHAR(('${G_MNTH}' || '01' )::DATE,'YYYYMMDD')::DATE,-12)  
AND ADD_MONTHS(TO_CHAR(('${G_MNTH}' || '01' )::DATE,'YYYYMMDD')::DATE,1) -1;
