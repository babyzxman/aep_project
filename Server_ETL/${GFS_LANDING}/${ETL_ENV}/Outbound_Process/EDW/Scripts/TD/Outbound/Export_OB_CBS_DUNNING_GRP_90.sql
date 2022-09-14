/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_CBS_DUNNING_GRP_90.sql
-- Description    : export file to landing zone for Dunning
-- Script Author  : Kosin Y.
-- Created Date   : 2020-05-13
-- Change Log :
-- 2016-03-07 : Kosin Y. 			: Initiated  
-- 2022-03-21 : Kosin Y.			  - Exclude Dunning Group BNPL from DeviceLock
--									  - Add List of Dunning Group BNPL
-- 2022-08-31 : Kosin Y.			  - Add DeviceLock_spnd30
------------------------------------------------------------------------------*/


SELECT 'ACCT_ID'
,'N_DUNN_GRP'
,'CRT_BY'
,'SHRT_DESC'
,'OUTB_DTTM'
; 


SELECT 
	 COALESCE(TRIM(CAST(A.ACCT_ID AS VARCHAR(255))),'') AS ACCT_ID
	,COALESCE(TRIM(CAST(A.NEW_ARRRS_PLAN_CD AS VARCHAR(255))),'') AS N_DUNN_GRP
	,COALESCE(TRIM(CAST('BI' AS VARCHAR(255))),'') AS CRT_BY
	,COALESCE(TRIM(CAST('Revised by BI' AS VARCHAR(255))),'') AS SHRT_DESC
	,COALESCE(REPLACE(REPLACE(REPLACE(SUBSTRING(CAST(CURRENT_TIMESTAMP AS VARCHAR),1,19),'-',''),' ',''),':',''),'') AS OUTB_DTTM
FROM ${TGTVDB}.DAIL_KXGD_MOVE_MENT AS A
LEFT JOIN ${TGTVDB}.DAIL_BNPL_MOVE_MENT AS B
	ON A.ACCT_ID = B.ACCT_ID 
	AND B.DAY_ID = DATE '${BUSINESSDATE}'
WHERE A.DAY_ID = DATE '${BUSINESSDATE}'
AND (
		(
			A.MOVE_TYPE = 'move-in' AND A.NEW_ARRRS_PLAN_CD IN ('DeviceLock_spnd7' , 'DeviceLock_spnd16' , 'DeviceLock_spnd40' ,'DeviceLock_spnd30')
			AND B.ACCT_ID IS NULL
			AND A.CURR_ARRRS_PLAN_CD NOT IN ('BNPL_spnd7')
		)
		OR A.MOVE_TYPE = 'move-out' 
)
 

UNION ALL


SELECT 
	 COALESCE(TRIM(CAST(A.ACCT_ID AS VARCHAR(255))),'') AS ACCT_ID
	,COALESCE(TRIM(CAST(A.NEW_ARRRS_PLAN_CD AS VARCHAR(255))),'') AS N_DUNN_GRP
	,COALESCE(TRIM(CAST('BI' AS VARCHAR(255))),'') AS CRT_BY
	,COALESCE(TRIM(CAST('Revised by BI' AS VARCHAR(255))),'') AS SHRT_DESC
	,COALESCE(REPLACE(REPLACE(REPLACE(SUBSTRING(CAST(CURRENT_TIMESTAMP AS VARCHAR),1,19),'-',''),' ',''),':',''),'') AS OUTB_DTTM
FROM ${TGTVDB}.DAIL_BNPL_MOVE_MENT AS A
WHERE A.DAY_ID::DATE = DATE '${BUSINESSDATE}' 
AND A.MOVE_TYPE = 'move-in'

;