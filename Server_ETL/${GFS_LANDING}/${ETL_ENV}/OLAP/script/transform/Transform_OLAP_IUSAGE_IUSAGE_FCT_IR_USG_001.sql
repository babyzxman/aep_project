/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_FCT_IR_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_FCT_IR_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTA.FCT_IR_USG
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
#  1.0     Aman M.            2020-11-13         Initial Version
#  2.0     Gun  T.            2021-03-10         Summary IR_USG part Postpaid.
#  3.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/

--# RATE_USAGE validate rerate completed.
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_IR_CDR_UNI;

CREATE TABLE ${DB_STAGE}.VOL_IR_CDR_UNI
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT NARU.NTWRK_ACTVTY_ID
      ,NARU.NTWK_ACTY_START_DT
      ,NARU.PRE_PST_NOW_PMT_CD
      ,NARU.CHRGD_SBSCRPN_ID
      ,NARU.NTWK_ACTY_DIRCTN_CD
      ,NARU.NTWK_ACTY_START_DTTM
      ,NARU.ACTVTY_TMSTMP
      ,CAST(NARU.USG_SRVC_PROD_ID AS VARCHAR(50)) AS USG_SRVC_PROD_ID
      ,NARU.APN_ID_VAL
      ,NARU.PRIM_OFFER_ID
      ,NARU.PRIM_PROD_ID
      ,NARU.CONTNT_APP_CD
      ,NARU.TRMNG_ROAMG_NTWK_OPR_ID
      ,NARU.ORIGNG_ROAMG_NTWK_OPR_ID
      ,NARU.CALLD_TO_ROAMG_CNTRY_ID
      ,NARU.CALLD_FROM_ROAMG_CNTRY_ID
      ,NARU.ATX_PROD_ID
      ,NARU.CONTNT_ITEM_PROD_ID
      ,NARU.CALL_SRVC_TYPE_CD
      ,NARU.USG_TYPE_CD
      ,NARU.CALL_TYPE_CAT
      ,NARU.CALL_TYPE_GRP
      ,NARU.COMP_CD
      ,NARU.CALL_TYPE_CD
      ,NARU.CHRG_DUR_UOM_CD
      ,NARU.DUR_UOM_CD
	  ,NARU.ORIGNG_IMSI_NUM AS IMSI_NUM
      ,sum(NARU.NCALL)                   AS NCALL
      ,sum(NARU.NTWK_ACTY_CHRG_AMT_MAIN) AS NTWK_ACTY_CHRG_AMT_MAIN
      ,sum(NARU.NTWK_ACTY_CHRG_AMT)      AS NTWK_ACTY_CHRG_AMT
      ,sum(NARU.CHRG_DUR_MEAS)           AS CHRG_DUR_MEAS
      ,sum(NARU.DUR_MEAS)                AS DUR_MEAS
      ,sum(NARU.CHRG_BYTE)               AS CHRG_BYTE
      ,sum(ZEROIFNULL(NARU.TTL_DATA_VOL_NUM)) AS TTL_DATA_VOL_NUM
FROM ${DB_COMMON}.USG_A_USAGE_DAILY      AS NARU
WHERE NARU.DATA_DT     = '${DATE_DATE}' -- 2021-03-04
--  AND NARU.PRE_PST_NOW_PMT_CD = '1'  -- Postpaid.
  AND NARU.CALL_NATION = 'Roaming'
-- and naru.ntwrk_actvty_id ='30000000047517735740000000000000000000dtWX3J7qfFk'
  GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27
);

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_IR_CDR;

CREATE TABLE ${DB_STAGE}.VOL_IR_CDR
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT   NARU.NTWK_ACTY_START_DT                    AS DT
        ,NARU.USG_SRVC_PROD_ID                      AS AIRTM_TYPE_CD
        ,COALESCE(NARU.CHRGD_SBSCRPN_ID,-1)         AS SBSCRPN_ID
        ,CAST((CASE WHEN NARU.NTWK_ACTY_DIRCTN_CD = '1' THEN 'Outgoing'
                    WHEN NARU.NTWK_ACTY_DIRCTN_CD = '2' THEN 'Incoming'
               END) AS STRING)                      AS INCMNG_OUTGNG_IND
        ,NARU.USG_SRVC_PROD_ID                      AS USG_SRVC_PROD_ID
        ,NARU.APN_ID_VAL                            AS APN_ID_VAL
        ,COALESCE(NARU.PRIM_OFFER_ID, 'N/A')        AS OFFER_ID
        ,COALESCE(NARU.PRIM_PROD_ID,'-1')           AS PROD_ID
        ,NARU.CONTNT_APP_CD                         AS CONTNT_APP_CD
        ,(CASE WHEN NARU.PRE_PST_NOW_PMT_CD = '1' 
               THEN NARU.NTWK_ACTY_CHRG_AMT_MAIN 
               ELSE NARU.NTWK_ACTY_CHRG_AMT END)    AS USG_REV     -- Postpaid use pocket mail.
        ,NARU.NCALL                                 AS NO_EVENT
        ,(CASE WHEN NARU.PRE_PST_NOW_PMT_CD = '0'
               THEN 'Prepaid'
               WHEN NARU.PRE_PST_NOW_PMT_CD = '1'
               THEN 'Postpaid' END)                 AS SUBR_TYPE
        ,(CASE WHEN NARU.NTWK_ACTY_DIRCTN_CD = '2'
               THEN COALESCE(NARU.TRMNG_ROAMG_NTWK_OPR_ID,-1)
               ELSE COALESCE(NARU.ORIGNG_ROAMG_NTWK_OPR_ID,-1)
          END)                                      AS RMNG_OPTR_ID
        ,CAST((CASE
              WHEN NARU.NTWK_ACTY_DIRCTN_CD = '2'
              THEN COALESCE(NARU.CALLD_TO_ROAMG_CNTRY_ID,'-1')
              ELSE COALESCE(NARU.CALLD_FROM_ROAMG_CNTRY_ID,'-1')
              END)  AS VARCHAR(70))                 AS DEST_CD
        ,(CASE WHEN NARU.USG_TYPE_CD = 'Content'
               THEN NARU.CONTNT_ITEM_PROD_ID
               WHEN NARU.USG_TYPE_CD <> 'Content' AND NARU.CALL_TYPE_CD = 2
               THEN NARU.ATX_PROD_ID
            ELSE NULL END)                          AS CONTNT_ITEM_PROD_ID
        ,(CASE WHEN NARU.CHRG_DUR_UOM_CD = 'Second'
               THEN CAST(NARU.CHRG_DUR_MEAS/60.0 AS DECIMAL(38,4))
               WHEN NARU.CHRG_DUR_UOM_CD = 'Items'
               THEN NARU.CHRG_DUR_MEAS
               ELSE 0 END)                          AS CHRG_DUR
          ,(CASE WHEN NARU.DUR_UOM_CD = 'Second'
               THEN CAST(NARU.DUR_MEAS/60.0 AS DECIMAL(38,4))
               WHEN NARU.DUR_UOM_CD = 'Items'
               THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,4))
               ELSE 0 END)                          AS ACTL_DUR
          ,(CASE WHEN NARU.DUR_UOM_CD = 'Second'
               THEN (CASE
                        WHEN ZEROIFNULL(NARU.DUR_MEAS)%60 = 0 THEN 
                             CAST(ZEROIFNULL(NARU.DUR_MEAS)/60 AS BIGINT)
                        ELSE 
                             CAST(TRUNC(ZEROIFNULL(NARU.DUR_MEAS)/60) + 1 AS BIGINT)
                     END)
               WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS BIGINT)
               ELSE 0 END)                          AS MOU
         ,(CASE WHEN NARU.CHRG_DUR_UOM_CD = 'Byte'
                THEN NARU.CHRG_BYTE
           ELSE 0 END)                              AS CHRG_VOL
         ,ZEROIFNULL(NARU.TTL_DATA_VOL_NUM)         AS ACTL_VOL
         ,DT.CO_TYPE_SRC_CD                         AS COMP_CD
         ,DT.CO_TYPE_SHRT_NM                        AS COMP_SHRT_NM
		 ,NARU.IMSI_NUM								AS IMSI_NUM
FROM ${DB_STAGE}.VOL_IR_CDR_UNI                     AS NARU
INNER JOIN /*+ broadcast */ DTPHTA.DIM_CALL_TYPE    AS DCT
   ON NARU.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
LEFT JOIN /*+ broadcast */ DTPHTA.DIM_CO_TYPE       AS DT
    ON NARU.COMP_CD = DT.CO_TYPE_CD
WHERE DCT.SRC_FLAG = 'U'
);

-- Summary data Prepaid + Postpaid.
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_FCT_IR_USG;

CREATE TABLE ${DB_STAGE}.VOL_FCT_IR_USG
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT   CAST(STG.DT AS VARCHAR(10))                                                AS DT
        ,CAST(COALESCE(SUBR.SUBR_ID,STG.SBSCRPN_ID) AS DECIMAL(38,0))               AS SUBR_ID
        ,CAST(STG.SUBR_TYPE AS VARCHAR(8))                                          AS SUBR_TYPE
        ,CAST(STG.RMNG_OPTR_ID AS VARCHAR(50))                                      AS RMNG_OPTR_ID
        ,CAST(COALESCE(CAST(CNTRY.cntry_cd AS STRING),'N/A') AS VARCHAR(4))         AS RMNG_CNTRY_CD
        ,CAST(COALESCE(CAST(CNTRY.cntry_nm AS STRING),'N/A') AS VARCHAR(50))        AS RMNG_CNTRY_NM
        ,CAST(STG.INCMNG_OUTGNG_IND AS VARCHAR(250))                                AS INCMNG_OUTGNG_IND
        ,CAST(NULL AS INT)                                                          AS VAS_APPL_CD
        ,CAST(STG.AIRTM_TYPE_CD AS VARCHAR(10))                                     AS AIRTM_TYPE_CD
        ,CAST(STG.USG_SRVC_PROD_ID AS VARCHAR(255))                                 AS USG_SRVC_PROD_ID
        ,CAST(STG.CONTNT_ITEM_PROD_ID AS VARCHAR(255))                              AS CONTNT_ITEM_PROD_ID
        ,CAST(STG.APN_ID_VAL AS VARCHAR(100))                                       AS APN_ID_VAL
        ,CAST(STG.OFFER_ID AS VARCHAR(10))                                          AS OFFER_ID
        ,CAST(STG.PROD_ID AS VARCHAR(255))                                          AS PROD_ID
        ,CAST(STG.CONTNT_APP_CD AS INT)                                             AS CONTNT_APP_CD
        ,CAST(STG.COMP_CD AS VARCHAR(2))                                            AS COMP_CD
        ,CAST(STG.COMP_SHRT_NM AS VARCHAR(50))                                      AS COMP_SHRT_NM
		,CAST(STG.IMSI_NUM AS VARCHAR(50))											AS IMSI_NUM
        ,CAST(SUM(STG.NO_EVENT) AS INT)                                             AS NO_OF_EVENTS
        ,CAST(SUM(STG.CHRG_DUR) AS DECIMAL(38,4))                                   AS SUM_OF_CHRG_DUR
        ,CAST(SUM(STG.ACTL_DUR) AS DECIMAL(38,4))                                   AS SUM_OF_ACTL_DUR
        ,CAST(SUM(STG.MOU)      AS INT)                                             AS SUM_OF_MOU
        ,CAST(SUM(STG.CHRG_VOL) AS DECIMAL(38,4))                                   AS SUM_OF_CHRG_VOL
        ,CAST(SUM(STG.ACTL_VOL) AS DECIMAL(38,4))                                   AS SUM_OF_ACTL_VOL
        ,CAST(SUM(STG.USG_REV)  AS DECIMAL(18,4))                                   AS USG_REV
        ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP)                                 AS REC_START_DT
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP)                                   AS REC_END_DT
        ,CAST('0' AS INT)                                                           AS REC_DELETED_FLAG
        ,CAST('0' AS VARCHAR(10))                                                   AS CTL_ID
        ,CAST('${PROCESS_NAME}' AS VARCHAR(30))                                     AS INS_PROC_NAME
        ,CAST(NULL AS INT)                                                          AS INS_TXF_BATCHID
        ,CAST(NULL AS VARCHAR(30))                                                  AS UPD_PROC_NAME
        ,CAST(NULL AS INT)                                                          AS UPD_TXF_BATCHID
        ,CAST('${DATE_DATE}' AS VARCHAR(10))                                        AS BUSINESS_DATE
FROM ${DB_STAGE}.VOL_IR_CDR                 AS STG
LEFT JOIN DTPHTC.SBSCRPN_LOGIC         AS SUBR
    ON STG.SBSCRPN_ID = SUBR.CURR_SBSCRPN_ID
LEFT JOIN /*+ broadcast */ DTPHTA.CNTRY AS CNTRY 
    ON STG.DEST_CD = CNTRY.CNTRY_ID
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
);

