/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_FUP_POSTPAID_M.sql
-- Description    : export file to landing zone for contextual marketing
-- Script Author  : 
-- Created Date   : 2019-11-14
-- Change Log :
-----------------------------------------------------------------------------*/

SELECT	CAST(SL.SUBR_ID AS BIGINT)
		, COALESCE(CAST(FUP.SENDDATE AS VARCHAR(19)),'') AS SENDDATE
		
FROM ${TGTVDB}.IM_CBS_CDR_OSYLOWBAL  AS FUP
LEFT OUTER  JOIN ${TGTVDB}.SBSCRPN_LOGIC AS SL
ON FUP.MSISDN =  SL.MSISDN
AND  FUP.SENDDATE BETWEEN SL.SBSCRPN_START_DT AND SBSCRPN_END_DT
WHERE FUP.THRESHOLDX IN ( 0 , 1)
AND    FUP.ACCOUNT_TYPE IN ( '9250', '9251','9252','9465','9471','9369','9264','9253','9257','9371','9381')
AND CAST(FUP.SENDDATE AS DATE) BETWEEN ADD_MONTHS(LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')),-1)+1  AND LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD'));