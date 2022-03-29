/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_DOM_ROAM_DTL_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_DOM_ROAM_DTL
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPVTC.DAIL_DOM_ROAM_DTL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                 Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.                2020-11-24            Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS DTPHTT.T_DAIL_DOM_ROAM_DTL_T01;
   
CREATE TABLE DTPHTT.T_DAIL_DOM_ROAM_DTL_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT
    DWO_MD_DATA_ROAMING.STRT_CALL_DTTM
    ,DWO_MD_DATA_ROAMING.A_NUMB
    ,DWO_MD_DATA_ROAMING.UP_VOLUMN
    ,DWO_MD_DATA_ROAMING.DOWN_VOLUMN
    ,DWO_MD_DATA_ROAMING.PLMN AS PLMN
    ,CAST(CASE WHEN DWO_MD_DATA_ROAMING.PLMN = '52047' THEN 18  ELSE 1309 END AS VARCHAR(255)) AS PLMN_2
    ,DWL_PRIMARY_MSISDN_LKP.SKEY_SUB_ID  AS SBSCRPN_ID
FROM 
    DTPHTO.DWO_MD_DATA_ROAMING AS DWO_MD_DATA_ROAMING
LEFT JOIN 
    DTPHTB.DWL_PRIMARY_MSISDN_LKP AS DWL_PRIMARY_MSISDN_LKP
    ON DWO_MD_DATA_ROAMING.A_NUMB = DWL_PRIMARY_MSISDN_LKP.msisdn_encr
    AND DWO_MD_DATA_ROAMING.strt_call_dttm >= DWL_PRIMARY_MSISDN_LKP.START_DATE
    AND DWO_MD_DATA_ROAMING.strt_call_dttm <= DWL_PRIMARY_MSISDN_LKP.END_DATE
WHERE DWO_MD_DATA_ROAMING.FILE_Date_P  = '${DATE_DATE}'
);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    CALL_START_DT
    ,SBSCRPN_ID
    ,SUBR_ID
    ,ACCT_ID
    ,ACCS_METH_VAL
    ,COMP_CD
    ,VC_MOU
    ,VC_DURN
    ,VC_CNT
    ,SMS_CNT
    ,DATA_NBYTE
    ,DATA_CNT
    ,DATA_NBYTE_DTN2300
    ,DATA_CNT_DTN2300
    ,VC_MOU_AWN
    ,VC_DURN_AWN
    ,VC_CNT_AWN
    ,SMS_CNT_AWN
    ,DATA_NBYTE_AWN
    ,DATA_CNT_AWN
    ,MMS_CNT_AWN
    ,START_DATE
    ,END_DATE
    ,RECORD_DELETED_FLAG
    ,CTL_ID
    ,PROCESS_NAME
    ,PROCESS_ID
    ,UPDATE_PROCESS_NAME
    ,UPDATE_PROCESS_ID
    ,START_TS
    ,END_TS
    ,BUSINESS_DATE
)
SELECT
    DWO_MD_DATA_ROAMING.strt_call_dttm                                           AS CALL_START_DT
    ,DWO_MD_DATA_ROAMING.SBSCRPN_ID                                              AS SBSCRPN_ID
    ,Coalesce(SBSCRPN_LOGIC.SUBR_ID,DWO_MD_DATA_ROAMING.SBSCRPN_ID)              AS SUBR_ID
    ,SBSCRPN_LOGIC.ACCT_ID                                                       AS ACCT_ID
    ,CAST(DWO_MD_DATA_ROAMING.A_NUMB AS VARCHAR(30))                             AS ACCS_METH_VAL
    ,CAST('20' AS varchar(2))                                                    AS COMP_CD
    ,0                                                                           AS VC_MOU
    ,0                                                                           AS VC_DURN
    ,0                                                                           AS VC_CNT
    ,0                                                                           AS SMS_CNT
    ,CAST(SUM(CASE WHEN PLMN != '52047'  THEN DWO_MD_DATA_ROAMING.UP_VOLUMN + DWO_MD_DATA_ROAMING.DOWN_VOLUMN ELSE 0 END ) AS BIGINT)   AS DATA_NBYTE
    ,SUM(CASE WHEN PLMN != '52047'  THEN 1 ELSE 0 END )                                                                               	AS DATA_CNT
    ,CAST(SUM(CASE WHEN PLMN = '52047'   THEN DWO_MD_DATA_ROAMING.UP_VOLUMN + DWO_MD_DATA_ROAMING.DOWN_VOLUMN ELSE 0 END ) AS BIGINT)   AS DATA_NBYTE_DTN2300
    ,SUM(CASE WHEN PLMN = '52047'   THEN 1 ELSE 0 END )                          AS DATA_CNT_DTN2300
    ,0                                                                           AS VC_MOU_AWN
    ,0                                                                           AS VC_DURN_AWN
    ,0                                                                           AS VC_CNT_AWN
    ,0                                                                           AS SMS_CNT_AWN
    ,0                                                                           AS DATA_NBYTE_AWN
    ,0                                                                           AS DATA_CNT_AWN
    ,0                                                                           AS MMS_CNT_AWN
    ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP)                                  AS START_DATE
    ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP)                                   AS END_DATE
    ,0                                                                           AS RECORD_DELETED_FLAG
    ,CAST('0' AS VARCHAR(10))                                                    AS CTL_ID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(30))                                      AS PROCESS_NAME
    ,${EXECUTION_ID}                                                             AS PROCESS_ID
    ,NULL                                                                        AS UPDATE_PROCESS_NAME
    ,NULL                                                                        AS UPDATE_PROCESS_ID
    ,NULL                                                                        AS START_TS
    ,NULL                                                                        AS END_TS
    ,CAST('${DATE_DATE}' AS VARCHAR(10))                                         AS BUSINESS_DATE
FROM DTPHTT.T_DAIL_DOM_ROAM_DTL_T01 AS DWO_MD_DATA_ROAMING 
LEFT JOIN DTPHTC.SBSCRPN_LOGIC AS SBSCRPN_LOGIC
    ON  DWO_MD_DATA_ROAMING.SBSCRPN_ID  = SBSCRPN_LOGIC.CURR_SBSCRPN_ID
LEFT JOIN dtphta.NTWK AS NTWK
    ON DWO_MD_DATA_ROAMING.PLMN_2 = NTWK.NTWK_SRC_CD
GROUP BY 1,2,3,4,5,6;

DROP TABLE IF EXISTS DTPHTT.T_DAIL_DOM_ROAM_DTL_T01;
