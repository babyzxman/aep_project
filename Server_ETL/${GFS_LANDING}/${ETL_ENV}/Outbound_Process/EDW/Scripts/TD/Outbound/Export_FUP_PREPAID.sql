/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_FUP_PREPAID_M.sql
-- Description    : export file to landing zone for contextual marketing
-- Script Author  : 
-- Created Date   : 2019-11-14
-- Change Log :
-----------------------------------------------------------------------------*/

SELECT	CAST(SL.SUBR_ID AS BIGINT)
, COALESCE(CAST(FUP.SENDDATE AS VARCHAR(19)),'') AS SENDDATE
FROM ${DB_ODS}.DWO_CBS_CDR_SYLOWBAL  AS FUP  
-- ${TGTVDB}.IM_CBS_CDR_SYLOWBAL
INNER   JOIN ${TGTVDB}.SBSCRPN_LOGIC AS SL
ON    FUP.MSISDN =  SL.MSISDN
AND  FUP.SENDDATE BETWEEN SL.SBSCRPN_START_DT AND SBSCRPN_END_DT
WHERE FUP.THRESHOLDX IN ( 0 , 1)
AND FUP.ACCOUNT_TYPE BETWEEN '8000' AND '8199'
AND CAST(FUP.SENDDATE AS DATE) BETWEEN ADD_MONTHS(LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')),-1)+1  AND LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD'));

