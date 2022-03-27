/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_SLNT_INCM_PRP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_SLNT_INCM_PRP
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_SLNT_INCM_PRP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.DAIL_SLNT_INCM_PRP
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
#  1.0     Thanyalak S.            2020-11-01              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T01;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T01
AS(
SELECT CAST('${DATE_DATE}' AS DATE) - 1 AS DAY_ID,
        ACCT_ID ,
        SBSCRPN_ID      ,
        ACCS_METH_ID,
        MAX(CALL_START_DT) AS LAST_CALL_DT
FROM
(
SELECT  CALL_START_DT   ,
        ACCT_ID ,
        SBSCRPN_ID      ,
        CAST(ACCS_METH_ID AS VARCHAR)
FROM ${DB_AGG}.DAIL_USG_INCM_PRP
WHERE   SBSCRPN_ID >= 0 
                AND CALL_START_DT <= CAST('${DATE_DATE}' AS DATE) - 1
    AND CALL_START_DT >= CAST('${DATE_DATE}' AS DATE) - 16
) AS A
GROUP BY 
ACCT_ID ,
SBSCRPN_ID ,
ACCS_METH_ID
);

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T02;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T02
AS(
SELECT CAST('${DATE_DATE}' AS DATE) - 1 AS DAY_ID,
        ACCT_ID ,
        SBSCRPN_ID      ,
        ACCS_METH_ID,
        MAX(LAST_CALL_DT) AS LAST_CALL_DT
FROM
(
SELECT 
ACCT_ID ,
SBSCRPN_ID ,
ACCS_METH_ID,
LAST_CALL_DT
FROM ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T01
UNION ALL
SELECT  
     ACCT_ID    ,
     SBSCRPN_ID ,
     ACCS_METH_ID, 
     LAST_CALL_DT
FROM ${DB_AGG}.DAIL_SLNT_INCM_PRP
WHERE DAY_ID = CAST('${DATE_DATE}' AS DATE) - INTERVAL '2' DAY
) AS A
GROUP BY 
ACCT_ID ,
SBSCRPN_ID ,
ACCS_METH_ID);

SELECT DROP_PARTITIONS ('DTPVTA.DAIL_SLNT_INCM_PRP', '${PREV_DATE_DATE}', '${PREV_DATE_DATE}', 'true');

/* Insert into ready to target */
INSERT INTO ${DB_AGG}.DAIL_SLNT_INCM_PRP(
    DAY_ID,
    ACCT_ID,
    SBSCRPN_ID,
    ACCS_METH_ID,
    LAST_CALL_DT,
    EDW_ACCS_METH_ID,
    BUSINESS_DATE,
    EXECUTION_ID,
    PROCESS_NAME,
    dw_last_update_time
)SELECT
    DAY_ID,
    ACCT_ID,
    SBSCRPN_ID,
    ACCS_METH_ID,
    LAST_CALL_DT,
    CAST(NULL AS INT) AS EDW_ACCS_METH_ID,
    DATE '${DATE_DATE}'  AS BUSINESS_DATE,
    '${EXECUTION_ID}'		AS EXECUTION_ID,
    '${PROCESS_NAME}'		AS PROCESS_NAME,
    CURRENT_TIMESTAMP(0) 	AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T02;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T01;
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_INCM_PRP_T02;
