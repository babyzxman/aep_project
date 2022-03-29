/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_HNDST_FOOTPRINT.sql
-- Description    : export file to landing zone for handset analysis tool
-- Script Author  : Soonthorn V.
-- Created Date   : 2010-06-15 14:50:00
------------------------------------------------------------------------------*/

SELECT 
	COALESCE (CAST(OPCO_ID AS VARCHAR (255)), '') || ';' ||
	COALESCE (CAST((DAY_ID) AS VARCHAR (255)), '') || ';' ||
	COALESCE (CAST(TRIM(HANDSET_ID) AS VARCHAR (255)), '') || ';' ||
	COALESCE (CAST(TRIM(RIGHT(SEGMENT_ID,1)) AS VARCHAR (255)), '0') || ';' ||
	COALESCE (CAST(NO_OF_DIFF_IMEI AS VARCHAR (255)), '') AS FOOTPRINT
FROM ${TGTVDB}.OB_HNDST_FOOTPRINT
WHERE DAY_ID = (CAST('${BUSINESS_DATE}' as DATE) - INTERVAL '7' DAY);
