/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_HNDST_VOLUME.sql
-- Description    : export file to landing zone for handset analysis tool
-- Script Author  : Soonthorn V.
-- Created Date   : 2010-06-15 14:50:00
------------------------------------------------------------------------------*/

SELECT
	COALESCE(CAST(OPCO_ID                      AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(DAY_ID                       AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(TRIM(HANDSET_ID            ) AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(TRIM(SEGMENT_ID            ) AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(VOLUME_SERVICE_TYPE_ID       AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(VOLUME                       AS VARCHAR(255)),'') || ';' ||
	COALESCE(CAST(NO_OF_HANDSET                AS VARCHAR(255)),'') AS HNDST_VOLUME
FROM ${TGTVDB}.OB_HNDST_VOLUME
WHERE DAY_ID = (CAST('${BUSINESS_DATE}' as DATE) - INTERVAL '7' DAY);
