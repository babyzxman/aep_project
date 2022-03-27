/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_MTD_PERF_PO_TGT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_MTD_PERF_PO_TGT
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

CREATE LOCAL TEMP TABLE TEMP_PO_PERF_DASH_TARGET ON COMMIT PRESERVE ROWS AS
(
SELECT 
 'MTD' AS MNTH_ID_TXT
,CAST(TO_CHAR(DATE'${DATE_DATE}','YYYYMM')AS INT) AS MNTH_ID
,DATE'${DATE_DATE}' AS MTD_DATE
,TGT_SUBJECT
,SUM(TGT_VALUE) AS TGT_VALUE
FROM ${DB_AGG_DASH}.DAIL_PERF_PO_TGT
WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
AND TRIM(TGT_SUBJECT) NOT IN ('Total Revenue','Net Upsell/Downsell (F2F)')
GROUP BY 1, 2, 3, 4
); 

INSERT INTO TEMP_PO_PERF_DASH_TARGET
SELECT 
 'MTD' AS MNTH_ID_TXT
,CAST(TO_CHAR(DATE'${DATE_DATE}'-1,'YYYYMM')AS INT) AS MNTH_ID
,DATE'${DATE_DATE}'-1 AS MTD_DATE
,TGT_SUBJECT
,SUM(TGT_VALUE) AS TGT_VALUE
FROM  ${DB_AGG_DASH}.DAIL_PERF_PO_TGT
WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1)) + 1 AND DATE'${DATE_DATE}'-1
AND TRIM(TGT_SUBJECT) IN ('Net Upsell/Downsell (F2F)')
GROUP BY 1, 2, 3, 4;

CREATE LOCAL TEMP TABLE TEMP_PO_PERF_CLSTR_TRGT ON COMMIT PRESERVE ROWS AS
(
SELECT 
 'MTD' AS MNTH_ID_TXT
,CAST(TO_CHAR(DATE'${DATE_DATE}','YYYYMM')AS INT) AS MNTH_ID
,DATE'${DATE_DATE}' AS MTD_DATE
,'Total Revenue' AS TGT_SUBJECT
,SUM(TARGET_VALUE) AS TGT_VALUE
FROM ${DB_AGG}.ODS_DEF_CLSTR_TRGT
WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
AND   TARGET_TYPE = 'Postpaid revenue - Indi'
AND   CLSTR_CD    = 'NATIONWIDE'
GROUP BY 1, 2, 3, 4
);

CREATE LOCAL TEMP TABLE TEMP_DASH_MTD_PERF_PO_TGT ON COMMIT PRESERVE ROWS AS
(
SELECT MNTH_ID_TXT,MNTH_ID,MTD_DATE,TGT_SUBJECT,TGT_VALUE FROM TEMP_PO_PERF_DASH_TARGET
UNION ALL
SELECT MNTH_ID_TXT,MNTH_ID,MTD_DATE,TGT_SUBJECT,TGT_VALUE FROM TEMP_PO_PERF_CLSTR_TRGT
);

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     MNTH_ID_TXT
    ,MTD_MNTH_ID
    ,MTD_DATE
    ,TGT_SUBJECT
    ,TGT_VALUE

    ,BUSINESS_DATE
)
SELECT
     MNTH_ID_TXT
    ,MNTH_ID
    ,MTD_DATE
    ,TGT_SUBJECT
    ,TGT_VALUE

    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM TEMP_DASH_MTD_PERF_PO_TGT
ORDER BY 4;

