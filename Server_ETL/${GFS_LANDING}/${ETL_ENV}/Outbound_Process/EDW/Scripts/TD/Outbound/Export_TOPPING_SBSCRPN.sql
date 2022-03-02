/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_TOPPING_SBSCRPN.sql
-- Description    : export file to landing zone for contextual marketing
-- Script Author  : 
-- Created Date   : 2019-11-14
-- Change Log :
-- 2021-05-21     : Sunisa N.      : Flexy Project : Modify condition for support DIY package
-----------------------------------------------------------------------------*/


SELECT TO_CHAR(LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')),'YYYYMM') as G_MNTH
      ,CAST (SL.SUBR_ID AS BIGINT) AS SUBR_ID
	  , A.PKG_CD
	  , A.PKG_NM
	  , A.PKG_START_DT
	  , A.PKG_END_DT
	  , A.ACCT_TYPE_NM
FROM ${TGTVDB}.DIM_PKG_SPLMNTRY A
INNER JOIN 
( 
	SELECT PKG_CD ,PKG_SNRO_ID
	--FROM ${TGTVDB}.DIM_PROD 
        FROM ${TGTVDB}.DIM_PROD_DIY
	WHERE PROD_CAT = 'DATA' 
	AND PROD_CLASS_TYPE = 'ADDITIONAL PACKAGE PLAN' 
	GROUP BY 1,2
) B
ON  A.PKG_CD = B.PKG_CD
AND A.PKG_SNRO_ID = B.PKG_SNRO_ID
INNER JOIN ${TGTVDB}.SBSCRPN_LOGIC SL
ON A.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
WHERE 
(A.PKG_END_DT IS NULL OR CAST(A.PKG_END_DT AS DATE) > LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')) 
 OR (CAST(A.PKG_END_DT AS DATE) BETWEEN TO_DATE('${BUSINESSDATE}','YYYY-MM-DD') AND LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD'))))
AND (CAST(A.PKG_START_DT AS DATE) <=  TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')) AND (A.PKG_START_DT <> A.PKG_END_DT);

