/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_SUBR_USAG_BONUS_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_SUBR_USAG_BONUS
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.DAIL_SUBR_USAG_BONUS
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.            2020-10-27         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- ---------------------------------------------------------------------
-- 1. Create Temporary table VOL_USAGE.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_VOL_USG;

CREATE TABLE ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_VOL_USG -- VOL_USAGE
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT
     USG.NTWRK_ACTVTY_ID                    AS NTWK_ACTY_ID,
     from_timestamp(USGC.ntwk_acty_start_dttm,'yyyy-MM-dd') AS NTWK_ACTY_START_DT,
     USGC.CHRGD_SBSCRPN_ID AS SBSCRPN_ID,
     USGC.ntwrk_acty_chrg_amt                AS NTWK_ACTY_CHRG_AMT,
     USG.PRE_PST_NOW_PMT_CD,
     USGC.DEFND_VAL_ID,
     USG.USG_SRVC_PROD_ID,
     USG.CONTNT_ITEM_PROD_ID,
     USG.COMP_CD                             AS CO_PARTY_ID
FROM DTPHTC.USG_A_USAGE_DAILY                AS USG
INNER JOIN DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY AS USGC
   ON USG.NTWRK_ACTVTY_ID = USGC.ntwk_acty_id
  AND USG.DATA_DT = USGC.DATA_DT
INNER JOIN DTPHTA.DEFND_VAL                  AS DV
   ON cast(USGC.DEFND_VAL_ID as integer) = DV.DEFND_VAL_ID
WHERE USG.DATA_DT  = '${DATE_DATE}'
  AND USGC.DATA_DT = '${DATE_DATE}'
-- AND USG.NTWK_ACTY_TYPE_CD = 1
 AND DV.DEFND_VAL_UOM_CD = 0
);

-- ---------------------------------------------------------------------
-- 2. Create Temporary table : DAIL_SUBR_USAG_BONUS_SUM.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUM;

CREATE TABLE ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUM -- VOL_DAIL_SUBR_USAG_BONUS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT
       cast(substr(ntwk_acty_start_dt,1,10) as varchar(10)) AS USAG_DT
      ,USG.SBSCRPN_ID
      ,DC.CO_TYPE_CD
      ,USG.PRE_PST_NOW_PMT_CD
      ,USG.USG_SRVC_PROD_ID
      ,USG.CONTNT_ITEM_PROD_ID
      ,USG.DEFND_VAL_ID
      ,SUM(USG.NTWK_ACTY_CHRG_AMT)          AS DEFND_VAL_TXN_AMT
      ,COUNT(CASE WHEN USG.NTWK_ACTY_CHRG_AMT >= 0 THEN USG.NTWK_ACTY_ID END) AS NO_TRNS_CHRG
      ,COUNT(CASE WHEN USG.NTWK_ACTY_CHRG_AMT  < 0 THEN USG.NTWK_ACTY_ID END) AS NO_TRNS_REFUND
    FROM ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_VOL_USG  AS USG
    LEFT JOIN DTPHTA.MAPP_SRVC_PROFL       AS MAPP_SRVC
      ON MAPP_SRVC.SRVC_PROD_ID = USG.CONTNT_ITEM_PROD_ID
    LEFT JOIN DTPHTA.DIM_CO_TYPE           AS DC
      ON DC.CO_TYPE_CD = USG.CO_PARTY_ID
    LEFT JOIN DTPHTA.DIM_CALL_TYPE         AS DCT
      ON DCT.USG_SRVC_PROD_ID = USG.USG_SRVC_PROD_ID
WHERE UPPER(DCT.CALL_TYPE_GRP) = 'CARRIER BILLING'
GROUP BY 1,2,3,4,5,6,7
);

-- ---------------------------------------------------------------------
-- 3. Get SUBR LOGIC.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUB_LOGIC;

CREATE TABLE ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUB_LOGIC -- VOL_DAIL_SUBR_USAG_BONUS2
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT
      USG.USAG_DT
     ,USG.SBSCRPN_ID
     ,S.SUBR_ID
     ,USG.CO_TYPE_CD
     ,USG.PRE_PST_NOW_PMT_CD
     ,USG.USG_SRVC_PROD_ID
     ,USG.CONTNT_ITEM_PROD_ID
     ,USG.DEFND_VAL_ID
     ,USG.DEFND_VAL_TXN_AMT
     ,USG.NO_TRNS_CHRG
     ,USG.NO_TRNS_REFUND
FROM ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUM AS USG
LEFT JOIN DTPHTC.SBSCRPN_LOGIC            AS S
  ON USG.SBSCRPN_ID = S.CURR_SBSCRPN_ID
INNER JOIN DTPHTA.MAPP_POCKET             AS MAPP_POC
  ON cast(USG.DEFND_VAL_ID as integer) = MAPP_POC.DEFND_VAL_ID
);

-- ---------------------------------------------------------------------
-- 4. INSERT TO READY TABLE. dtphtt.dail_subr_usag_bonus_iusage
-- ---------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
     USAG_DT
    ,SUBR_ID
    ,SBSCRPN_ID
    ,CO_TYPE_CD
    ,PRE_PST_NOW_PMT_CD
    ,USG_SRVC_PROD_ID
    ,CONTNT_ITEM_PROD_ID
    ,DEFND_VAL_ID
    ,DEFND_VAL_TXN_AMT
    ,NO_TRNS_CHRG
    ,NO_TRNS_REFUND
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,PROCESS_NAME
    ,EXECUTION_ID
 )
SELECT
     USAG_DT
    ,SUBR_ID
    ,SBSCRPN_ID
    ,CAST(CO_TYPE_CD AS VARCHAR(2))           AS CO_TYPE_CD
    ,CAST(PRE_PST_NOW_PMT_CD AS INTEGER)      AS  PRE_PST_NOW_PMT_CD
    ,USG_SRVC_PROD_ID
    ,CONTNT_ITEM_PROD_ID
    ,CAST(DEFND_VAL_ID AS VARCHAR(100))       AS DEFND_VAL_ID
    ,CAST(DEFND_VAL_TXN_AMT AS DECIMAL(18,4)) AS DEFND_VAL_TXN_AMT
    ,CAST(NO_TRNS_CHRG AS INTEGER)            AS NO_TRNS_CHRG
    ,CAST(NO_TRNS_REFUND AS INTEGER)          AS NO_TRNS_REFUND
    ,to_timestamp('${DATE_DATE} 00:00:00','yyyy-MM-dd HH:mm:ss') AS REC_START_DT
    ,to_timestamp('9999-12-31 23:59:59','yyyy-MM-dd HH:mm:ss') AS REC_END_DT
    ,CAST(0 AS INT)                           AS REC_DELETED_FLAG
    ,cast(NULL AS varchar(10))                AS CTL_ID
    ,cast('${PROCESS_NAME}' AS VARCHAR(30))   AS INS_PROC_NAME
    ,0                                        AS INS_TXF_BATCHID
    ,CAST(NULL AS VARCHAR(30))                AS UPD_PROC_NAME
    ,CAST(NULL AS INTEGER)                    AS UPD_TXF_BATCHID
    ,CAST('${PROCESS_NAME}' AS varchar(600))  AS PROCESS_NAME
    ,CAST(${EXECUTION_ID} AS BIGINT)          AS EXECUTION_ID
FROM ${DB_STAGE}.DAIL_SUBR_USAG_BONUS_SUB_LOGIC
;
