/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_VC_TYPE_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_USG_VC_TYPE
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.IUSAGE_DAIL_USG_VC_TYPE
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
#  Version   Changed By           Date                   Descriptions
#  ---------------------------------------------------------------------
#  1.0       Aman M.              2020-12-25             Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_VC_TYPE_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_VC_TYPE_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
    SELECT 
         NARU.DATA_DT AS DT
        ,NARU.NTWK_ACTY_START_DTTM AS CALL_DT
    	,SL.SUBR_ID
    	,SL.CURR_SBSCRPN_ID AS SBSCRPN_ID
    	,CASE WHEN SL.SUBR_TYPE_NM = 'PREPAID' THEN 'Prepaid' ELSE 'Postpaid' END AS SUBR_TYPE
        ,SUM(CASE WHEN NARU.DUR_MEAS <= 30 THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_LE30 
    	,SUM(CASE WHEN NARU.DUR_MEAS <= 30 THEN 1 ELSE 0 END) AS TXN_LE30
        ,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 31  AND 60  THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_31_60 
    	,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 31  AND 60  THEN 1 ELSE 0 END) AS TXN_31_60
        ,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 61  AND 180 THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_61_180 
    	,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 61  AND 180 THEN 1 ELSE 0 END) AS TXN_61_180
        ,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 181 AND 300 THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_181_300 
    	,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 181 AND 300 THEN 1 ELSE 0 END) AS TXN_181_300
        ,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 301 AND 600 THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_301_600 
    	,SUM(CASE WHEN NARU.DUR_MEAS BETWEEN 301 AND 600 THEN 1 ELSE 0 END) AS TXN_301_600
        ,SUM(CASE WHEN NARU.DUR_MEAS >= 601 THEN CAST(NARU.DUR_MEAS AS DECIMAL(18, 4))/ 60.0000 ELSE 0 END) AS DURN_GE601
    	,SUM(CASE WHEN NARU.DUR_MEAS >= 601 THEN 1 ELSE 0 END) AS TXN_GE601
    FROM DTPHTC.USG_A_USAGE_DAILY AS NARU   --${TXVDB}.NTWK_ACTY_RATED_USG 
    INNER JOIN DTPHTC.SBSCRPN_LOGIC AS SL   --${TGTVDB}.SBSCRPN_LOGIC 
        ON  NARU.ORIGNG_SRVC_NUM_VAL = SL.MSISDN
        --AND NARU.NTWK_ACTY_START_DTTM BETWEEN SL.SBSCRPN_START_DT AND  SL.SBSCRPN_END_DT
    INNER JOIN DTPHTA.DIM_CALL_TYPE AS DCT  --${TGTVDB}.DIM_CALL_TYPE 
        ON NARU.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
    WHERE DCT.CALL_NATION = 'Domestic'
        AND DCT.CALL_TYPE_GRP = 'Voice'
        AND DCT.SRC_FLAG = 'U'
        AND NARU.DUR_UOM_CD = '3' /* SECOND */
        --AND NARU.END_DATE >= NARU.START_DATE
        AND NARU.DATA_DT = '${DATE_DAtE}'
    GROUP BY 1,2,3,4,5
);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    CALL_DT
    ,SUBR_ID
	,SBSCRPN_ID
	,SUBR_TYPE
    ,DURN_LE30 
	,TXN_LE30
    ,DURN_31_60 
	,TXN_31_60
    ,DURN_61_180 
	,TXN_61_180
    ,DURN_181_300 
	,TXN_181_300
    ,DURN_301_600 
	,TXN_301_600
    ,DURN_GE601
	,TXN_GE601
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,DT
)
SELECT
    CAST(CALL_DT                        AS VARCHAR(10))     AS CALL_DT
    ,CAST(SUBR_ID                       AS BIGINT)          AS SUBR_ID
    ,CAST(SBSCRPN_ID                    AS BIGINT)          AS SBSCRPN_ID
    ,CAST(SUBR_TYPE                     AS CHAR(8))         AS SUBR_TYPE
    ,CAST(DURN_LE30                     AS DECIMAL(18,4))   AS DURN_LE30
    ,CAST(TXN_LE30                      AS BIGINT)          AS TXN_LE30
    ,CAST(DURN_31_60                    AS DECIMAL(18,4))   AS DURN_31_60
    ,CAST(TXN_31_60                     AS BIGINT)          AS TXN_31_60
    ,CAST(DURN_61_180                   AS DECIMAL(18,4))   AS DURN_61_180
    ,CAST(TXN_61_180                    AS BIGINT)          AS TXN_61_180
    ,CAST(DURN_181_300                  AS DECIMAL(18,4))   AS DURN_181_300
    ,CAST(TXN_181_300                   AS BIGINT)          AS TXN_181_300
    ,CAST(DURN_301_600                  AS DECIMAL(18,4))   AS DURN_301_600
    ,CAST(TXN_301_600                   AS BIGINT)          AS TXN_301_600
    ,CAST(DURN_GE601                    AS DECIMAL(18,4))   AS DURN_GE601
    ,CAST(TXN_GE601                     AS BIGINT)          AS TXN_GE601
    ,CAST('${DATE_DATE} 00:00:00'       AS timestamp)       AS REC_START_DT 
    ,CAST('9999-12-31 23:59:59'         AS timestamp)       AS REC_END_DT 
    ,CAST('0'                           AS BIGINT)          AS REC_DELETED_FLAG 
    ,CAST(NULL                          AS CHAR(10))        AS CTL_ID 
    ,CAST('${PROCESS_NAME}'             AS CHAR(30))        AS INS_PROC_NAME 
    ,CAST('${PROCESS_ID}'               AS BIGINT)          AS INS_TXF_BATCHID 
    ,CAST(NULL                          AS CHAR(30))        AS UPD_PROC_NAME 
    ,CAST(NULL                          AS BIGINT)          AS UPD_TXF_BATCHID
    ,CAST(DT                            AS VARCHAR(10))     AS DT
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_VC_TYPE_T01
;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_VC_TYPE_T01;
