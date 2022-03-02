/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_MNTH_INV_HIST.sql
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
    'Bill Period'           ,
    'Invoice Date'          ,
    'Invoice Number'        ,
    'Invoice Amount'        ,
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
	,COALESCE(CAST(SUBR_STTS AS VARCHAR(255)),'') AS SUBR_STTS
	,COALESCE(CAST(TO_CHAR(CAST(FRST_SWON_DT AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS FRST_SWON_DT
	,COALESCE(CAST(BILL_PERD AS VARCHAR(255)),'') AS BILL_PERD
	,COALESCE(CAST(TO_CHAR(CAST(INV_DATE AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS INV_DATE
	,COALESCE(CAST(INV_NUMB AS VARCHAR(255)),'') AS INV_NUMB
	,COALESCE(CAST(INV_AMNT AS VARCHAR(255)),'') AS INV_AMNT
	,COALESCE(CAST(COMP_CD AS VARCHAR(255)),'') AS COMP_CD
	,COALESCE(CAST(TO_CHAR(CAST(SWON_DT AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS CURR_SWON_DT
	,COALESCE(CAST(DTAC_CUST_NUMB AS VARCHAR(255)),'') AS DTAC_CUST_NUMB
	,COALESCE(CAST(CUST_TYPE AS VARCHAR(255)),'') AS CUST_TYPE
	,COALESCE(CAST(TO_CHAR(CAST(TRNS_DATE AS DATE) , 'DD/MM/YYYY') || '' AS VARCHAR(255)),'') AS TRNS_DATE
FROM ${TGTVWDB}.OB_MNTH_INV_HIST OB
WHERE OB.FRST_SWON_DT BETWEEN ADD_MONTHS(TO_CHAR(('${G_MNTH}' || '01' )::DATE,'YYYYMMDD')::DATE,-12)  
AND ADD_MONTHS(TO_CHAR(('${G_MNTH}' || '01' )::DATE,'YYYYMMDD')::DATE,1) -1;
