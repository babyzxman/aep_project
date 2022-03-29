/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_SLNT_OUT_POP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_SLNT_OUT_POP
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_SLNT_OUT_POP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.DAIL_SLNT_OUT_POP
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

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T01;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T01
AS( SELECT
    CAST('${DATE_DATE}' AS DATE) AS DAY_ID,
    ACCT_ID	,
    SBSCRPN_ID	,
    ACCS_METH_ID,
    MAX(CASE WHEN Coalesce(VC_ONET_CNT) +
                      Coalesce(VC_OFNET_CNT) +
                      Coalesce(IR_VC_CNT) +
                      Coalesce(IR_SMS_CNT) +
                      Coalesce(IR_GPRS_CNT) +
                      Coalesce(IDD_CAT_CNT) +
                      Coalesce(IDD_TOT_CNT) +
                      Coalesce(IDD_DTN_CNT) +
                      Coalesce(VAS_CNT) = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_DT,
        MAX(CASE WHEN Coalesce(VC_FREENUMB_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_FREE_NUMB_DT,
        MAX(CASE WHEN Coalesce(VC_ONET_CNT) +
                      Coalesce(VC_OFNET_CNT) = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_VC_DT,
        MAX(CASE WHEN Coalesce(VAS_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_VAS_DT,
        MAX(CASE WHEN Coalesce(SMS_ONET_DOM_CNT) +
                      Coalesce(SMS_OFNET_DOM_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_SMS_DOM_DT,
        MAX(CASE WHEN Coalesce(SMS_INTER_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_SMS_INTER_DT,  
        MAX(CASE WHEN Coalesce(MMS_ONET_DOM_CNT) +
                      Coalesce(MMS_OFNET_DOM_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_MMS_DOM_DT,
        MAX(CASE WHEN Coalesce(MMS_INTER_CNT)  = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_MMS_INTER_DT,   
        MAX(CASE WHEN Coalesce(GPRS_BYTE_CNT) +
                      Coalesce(GPRS_TM_CNT) = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_GPRS_DT,
        MAX(CASE WHEN Coalesce(IR_VC_CNT) +
                      Coalesce(IR_SMS_CNT) +
                      Coalesce(IR_GPRS_CNT) = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_IR_DT,
        MAX(CASE WHEN Coalesce(IDD_CAT_CNT) +
                      Coalesce(IDD_TOT_CNT) +
                      Coalesce(IDD_DTN_CNT) = 0 THEN 
                NULL 
            ELSE 
                CALL_START_DT 
            END) AS LAST_CALL_IDD_DT
FROM(SELECT  CALL_START_DT,
    ACCT_ID,
    SBSCRPN_ID,
    CAST(ACCS_METH_ID AS VARCHAR),
    VC_ONET_CNT,
    VC_OFNET_CNT,
    VC_FREENUMB_CNT,
    SMS_ONET_DOM_CNT,
    SMS_OFNET_DOM_CNT,
    SMS_INTER_CNT,
    MMS_ONET_DOM_CNT,
    MMS_OFNET_DOM_CNT,
    MMS_INTER_CNT,
    GPRS_BYTE_CNT,
    GPRS_TM_CNT,
    IR_VC_CNT,
    IR_SMS_CNT,
    IR_GPRS_CNT,
    IDD_CAT_CNT,
    IDD_TOT_CNT,
    IDD_DTN_CNT,
    VAS_CNT
FROM ${DB_AGG}.DAIL_USG_OUT_POP
WHERE SBSCRPN_ID >= 0 
AND CALL_START_DT <= CAST('${DATE_DATE}' AS DATE)
AND CALL_START_DT >= CAST('${DATE_DATE}' AS DATE) - 15) AS A
GROUP BY ACCT_ID,SBSCRPN_ID ,ACCS_METH_ID);

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T02;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T02
AS(SELECT  
    CAST('${DATE_DATE}' AS DATE) AS DAY_ID,
        ACCT_ID	,
        SBSCRPN_ID	,
        ACCS_METH_ID,
        MAX(LAST_CALL_DT) AS LAST_CALL_DT,
        MAX(LAST_CALL_FREE_NUMB_DT) AS LAST_CALL_FREE_NUMB_DT,
        MAX(LAST_CALL_VC_DT) AS LAST_CALL_VC_DT,
        MAX(LAST_CALL_VAS_DT) AS LAST_CALL_VAS_DT, 
        MAX(LAST_CALL_SMS_DOM_DT) AS LAST_CALL_SMS_DOM_DT, 
        MAX(LAST_CALL_SMS_INTER_DT) AS LAST_CALL_SMS_INTER_DT, 
        MAX(LAST_CALL_MMS_DOM_DT) AS LAST_CALL_MMS_DOM_DT,
        MAX(LAST_CALL_MMS_INTER_DT) AS LAST_CALL_MMS_INTER_DT,
        MAX(LAST_CALL_GPRS_DT) AS LAST_CALL_GPRS_DT,
        MAX(LAST_CALL_IR_DT) AS LAST_CALL_IR_DT,
        MAX(LAST_CALL_IDD_DT) AS LAST_CALL_IDD_DT
FROM(SELECT 
    ACCT_ID,
    SBSCRPN_ID ,
    ACCS_METH_ID,
    LAST_CALL_DT,
    LAST_CALL_FREE_NUMB_DT,
    LAST_CALL_VC_DT,
    LAST_CALL_VAS_DT,   
    LAST_CALL_SMS_DOM_DT,   
    LAST_CALL_SMS_INTER_DT,     
    LAST_CALL_MMS_DOM_DT,
    LAST_CALL_MMS_INTER_DT,
    LAST_CALL_GPRS_DT,
    LAST_CALL_IR_DT,
    LAST_CALL_IDD_DT 
FROM ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T01
UNION ALL
SELECT  ACCT_ID,
    SBSCRPN_ID ,
    ACCS_METH_ID,
    LAST_CALL_DT,
    LAST_CALL_FREE_NUMB_DT,
    LAST_CALL_VC_DT,
    LAST_CALL_VAS_DT,   
    LAST_CALL_SMS_DOM_DT,   
    LAST_CALL_SMS_INTER_DT,     
    LAST_CALL_MMS_DOM_DT,
    LAST_CALL_MMS_INTER_DT,
    LAST_CALL_GPRS_DT,
    LAST_CALL_IR_DT,
    LAST_CALL_IDD_DT 
FROM ${DB_AGG}.DAIL_SLNT_OUT_POP
WHERE DAY_ID =  CAST('${DATE_DATE}' AS DATE) - INTERVAL '1' DAY) AS A
GROUP BY ACCT_ID,SBSCRPN_ID,ACCS_METH_ID);


/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    DAY_ID,
    ACCT_ID,
    SBSCRPN_ID,
    ACCS_METH_ID,
    LAST_CALL_DT,
    LAST_CALL_FREE_NUMB_DT,
    LAST_CALL_VC_DT,
    LAST_CALL_VAS_DT, 
    LAST_CALL_SMS_DOM_DT, 
    LAST_CALL_SMS_INTER_DT, 
    LAST_CALL_MMS_DOM_DT,
    LAST_CALL_MMS_INTER_DT,
    LAST_CALL_GPRS_DT,
    LAST_CALL_IR_DT,
    LAST_CALL_IDD_DT,   
    EDW_ACCS_METH_ID,
    BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
    --dw_last_update_time
)SELECT
    DAY_ID,
    ACCT_ID,
    SBSCRPN_ID,
    ACCS_METH_ID,
    LAST_CALL_DT,
    LAST_CALL_FREE_NUMB_DT,
    LAST_CALL_VC_DT,
    LAST_CALL_VAS_DT, 
    LAST_CALL_SMS_DOM_DT, 
    LAST_CALL_SMS_INTER_DT, 
    LAST_CALL_MMS_DOM_DT,
    LAST_CALL_MMS_INTER_DT,
    LAST_CALL_GPRS_DT,
    LAST_CALL_IR_DT,
    LAST_CALL_IDD_DT,  
    CAST(NULL AS INT) AS EDW_ACCS_METH_ID,
    DATE '${DATE_DATE}'  AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T02;

/*DROP TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T01;
DROP TABLE ${DB_STAGE}.USAGE_DAIL_SLNT_OUT_POP_T02;*/

