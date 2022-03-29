/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PO_TGT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PO_TGT
#  Team          :  BI
#  Developer     :  Watcharin Ko.
#  SA            :  
#  Description   :  Performanc Postpaid Target 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PO_TGT
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_DASH}     =  DTPVTA_DASH
#      ${DB_STAGE_PO} =  DTPVTT_PO
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By          Date               Descriptions
#  ---------------------------------------------------------------------
#  Watcharin KO.       2022-02-14         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- {{ (>_<) }} --

CREATE LOCAL TEMP TABLE TEMP_PO_PERF_DASHBOARD_TARGET ON COMMIT PRESERVE ROWS AS
(
SELECT GG.GREG_DT_DT AS DAY_ID , GG.GREG_MTH_ID AS MNTH_ID ,DD_TT.TGT_SUBJECT,DD_TT.TGT_VALUE_BY_DAY AS TGT_VALUE
FROM ${DB_AGG}.GEOG_CLDR AS GG
INNER JOIN ( -- average target value one day
            SELECT MONTH_ID,TGT_SUBJECT , (TGT_VALUE/DAY_OF_MONTH) ::DECIMAL(20,4) AS TGT_VALUE_BY_DAY
            FROM (
                  SELECT 
                       LAST_DAY((TO_DATE(MONTH_ID||'01'::VARCHAR,'YYYYMMDD')::DATE)) AS DAY_ID
                      ,MONTH_ID
                      ,TGT_SUBJECT
                      ,DAYOFMONTH (LAST_DAY((TO_DATE(MONTH_ID||'01'::VARCHAR,'YYYYMMDD')::DATE))) AS DAY_OF_MONTH
                      ,TGT_VALUE
                  FROM ${DB_ODS}.DIM_DEF_PO_PERF_DASHBOARD_TARGET
                  WHERE FILE_DATE = DATE'${DATE_DATE}'
                 ) AS A
           ) AS DD_TT
 ON GG.GREG_MTH_ID = DD_TT.MONTH_ID
) ORDER BY DAY_ID ,MNTH_ID ,TGT_SUBJECT
SEGMENTED BY HASH(DAY_ID ,MNTH_ID ,TGT_SUBJECT) ALL NODES;


CREATE LOCAL TEMP TABLE TEMP_COMPARE_PO_PERF_DASH_TARGET1 ON COMMIT PRESERVE ROWS AS
(
SELECT CURR_TARGET.MNTH_ID,CURR_TARGET.TGT_SUBJECT,CURR_TARGET.TGT_VALUE - PREV_TARGET.TGT_VALUE AS COMP_VALUE
FROM (
SELECT MONTH_ID AS MNTH_ID,TGT_SUBJECT,TGT_VALUE
FROM ${DB_ODS}.DIM_DEF_PO_PERF_DASHBOARD_TARGET
WHERE FILE_DATE = DATE'${DATE_DATE}' 
) AS CURR_TARGET

INNER JOIN (
SELECT MNTH_ID,TGT_SUBJECT,SUM(TGT_VALUE) AS TGT_VALUE
FROM ${DB_AGG_DASH}.DAIL_PERF_PO_TGT
GROUP BY 1,2
ORDER BY 1,2
) AS PREV_TARGET

ON CURR_TARGET.MNTH_ID = PREV_TARGET.MNTH_ID
AND CURR_TARGET.TGT_SUBJECT = PREV_TARGET.TGT_SUBJECT
);

CREATE LOCAL TEMP TABLE TEMP_COMPARE_PO_PERF_DASH_TARGET ON COMMIT PRESERVE ROWS AS
(
SELECT MNTH_ID,TGT_SUBJECT FROM TEMP_COMPARE_PO_PERF_DASH_TARGET1 WHERE COMP_VALUE <> 0 GROUP BY 1,2
);


-- # Change target value
DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PO_TGT WHERE EXISTS (SELECT NULL FROM TEMP_COMPARE_PO_PERF_DASH_TARGET AS B WHERE ${DB_AGG_DASH}.DAIL_PERF_PO_TGT.MNTH_ID = B.MNTH_ID AND ${DB_AGG_DASH}.DAIL_PERF_PO_TGT.TGT_SUBJECT = B.TGT_SUBJECT);

--SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PO_TGT',DATE'${DATE_DATE}',DATE'${DATE_DATE}');

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
    ,MNTH_ID
    ,TGT_SUBJECT
    ,TGT_VALUE

    ,BUSINESS_DATE
)
SELECT
     SRC.DAY_ID
    ,SRC.MNTH_ID
    ,SRC.TGT_SUBJECT
    ,SRC.TGT_VALUE

    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--  ,${EXECUTION_ID} AS EXECUTION_ID
--  ,'${PROCESS_NAME}' AS PROCESS_NAME
--  ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM TEMP_PO_PERF_DASHBOARD_TARGET AS SRC
LEFT JOIN ${DB_AGG_DASH}.DAIL_PERF_PO_TGT AS TGT
ON  SRC.DAY_ID      = TGT.DAY_ID
AND SRC.MNTH_ID     = TGT.MNTH_ID
AND SRC.TGT_SUBJECT = TGT.TGT_SUBJECT
AND SRC.TGT_VALUE   = TGT.TGT_VALUE
WHERE TGT.DAY_ID IS NULL
ORDER BY 1,2,3;

