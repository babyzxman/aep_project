/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_CBS_DUNNING_GRP_90.sql
-- Description    : export file to landing zone for Dunning
-- Script Author  : Kosin Y.
-- Created Date   : 2020-05-13
-- Change Log :
-- 2016-03-07 : Kosin Y. 			: Initiated  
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
WHERE A.DAY_ID = DATE '${BUSINESSDATE}'
AND (
	MOVE_TYPE = 'move-in' AND NEW_ARRRS_PLAN_CD IN ('DeviceLock_spnd7' , 'DeviceLock_spnd16' , 'DeviceLock_spnd40' )
	OR MOVE_TYPE = 'move-out' 
);
