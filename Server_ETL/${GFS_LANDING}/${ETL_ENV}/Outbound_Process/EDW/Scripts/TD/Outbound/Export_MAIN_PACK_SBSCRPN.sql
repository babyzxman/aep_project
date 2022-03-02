/*------------------------------------------------------------------------------
-- Script Name    : Export_MAIN_PACK_SBSCRPN.sql
-- Description    : export file to landing zone for contextual marketing
-- Script Author  : 
-- Created Date   : 2019-11-14
-- Change Log :
-----------------------------------------------------------------------------*/


SELECT
	TO_CHAR(LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')),'YYYYMM') G_MNTH,
	CAST(SL.SUBR_ID AS BIGINT) AS SUBR_ID,
	A.PKG_CD,
	A.PKG_NM,
	CAST(A.PKG_START_DT AS VARCHAR)||'.000000' AS PKG_START_DT,
	CAST(A.PKG_END_DT AS VARCHAR)||'.000000' AS PKG_END_DT,
	A.ACCT_TYPE_NM
FROM ${TGTVDB}.DIM_PKG_MAIN A
INNER JOIN ${TGTVDB}.SBSCRPN_LOGIC SL
	ON A.SBSCRPN_ID = SL.CURR_SBSCRPN_ID AND (A.PKG_START_DT < A.PKG_END_DT)
WHERE 
	(
		A.PKG_END_DT IS NULL OR CAST(A.PKG_END_DT AS DATE) > LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')) 
		OR (CAST(A.PKG_END_DT AS DATE) BETWEEN TO_DATE('${BUSINESSDATE}','YYYY-MM-DD') AND LAST_DAY(TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')))
	)
	AND (CAST(A.PKG_START_DT AS DATE) <=  TO_DATE('${BUSINESSDATE}','YYYY-MM-DD')) 
	AND (A.PKG_START_DT < A.PKG_END_DT) ;
