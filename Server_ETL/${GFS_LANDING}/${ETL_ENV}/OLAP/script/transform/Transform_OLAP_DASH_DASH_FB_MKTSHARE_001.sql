-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_FB_MKTSHARE_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.FB_MKTSHARE
--
-- VARIABLE {DB_RUNNING}   -> VERTICA
-- VARIABLE {DB_STAGE}     -> DTPVTT
-- VARIABLE {DB_ODS}       -> DTPVTO
-- VARIABLE {DB_AGG}       -> DTPVTA
-- VARIABLE {DB_TRG}       -> DTPVTC
-- VARIABLE {DB_COMMON}    -> DTPVTC
-- VARIABLE {DB_BASE}      -> DTPVTB
-- VARIABLE {DB_AGG_DASH}  -> DTPVTA_DASH
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 30-11-2021   Sunisa N.              Create Version 1.0
-- 2021-12-09   NARUEBEJ H.        --  Change All Method 
--                                 --  Add 4 columns: DAY_ID_RPT, MNTH_ID, MNTH_FLAG and AREA_TYPE
-- ======================================================================================================================

----------------------------------------------------------------------------------------
-- Find Last Monday of month by BUSINES SDATE
----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_LAST_MONDAY_OF_MONTH 
ON COMMIT PRESERVE ROWS
AS
( 
SELECT GEOG_CLDR.GREG_DT_DT AS DAY_ID
FROM  ${DB_AGG}.GEOG_CLDR
WHERE (upper(GEOG_CLDR.DAY_OF_WK_NM) = 'MONDAY'::varchar(6))
AND   GREG_MTH_ID = ${MONTH_ID}
LIMIT 1 OVER (PARTITION BY  GEOG_CLDR.GREG_MTH_ID ORDER BY  GEOG_CLDR.GREG_DT_DT DESC)
) 
 SEGMENTED BY HASH(DAY_ID) ALL NODES;

----------------------------------------------------------------------------------------
-- Find Last week of month for Month_Flag
----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_WEEK
ON COMMIT PRESERVE ROWS AS
(
SELECT CURR.GREG_DT_DT AS DAY_ID
      ,CURR.GREG_MTH_ID AS MNTH_ID
      ,CASE WHEN NEXT.GREG_MTH_ID IS NULL THEN 'Y' ELSE 'N' END AS MNTH_FLAG
FROM 						
(						
SELECT DT.GREG_DT_DT						
      ,WK.GREG_MTH_ID		
      ,COUNT(*) AS DAY_OF_WK_NUM					
FROM  ${DB_AGG}.GEOG_CLDR AS DT									
LEFT  JOIN ${DB_AGG}.GEOG_CLDR AS WK						
ON    WK.GREG_DT_DT BETWEEN DT.GREG_DT_DT -6 AND DT.GREG_DT_DT 	
WHERE DT.GREG_DT_DT = DATE '${DATE_DATE}'
GROUP BY 1,2	
) CURR		
LEFT JOIN 
(						
SELECT DT.GREG_DT_DT						
       ,WK.GREG_MTH_ID		
       ,COUNT(*) AS DAY_OF_WK_NUM					
FROM  ${DB_AGG}.GEOG_CLDR AS DT									
LEFT  JOIN ${DB_AGG}.GEOG_CLDR AS WK						
ON    WK.GREG_DT_DT BETWEEN DT.GREG_DT_DT +1 AND DT.GREG_DT_DT + 7
WHERE DT.GREG_DT_DT = DATE '${DATE_DATE}'
GROUP BY 1,2 		
HAVING COUNT(*) >= 3
) NEXT	
ON  CURR.GREG_DT_DT = NEXT.GREG_DT_DT
AND CURR.GREG_MTH_ID = NEXT.GREG_MTH_ID
LIMIT 1 OVER(PARTITION BY CURR.GREG_DT_DT ORDER BY CASE WHEN CURR.DAY_OF_WK_NUM >= 3 THEN CURR.GREG_MTH_ID END ASC) 	
);

----------------------------------------------------------------------------------------
-- Make Unique Province name list
----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE MAST_PROVINCE
ON COMMIT PRESERVE ROWS
AS
SELECT PROVINCE_EN
FROM ${DB_AGG_DASH}.MAST_ZONE_PROVINCE
GROUP BY 1;

----------------------------------------------------------------------------------------
-- Make Unique Region name list
----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE MAST_REGION
ON COMMIT PRESERVE ROWS
AS
SELECT ZONE_EN
FROM ${DB_AGG_DASH}.MAST_ZONE_PROVINCE
GROUP BY 1;

----------------------------------------------------------------------------------------
-- Make FB Market Sharing Temporary 
-- By Province part
----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_FB_MRKSHARE 
ON COMMIT PRESERVE ROWS
AS
SELECT FB.DATE AS DAY_ID,
       FB.DATE -1 AS DAY_ID_RPT,
       WK.MNTH_ID,
       WK.MNTH_FLAG,
       'Province'::VARCHAR(20) AS AREA_TYPE,
       PROV.PROVINCE_EN AREA,
       FB.DISTRICT,
       coalesce(FB.DTAC_FB_MS, 0::numeric(1,0)) AS DTAC_FB_MS,
       coalesce(FB.AIS_FB_MS, 0::numeric(1,0)) AS AIS_FB_MS,
       coalesce(FB.TMH_FB_MS, 0::numeric(1,0)) AS TMH_FB_MS,
       coalesce(FB.TOT_FB_MS, 0::numeric(1,0)) AS TOT_FB_MS,
       coalesce(FB.DTAC_FB_SUBS, 0::numeric(1,0)) AS DTAC_FB_SUBS,
       coalesce(FB.AIS_FB_SUBS, 0::numeric(1,0)) AS AIS_FB_SUBS,
       coalesce(FB.TMH_FB_SUBS, 0::numeric(1,0)) AS TMH_FB_SUBS,
       coalesce(FB.TOT_FB_SUBS, 0::numeric(1,0)) AS TOT_FB_SUBS,
       coalesce(FB.TOTAL_FB_SUBS, 0::numeric(1,0)) AS TOTAL_FB_SUBS,
       coalesce(FB.DTAC_GA_FB_MS, 0::numeric(1,0)) AS DTAC_GA_FB_MS,
       coalesce(FB.AIS_GA_FB_MS, 0::numeric(1,0)) AS AIS_GA_FB_MS,
       coalesce(FB.TMH_GA_FB_MS, 0::numeric(1,0)) AS TMH_GA_FB_MS,
       coalesce(FB.TOT_GA_FB_MS, 0::numeric(1,0)) AS TOT_GA_FB_MS,
       coalesce(FB.DTAC_GA_FB_SUBS, 0::numeric(1,0)) AS DTAC_GA_FB_SUBS,
       coalesce(FB.AIS_GA_FB_SUBS, 0::numeric(1,0)) AS AIS_GA_FB_SUBS,
       coalesce(FB.TMH_GA_FB_SUBS, 0::numeric(1,0)) AS TMH_GA_FB_SUBS,
       coalesce(FB.TOT_GA_FB_SUBS, 0::numeric(1,0)) AS TOT_GA_FB_SUBS,
       coalesce(FB.TOTAL_GA_FB_SUBS, 0::numeric(1,0)) AS TOTAL_GA_FB_SUBS,
       coalesce(FB.PERCENT_DTAC_FB_CHURN, 0::numeric(1,0)) AS PERCENT_DTAC_FB_CHURN,
       coalesce(FB.PERCENT_AIS_FB_CHURN, 0::numeric(1,0)) AS PERCENT_AIS_FB_CHURN,
       coalesce(FB.PERCENT_TMH_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TMH_FB_CHURN,
       coalesce(FB.PERCENT_TOT_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOT_FB_CHURN,
       coalesce(FB.PERCENT_TOTAL_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOTAL_FB_CHURN,
       coalesce(FB.DTAC_FB_CHURN_SUBS, 0::numeric(1,0)) AS DTAC_FB_CHURN_SUBS,
       coalesce(FB.AIS_FB_CHURN_SUBS, 0::numeric(1,0)) AS AIS_FB_CHURN_SUBS,
       coalesce(FB.TMH_FB_CHURN_SUBS, 0::numeric(1,0)) AS TMH_FB_CHURN_SUBS,
       coalesce(FB.TOT_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOT_FB_CHURN_SUBS,
       coalesce(FB.TOTAL_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOTAL_FB_CHURN_SUBS,
       CASE WHEN (GEOG_CLDR.DAY_ID IS NOT NULL) THEN 1 ELSE 0 END AS LAST_MONDAY_OF_MONTH
FROM  ${DB_ODS}.DWO_DEF_FB_INSIGHT AS FB 
INNER JOIN MAST_PROVINCE AS PROV
ON    PROV.PROVINCE_EN  = UPPER(REPLACE(FB.AREA,'-',''))
LEFT  JOIN TEMP_LAST_MONDAY_OF_MONTH GEOG_CLDR 
ON    FB.DATE = GEOG_CLDR.DAY_ID
LEFT  JOIN TEMP_WEEK AS WK
ON    FB.DATE = WK.DAY_ID
WHERE FB.FILE_DATE = DATE '${DATE_DATE}';

----------------------------------------------------------------------------------------
-- Insert FB Market Sharing Temporary 
-- By Region part
----------------------------------------------------------------------------------------
INSERT INTO TEMP_FB_MRKSHARE
SELECT FB.DATE AS DAY_ID,
       FB.DATE -1 AS DAY_ID_RPT,
       WK.MNTH_ID,
       WK.MNTH_FLAG,
       'Region' AS AREA_TYPE,
       R_PROV.ZONE_EN,
       FB.DISTRICT,
       coalesce(FB.DTAC_FB_MS, 0::numeric(1,0)) AS DTAC_FB_MS,
       coalesce(FB.AIS_FB_MS, 0::numeric(1,0)) AS AIS_FB_MS,
       coalesce(FB.TMH_FB_MS, 0::numeric(1,0)) AS TMH_FB_MS,
       coalesce(FB.TOT_FB_MS, 0::numeric(1,0)) AS TOT_FB_MS,
       coalesce(FB.DTAC_FB_SUBS, 0::numeric(1,0)) AS DTAC_FB_SUBS,
       coalesce(FB.AIS_FB_SUBS, 0::numeric(1,0)) AS AIS_FB_SUBS,
       coalesce(FB.TMH_FB_SUBS, 0::numeric(1,0)) AS TMH_FB_SUBS,
       coalesce(FB.TOT_FB_SUBS, 0::numeric(1,0)) AS TOT_FB_SUBS,
       coalesce(FB.TOTAL_FB_SUBS, 0::numeric(1,0)) AS TOTAL_FB_SUBS,
       coalesce(FB.DTAC_GA_FB_MS, 0::numeric(1,0)) AS DTAC_GA_FB_MS,
       coalesce(FB.AIS_GA_FB_MS, 0::numeric(1,0)) AS AIS_GA_FB_MS,
       coalesce(FB.TMH_GA_FB_MS, 0::numeric(1,0)) AS TMH_GA_FB_MS,
       coalesce(FB.TOT_GA_FB_MS, 0::numeric(1,0)) AS TOT_GA_FB_MS,
       coalesce(FB.DTAC_GA_FB_SUBS, 0::numeric(1,0)) AS DTAC_GA_FB_SUBS,
       coalesce(FB.AIS_GA_FB_SUBS, 0::numeric(1,0)) AS AIS_GA_FB_SUBS,
       coalesce(FB.TMH_GA_FB_SUBS, 0::numeric(1,0)) AS TMH_GA_FB_SUBS,
       coalesce(FB.TOT_GA_FB_SUBS, 0::numeric(1,0)) AS TOT_GA_FB_SUBS,
       coalesce(FB.TOTAL_GA_FB_SUBS, 0::numeric(1,0)) AS TOTAL_GA_FB_SUBS,
       coalesce(FB.PERCENT_DTAC_FB_CHURN, 0::numeric(1,0)) AS PERCENT_DTAC_FB_CHURN,
       coalesce(FB.PERCENT_AIS_FB_CHURN, 0::numeric(1,0)) AS PERCENT_AIS_FB_CHURN,
       coalesce(FB.PERCENT_TMH_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TMH_FB_CHURN,
       coalesce(FB.PERCENT_TOT_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOT_FB_CHURN,
       coalesce(FB.PERCENT_TOTAL_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOTAL_FB_CHURN,
       coalesce(FB.DTAC_FB_CHURN_SUBS, 0::numeric(1,0)) AS DTAC_FB_CHURN_SUBS,
       coalesce(FB.AIS_FB_CHURN_SUBS, 0::numeric(1,0)) AS AIS_FB_CHURN_SUBS,
       coalesce(FB.TMH_FB_CHURN_SUBS, 0::numeric(1,0)) AS TMH_FB_CHURN_SUBS,
       coalesce(FB.TOT_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOT_FB_CHURN_SUBS,
       coalesce(FB.TOTAL_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOTAL_FB_CHURN_SUBS,
       CASE WHEN (GEOG_CLDR.DAY_ID IS NOT NULL) THEN 1 ELSE 0 END AS LAST_MONDAY_OF_MONTH
FROM  ${DB_ODS}.DWO_DEF_FB_INSIGHT AS FB 
INNER JOIN MAST_REGION AS R_PROV
ON    R_PROV.ZONE_EN  = CASE WHEN UPPER(FB.AREA) = 'NORTH' THEN 'N' 
                             WHEN UPPER(FB.AREA) = 'SOUTH' THEN 'S' 
                             WHEN UPPER(FB.AREA) = 'EAST'  THEN 'E' 
                             ELSE FB.AREA  END
LEFT  JOIN TEMP_LAST_MONDAY_OF_MONTH GEOG_CLDR 
ON    FB.DATE = GEOG_CLDR.DAY_ID
LEFT  JOIN TEMP_WEEK AS WK
ON    FB.DATE = WK.DAY_ID
WHERE FB.FILE_DATE = DATE '${DATE_DATE}';
   
----------------------------------------------------------------------------------------
-- Insert FB Market Sharing Temporary 
-- By Nationwide part
----------------------------------------------------------------------------------------
INSERT INTO TEMP_FB_MRKSHARE
SELECT FB.DATE AS DAY_ID,
       FB.DATE -1 AS DAY_ID_RPT,
       WK.MNTH_ID,
       WK.MNTH_FLAG,
       'Nationwide' AS AREA_TYPE,
       FB.AREA,
       FB.DISTRICT,
       coalesce(FB.DTAC_FB_MS, 0::numeric(1,0)) AS DTAC_FB_MS,
       coalesce(FB.AIS_FB_MS, 0::numeric(1,0)) AS AIS_FB_MS,
       coalesce(FB.TMH_FB_MS, 0::numeric(1,0)) AS TMH_FB_MS,
       coalesce(FB.TOT_FB_MS, 0::numeric(1,0)) AS TOT_FB_MS,
       coalesce(FB.DTAC_FB_SUBS, 0::numeric(1,0)) AS DTAC_FB_SUBS,
       coalesce(FB.AIS_FB_SUBS, 0::numeric(1,0)) AS AIS_FB_SUBS,
       coalesce(FB.TMH_FB_SUBS, 0::numeric(1,0)) AS TMH_FB_SUBS,
       coalesce(FB.TOT_FB_SUBS, 0::numeric(1,0)) AS TOT_FB_SUBS,
       coalesce(FB.TOTAL_FB_SUBS, 0::numeric(1,0)) AS TOTAL_FB_SUBS,
       coalesce(FB.DTAC_GA_FB_MS, 0::numeric(1,0)) AS DTAC_GA_FB_MS,
       coalesce(FB.AIS_GA_FB_MS, 0::numeric(1,0)) AS AIS_GA_FB_MS,
       coalesce(FB.TMH_GA_FB_MS, 0::numeric(1,0)) AS TMH_GA_FB_MS,
       coalesce(FB.TOT_GA_FB_MS, 0::numeric(1,0)) AS TOT_GA_FB_MS,
       coalesce(FB.DTAC_GA_FB_SUBS, 0::numeric(1,0)) AS DTAC_GA_FB_SUBS,
       coalesce(FB.AIS_GA_FB_SUBS, 0::numeric(1,0)) AS AIS_GA_FB_SUBS,
       coalesce(FB.TMH_GA_FB_SUBS, 0::numeric(1,0)) AS TMH_GA_FB_SUBS,
       coalesce(FB.TOT_GA_FB_SUBS, 0::numeric(1,0)) AS TOT_GA_FB_SUBS,
       coalesce(FB.TOTAL_GA_FB_SUBS, 0::numeric(1,0)) AS TOTAL_GA_FB_SUBS,
       coalesce(FB.PERCENT_DTAC_FB_CHURN, 0::numeric(1,0)) AS PERCENT_DTAC_FB_CHURN,
       coalesce(FB.PERCENT_AIS_FB_CHURN, 0::numeric(1,0)) AS PERCENT_AIS_FB_CHURN,
       coalesce(FB.PERCENT_TMH_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TMH_FB_CHURN,
       coalesce(FB.PERCENT_TOT_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOT_FB_CHURN,
       coalesce(FB.PERCENT_TOTAL_FB_CHURN, 0::numeric(1,0)) AS PERCENT_TOTAL_FB_CHURN,
       coalesce(FB.DTAC_FB_CHURN_SUBS, 0::numeric(1,0)) AS DTAC_FB_CHURN_SUBS,
       coalesce(FB.AIS_FB_CHURN_SUBS, 0::numeric(1,0)) AS AIS_FB_CHURN_SUBS,
       coalesce(FB.TMH_FB_CHURN_SUBS, 0::numeric(1,0)) AS TMH_FB_CHURN_SUBS,
       coalesce(FB.TOT_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOT_FB_CHURN_SUBS,
       coalesce(FB.TOTAL_FB_CHURN_SUBS, 0::numeric(1,0)) AS TOTAL_FB_CHURN_SUBS,
       CASE WHEN (GEOG_CLDR.DAY_ID IS NOT NULL) THEN 1 ELSE 0 END AS LAST_MONDAY_OF_MONTH
FROM  ${DB_ODS}.DWO_DEF_FB_INSIGHT AS FB 
LEFT  JOIN TEMP_LAST_MONDAY_OF_MONTH GEOG_CLDR 
ON    FB.DATE = GEOG_CLDR.DAY_ID
LEFT  JOIN TEMP_WEEK AS WK
ON    FB.DATE = WK.DAY_ID
WHERE FB.FILE_DATE = DATE '${DATE_DATE}'
AND   UPPER(FB.AREA) = 'ALL CUSTOMERS';

SELECT COUNT(*) FROM TEMP_FB_MRKSHARE;

-----------------------------------------------------------
-- UPDATE LAST_MONDAY_OF_MONTH
-----------------------------------------------------------
UPDATE ${DB_AGG}_DASH.FB_MKTSHARE TGT
SET   MNTH_FLAG = 'N'  
FROM  TEMP_WEEK SRC
WHERE TGT.MNTH_ID = SRC.MNTH_ID
AND   TGT.DAY_ID  < SRC.DAY_ID
;

-----------------------------------------------------------
-- INSERT DATA INTO STAGING TABLE
-----------------------------------------------------------
  
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      DAY_ID,
      DAY_ID_RPT,
      MNTH_ID,
      MNTH_FLAG,
      AREA_TYPE,
      AREA,
      DISTRICT,
      DTAC_FB_MS,
      AIS_FB_MS,
      TMH_FB_MS,
      TOT_FB_MS,
      DTAC_FB_SUBS,
      AIS_FB_SUBS,
      TMH_FB_SUBS,
      TOT_FB_SUBS,
      TOTAL_FB_SUBS,
      DTAC_GA_FB_MS,
      AIS_GA_FB_MS,
      TMH_GA_FB_MS,
      TOT_GA_FB_MS,
      DTAC_GA_FB_SUBS,
      AIS_GA_FB_SUBS,
      TMH_GA_FB_SUBS,
      TOT_GA_FB_SUBS,
      TOTAL_GA_FB_SUBS,
      PERCENT_DTAC_FB_CHURN,
      PERCENT_AIS_FB_CHURN,
      PERCENT_TMH_FB_CHURN,
      PERCENT_TOT_FB_CHURN,
      PERCENT_TOTAL_FB_CHURN,
      DTAC_FB_CHURN_SUBS,
      AIS_FB_CHURN_SUBS,
      TMH_FB_CHURN_SUBS,
      TOT_FB_CHURN_SUBS,
      TOTAL_FB_CHURN_SUBS,
      LAST_MONDAY_OF_MONTH,
      BUSINESS_DATE
)
SELECT
      FB.DAY_ID,
      FB.DAY_ID_RPT,
      FB.MNTH_ID,
      CASE WHEN TGT.MNTH_ID IS NULL THEN 'Y' ELSE FB.MNTH_FLAG END MNTH_FLAG,
      AREA_TYPE,
      AREA,
      DISTRICT,
      DTAC_FB_MS,
      AIS_FB_MS,
      TMH_FB_MS,
      TOT_FB_MS,
      DTAC_FB_SUBS,
      AIS_FB_SUBS,
      TMH_FB_SUBS,
      TOT_FB_SUBS,
      TOTAL_FB_SUBS,
      DTAC_GA_FB_MS,
      AIS_GA_FB_MS,
      TMH_GA_FB_MS,
      TOT_GA_FB_MS,
      DTAC_GA_FB_SUBS,
      AIS_GA_FB_SUBS,
      TMH_GA_FB_SUBS,
      TOT_GA_FB_SUBS,
      TOTAL_GA_FB_SUBS,
      PERCENT_DTAC_FB_CHURN,
      PERCENT_AIS_FB_CHURN,
      PERCENT_TMH_FB_CHURN,
      PERCENT_TOT_FB_CHURN,
      PERCENT_TOTAL_FB_CHURN,
      DTAC_FB_CHURN_SUBS,
      AIS_FB_CHURN_SUBS,
      TMH_FB_CHURN_SUBS,
      TOT_FB_CHURN_SUBS,
      TOTAL_FB_CHURN_SUBS,
      LAST_MONDAY_OF_MONTH,
      DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  TEMP_FB_MRKSHARE AS FB
LEFT  JOIN 
(
SELECT TGT.MNTH_ID
      ,TGT.DAY_ID
FROM  ${DB_AGG}_DASH.FB_MKTSHARE TGT
INNER JOIN TEMP_WEEK SRC
ON    TGT.MNTH_ID = SRC.MNTH_ID
WHERE TGT.MNTH_FLAG = 'Y'
GROUP BY 1,2
) AS TGT
ON    FB.MNTH_ID = TGT.MNTH_ID 
AND   FB.DAY_ID  < TGT.DAY_ID
;  
 
