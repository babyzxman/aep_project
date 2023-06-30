/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_MKS_RPT_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_MKS_RPT
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.           2023-05-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------
--------------------- IC ---------------------
----------------------------------------------
------ PROVNC -------
CREATE LOCAL TEMPORARY TABLE TEMP_IC_MKS ON COMMIT PRESERVE ROWS AS (
SELECT DAY_ID
      ,CASE WHEN PROVNC_NM = 'BANGKOK' THEN 'BMA' ELSE REGION END AS REGION
      ,PROVNC_NM
      ,SUM(DTAC_IC_NSUBR) AS DTAC_IC_NSUBR
      ,SUM(TRUE_IC_NSUBR) AS TRUE_IC_NSUBR
      ,SUM(AIS_IC_NSUBR) AS AIS_IC_NSUBR
      ,SUM(DTAC_IC_NSUBR + TRUE_IC_NSUBR + AIS_IC_NSUBR) AS TOTAL_IC_NSUBR
      ,CAST('PROVINCE' AS VARCHAR(10)) AS LEVL
FROM  ${DB_AGG}.DAIL_MKS_IC_TMBN
WHERE DAY_ID = '${DATE_DATE}'::DATE
GROUP BY 1,2,3
);

------ REGION -------
INSERT INTO TEMP_IC_MKS
SELECT DAY_ID
      ,REGION
      ,'ALL' AS PROVNC_NM
      ,SUM(DTAC_IC_NSUBR) AS DTAC_IC_NSUBR
      ,SUM(TRUE_IC_NSUBR) AS TRUE_IC_NSUBR
      ,SUM(AIS_IC_NSUBR) AS AIS_IC_NSUBR
      ,SUM(DTAC_IC_NSUBR + TRUE_IC_NSUBR + AIS_IC_NSUBR) AS TOTAL_IC_NSUBR
      ,'REGION' AS LEVL
FROM  ${DB_AGG}.DAIL_MKS_IC_TMBN
WHERE DAY_ID = '${DATE_DATE}'::DATE
GROUP BY 1,2
;

------ NATIONWIDE -------
INSERT INTO TEMP_IC_MKS
SELECT DAY_ID
      ,'NATIONWIDE' AS REGION
      ,'NATIONWIDE' AS PROVNC_NM
      ,SUM(DTAC_IC_NSUBR) AS DTAC_IC_NSUBR
      ,SUM(TRUE_IC_NSUBR) AS TRUE_IC_NSUBR
      ,SUM(AIS_IC_NSUBR) AS AIS_IC_NSUBR
      ,SUM(DTAC_IC_NSUBR + TRUE_IC_NSUBR + AIS_IC_NSUBR) AS TOTAL_IC_NSUBR
      ,'NATIONWIDE' AS LEVL
FROM  ${DB_AGG}.DAIL_MKS_IC_TMBN
WHERE DAY_ID = '${DATE_DATE}'::DATE
GROUP BY 1
;

------ ALL -------
CREATE LOCAL TEMPORARY TABLE TEMP_IC_MKS_ALL ON COMMIT PRESERVE ROWS AS (
SELECT DAY_ID
      ,REGION
      ,PROVNC_NM
      ,LEVL	  
      ,SUM(DTAC_IC_NSUBR / TOTAL_IC_NSUBR) AS DTAC_IC_MKS
      ,SUM(TRUE_IC_NSUBR / TOTAL_IC_NSUBR) AS TRUE_IC_MKS
      ,SUM(AIS_IC_NSUBR / TOTAL_IC_NSUBR) AS AIS_IC_MKS
      ,SUM(DTAC_IC_NSUBR) AS DTAC_IC_NSUBR
      ,SUM(TRUE_IC_NSUBR) AS TRUE_IC_NSUBR
      ,SUM(AIS_IC_NSUBR) AS AIS_IC_NSUBR
      ,SUM(TOTAL_IC_NSUBR) AS TOTAL_IC_NSUBR
FROM  TEMP_IC_MKS
GROUP BY 1,2,3,4
);

----------------------------------------------
------------------ Facebook ------------------
----------------------------------------------
/* Find Date on Monday of last 2 weeks */
CREATE LOCAL TEMPORARY TABLE TEMP_DATE ON COMMIT PRESERVE ROWS AS (
SELECT GREG_DT_DT
      ,DAY_OF_WK_NUM
      ,DAY_OF_WK_NM
      ,GREG_DT_DT -(DAY_OF_WK_NUM-1) AS LATEST_MON_DT
      ,(GREG_DT_DT -(DAY_OF_WK_NUM-1)) -7 AS L1W_MON_DT
      ,(GREG_DT_DT -(DAY_OF_WK_NUM-1)) -14 AS L2W_MON_DT
      ,CASE WHEN DAY_OF_WK_NUM <=3 /* MON-WED*/ THEN (GREG_DT_DT -(DAY_OF_WK_NUM-1)) -14 /* MONDAY ON LAST 2 WEEKS */
            ELSE (GREG_DT_DT -(DAY_OF_WK_NUM-1)) -7 /* MONDAY ON LAST 1 WEEKS */
       END EXPECT_FB_DT
FROM  ${DB_AGG}.GEOG_CLDR
WHERE GREG_DT_DT = '${DATE_DATE}'::DATE
);

SELECT * FROM TEMP_DATE;

------------------------------------
-- Validate data
------------------------------------
-- Check Date on Monday of last 2 weeks 
SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : ${DB_AGG}_DASH.FB_MKTSHARE NOT COMPLETE.') END
FROM 
(
SELECT B.DAY_ID
FROM  TEMP_DATE A
LEFT  JOIN (SELECT DISTINCT DAY_ID FROM ${DB_AGG}_DASH.FB_MKTSHARE
            WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE - 30 AND '${DATE_DATE}') B
ON    A.L2W_MON_DT = B.DAY_ID
) VLD;


CREATE LOCAL TEMPORARY TABLE TEMP_FB_DATE ON COMMIT PRESERVE ROWS AS (
SELECT A.GREG_DT_DT
      ,A.EXPECT_FB_DT
      ,CASE WHEN B.DAY_ID IS NULL AND A.DAY_OF_WK_NUM >=4 THEN A.L2W_MON_DT ELSE A.EXPECT_FB_DT END FB_DAY_ID
FROM  TEMP_DATE A
LEFT  JOIN (SELECT DISTINCT DAY_ID FROM ${DB_AGG}_DASH.FB_MKTSHARE
            WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE - 30 AND '${DATE_DATE}') B
ON    A.EXPECT_FB_DT = B.DAY_ID
);

CREATE LOCAL TEMPORARY TABLE TEMP_FB_MKS_ALL ON COMMIT PRESERVE ROWS AS (
SELECT '${DATE_DATE}'::DATE AS DAY_ID
      ,FB.DAY_ID AS FB_DAY_ID
      ,CASE WHEN FB.AREA_TYPE = 'Region' THEN FB.AREA
            WHEN FB.AREA_TYPE = 'Nationwide' THEN 'NATIONWIDE'
            ELSE M.REGION END AS REGION
      ,CASE WHEN FB.AREA_TYPE = 'Region' THEN 'ALL'
            WHEN FB.AREA_TYPE = 'Nationwide' THEN 'NATIONWIDE'
            ELSE FB.AREA END AS PROVNC_NM
      ,FB.DTAC_FB_MS / (FB.DTAC_FB_MS + FB.TMH_FB_MS + FB.AIS_FB_MS) AS DTAC_FB_MKS
      ,FB.TMH_FB_MS / (FB.DTAC_FB_MS + FB.TMH_FB_MS + FB.AIS_FB_MS) AS TRUE_FB_MKS
      ,FB.AIS_FB_MS / (FB.DTAC_FB_MS + FB.TMH_FB_MS + FB.AIS_FB_MS) AS AIS_FB_MKS
      ,FB.DTAC_FB_SUBS AS DTAC_FB_NSUBR
      ,FB.TMH_FB_SUBS AS TRUE_FB_NSUBR
      ,FB.AIS_FB_SUBS AS AIS_FB_NSUBR
      ,UPPER(FB.AREA_TYPE) AS LEVL
FROM  ${DB_AGG}_DASH.FB_MKTSHARE AS FB
LEFT  JOIN (SELECT DISTINCT PROVINCE_EN
                  ,CASE WHEN PROVINCE_EN = 'BANGKOK' THEN 'BMA' ELSE PP_ZONE_EN END AS REGION
            FROM  ${DB_AGG}.ODS_DEF_CLSTR_MAST
            WHERE REC_END_DT  = '9999-12-31 23:59:59'
           ) M
ON    FB.AREA = M.PROVINCE_EN
WHERE FB.DAY_ID = (SELECT FB_DAY_ID FROM TEMP_FB_DATE)
);

----------------------------------------------
-------------------- Merge -------------------
----------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DIM_ALL ON COMMIT PRESERVE ROWS AS (
SELECT DISTINCT DAY_ID
      ,REGION
      ,PROVNC_NM
      ,LEVL
FROM  (SELECT DAY_ID, REGION, PROVNC_NM, LEVL FROM TEMP_IC_MKS_ALL
       UNION ALL
       SELECT DAY_ID, REGION, PROVNC_NM, LEVL FROM TEMP_FB_MKS_ALL
      ) A
);

------------------------------------------------------------------
----------------- TEMPORARY TABLE FOR RTG_TABLE ------------------
------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DAIL_MKS_RPT ON COMMIT PRESERVE ROWS AS (
SELECT A.*
      ,1 - (DTAC_MKS + TRUE_MKS) AS AIS_MKS
	  ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  (SELECT DIM.DAY_ID
             ,DIM.REGION
             ,DIM.PROVNC_NM
             ,IC.DTAC_IC_MKS
             ,IC.TRUE_IC_MKS
             ,IC.AIS_IC_MKS
             ,IC.DTAC_IC_NSUBR
             ,IC.TRUE_IC_NSUBR
             ,IC.AIS_IC_NSUBR
             ,FB.FB_DAY_ID
             ,FB.DTAC_FB_MKS
             ,FB.TRUE_FB_MKS
             ,FB.AIS_FB_MKS
             ,FB.DTAC_FB_NSUBR
             ,FB.TRUE_FB_NSUBR
             ,FB.AIS_FB_NSUBR
             ,RATIO.DTAC_IC_RATIO
             ,RATIO.DTAC_FB_RATIO
             ,RATIO.TRUE_IC_RATIO
             ,RATIO.TRUE_FB_RATIO
             ,(ZEROIFNULL(IC.TOTAL_IC_NSUBR) + (ZEROIFNULL(FB.DTAC_FB_NSUBR) + ZEROIFNULL(FB.TRUE_FB_NSUBR) + ZEROIFNULL(FB.AIS_FB_NSUBR)))/2 AS MKS_NSUBR
             ,(ZEROIFNULL(IC.DTAC_IC_MKS) * ZEROIFNULL(RATIO.DTAC_IC_RATIO)) + (ZEROIFNULL(FB.DTAC_FB_MKS) * ZEROIFNULL(RATIO.DTAC_FB_RATIO)) AS DTAC_MKS
             ,(ZEROIFNULL(IC.TRUE_IC_MKS) * ZEROIFNULL(RATIO.TRUE_IC_RATIO)) + (ZEROIFNULL(FB.TRUE_FB_MKS) * ZEROIFNULL(RATIO.TRUE_FB_RATIO)) AS TRUE_MKS
       FROM  TEMP_DIM_ALL AS DIM
       LEFT  JOIN TEMP_IC_MKS_ALL AS IC
       ON    DIM.DAY_ID = IC.DAY_ID
       AND   DIM.REGION = IC.REGION
       AND   DIM.PROVNC_NM = IC.PROVNC_NM
       AND   DIM.LEVL = IC.LEVL
       LEFT  JOIN TEMP_FB_MKS_ALL AS FB
       ON    DIM.DAY_ID = FB.DAY_ID
       AND   DIM.REGION = FB.REGION
       AND   DIM.PROVNC_NM = FB.PROVNC_NM
       AND   DIM.LEVL = FB.LEVL
       LEFT  JOIN ${DB_AGG}.DAIL_MKS_RATIO AS RATIO
       ON    DIM.DAY_ID = RATIO.DAY_ID
       AND   DIM.REGION = RATIO.REGION
       AND   DIM.PROVNC_NM = RATIO.PROVNC_NM
       AND   RATIO.DAY_ID = '${DATE_DATE}'::DATE
      ) A
);

/* -------------------------------------------------------------
--  DTPVTA.DAIL_MKS_RPT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
DAY_ID
,REGION
,PROVNC_NM
,DTAC_IC_MKS
,TRUE_IC_MKS
,AIS_IC_MKS
,DTAC_IC_NSUBR
,TRUE_IC_NSUBR
,AIS_IC_NSUBR
,FB_DAY_ID
,DTAC_FB_MKS
,TRUE_FB_MKS
,AIS_FB_MKS
,DTAC_FB_NSUBR
,TRUE_FB_NSUBR
,AIS_FB_NSUBR
,DTAC_IC_RATIO
,DTAC_FB_RATIO
,TRUE_IC_RATIO
,TRUE_FB_RATIO
,MKS_NSUBR
,DTAC_MKS
,TRUE_MKS
,AIS_MKS
,BUSINESS_DATE
)
SELECT DAY_ID
      ,REGION
      ,PROVNC_NM
      ,DTAC_IC_MKS
      ,TRUE_IC_MKS
      ,AIS_IC_MKS
      ,DTAC_IC_NSUBR
      ,TRUE_IC_NSUBR
      ,AIS_IC_NSUBR
      ,FB_DAY_ID
      ,DTAC_FB_MKS
      ,TRUE_FB_MKS
      ,AIS_FB_MKS
      ,DTAC_FB_NSUBR
      ,TRUE_FB_NSUBR
      ,AIS_FB_NSUBR
      ,DTAC_IC_RATIO
      ,DTAC_FB_RATIO
      ,TRUE_IC_RATIO
      ,TRUE_FB_RATIO
      ,MKS_NSUBR
      ,DTAC_MKS
      ,TRUE_MKS
      ,AIS_MKS
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_DAIL_MKS_RPT
;
