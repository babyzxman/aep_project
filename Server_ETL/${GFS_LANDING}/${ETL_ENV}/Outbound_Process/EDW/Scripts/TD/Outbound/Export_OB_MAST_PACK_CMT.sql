/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_MAST_PACK_CMT.sql
-- Description    : 
-- Script Author  : 
-- Created Date   : 
-- Change Log :
-- 2016-03-07 :  
------------------------------------------------------------------------------*/


select 'PACK_CD',
       'PACK_NM',
	   'SBSCRPN_GRP_NM';
	   

SELECT  *
FROM 
(
	SELECT 
		TRIM(PACK_CD) AS PACK_CD,
		REPLACE(REPLACE(TRIM(PACK_NM),'  ',' '),' ','') AS PACK_NM,
		TRIM(SBSCRPN_GRP_NM) AS SBSCRPN_GRP_NM 
	FROM ${DB_AGG}.MAPP_PACK
	WHERE SUBSTR(OFFER_ID,1,2) = '02'
) AS A 
ORDER BY CASE WHEN PACK_CD = 'PACK_CD' THEN 0 ELSE 1 END;