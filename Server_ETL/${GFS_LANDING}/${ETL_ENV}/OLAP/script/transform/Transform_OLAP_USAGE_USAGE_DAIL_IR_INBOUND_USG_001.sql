/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_IR_INBOUND_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_IR_INBOUND_USG
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic DAIL_IR_INBOUND_USG
#                          Usage Application dtac i.e. View, subscriber, register package.
#  Target Table         :  DTPVTC.DAIL_IR_INBOUND_USG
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
#  1.0     Gun T.            2020-10-28         Initial Version
#  2.0     Nattawut K.       2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/

-- --------------------------------------------------------------------------------------------------
-- 1. Transaction from IDD
-- --------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDD;
CREATE TABLE ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDD -- INBOUND_IDD
AS (
SELECT
     NTWK_ACTVTY_START_DTTM                        AS NTWK_ACTY_START_DTTM
    ,COALESCE(MSISDN,ORIGNG_IMSI_NUM)              AS ORIGNG_SRVC_NUM_VAL
    ,COALESCE(CALLED_PRTY_NUM,'-1')                AS TRMNG_SRVC_NUM_VAL
    ,NTWK_ACTVTY_DIRCTN_ID                         AS NTWK_ACTVTY_DIRCTN_ID
    ,SRVC_TYPE_CD
    ,CALLED_TO_HM_CNTRY_ID                         AS CALLD_TO_HM_CNTRY_ID
    ,NTWK_ACTVTY_ID                                AS NTWK_ACTY_ID
    ,DIALLED_SRVC_PRFX_NM_VAL                      AS DIALD_SRVC_PREFX_NUM_VAL
    ,ORIGNG_IMSI_NUM
    ,CASE SRVC_TYPE_CD
        WHEN '0' THEN
          CASE TRIM(DIALLED_SRVC_PRFX_NM_VAL)
                       WHEN '001'   THEN '1133' /*'1133-001' IDD-CAT 001 */
                       WHEN '007'   THEN '1112' /*'1112-007' IDD-TOT 007 */
                       WHEN '008'   THEN '1154' /*'1112-008' IDD-TOT 008 */
                       WHEN '009'   THEN '1156' /*'1133-009' IDD-CAT 009 */
                       WHEN '004'   THEN '1134' /*'1134-004' IDD-DTN 004 */
                       WHEN '00400' THEN '1157' /* IDD-DTN   00400 */
                       WHEN '+'     THEN '1158' /*'1134-000' IDD-DTN Plus */
                       ELSE '1104' /* Voice Offnet */
               END
        WHEN '1' THEN '1317' /* SMS */
        WHEN '2' THEN '1414' /* DATA - Internet 2G (Volume) */
        ELSE '-1'
        END AS DIALD_SRVC_PREFX_NUM_VAL2
    , '20'::VARCHAR(2)                              AS CO_PARTY_ID
    , (coalesce(NTWK_ACTVTY_IOT_AMT,0) + coalesce(NTWK_ACTVTY_IDD_AMT,0)) AS NTWK_ACTY_CHRG_AMT
    , NTWK_ACTVTY_IDD_COST                          AS NTWK_ACTY_UNT_CHRG_AMT
FROM  DTPVTC.USG_T_NTWK_ACTVTY_INBOUND_IDD
WHERE START_DATE = '${DATE_DATE}'::DATE
)
SEGMENTED BY HASH(NTWK_ACTY_ID) ALL NODES KSAFE 1;

-- --------------------------------------------------------------------------------------------------
-- 2. Group data IDD
-- --------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_IDD;
CREATE TABLE ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_IDD -- SUM_IDD
AS (
SELECT
     NTWK_ACTY_START_DTTM
    ,ORIGNG_SRVC_NUM_VAL
    ,TRMNG_SRVC_NUM_VAL
    ,NTWK_ACTVTY_DIRCTN_ID
    ,SRVC_TYPE_CD
    ,CALLD_TO_HM_CNTRY_ID
    ,DIALD_SRVC_PREFX_NUM_VAL2
    ,ORIGNG_IMSI_NUM
    ,CO_PARTY_ID
    ,DIALD_SRVC_PREFX_NUM_VAL2 AS USG_SRVC_PROD_ID
    ,SUM(NTWK_ACTY_CHRG_AMT) AS ACTL_AMNT
    ,SUM(NTWK_ACTY_CHRG_AMT) AS BASE_AMNT
FROM ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDD
GROUP BY 1,2,3,4,5,6,7,8,9,10
)
SEGMENTED BY HASH( NTWK_ACTY_START_DTTM,ORIGNG_SRVC_NUM_VAL,TRMNG_SRVC_NUM_VAL,NTWK_ACTVTY_DIRCTN_ID,SRVC_TYPE_CD ) ALL NODES KSAFE 1;

-- --------------------------------------------------------------------------------------------------
-- 3. Group data TAP
-- --------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_TAP;
CREATE TABLE ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_TAP
AS (
SELECT
     COALESCE(TAP.ORIGNG_MSISDN,TAP.TRMNG_MSISDN)      AS ORIGNG_SRVC_NUM_VAL
    ,COALESCE(TAP.IMSI_NUM,TAP.TRMNG_IMSI)             AS ORIGNG_IMSI_NUM
    ,COALESCE(TAP.TRMNG_MSISDN,'-1')                   AS TRMNG_SRVC_NUM_VAL
    ,TAP.NTWK_ACTVTY_DIRCTN_ID                         AS NTWK_ACTVTY_DIRCTN_ID
    ,TAP.NTWK_ACTVTY_START_DTTM                        AS NTWK_ACTY_START_DTTM
    ,TAP.SRVC_TYPE_CD
    ,TAP.CALLD_FROM_HM_CNTRY_ID
    ,TAP.CAMEL_SRVC_LVL_CD                             AS CAMEL_SRVC_LVL_TYPE_CD
    ,TAP.TRMNG_HM_NTWK_OPR_ID
    ,TAP.ORIGNG_HM_NTWK_OPR_ID
    ,TAP.CALLD_TO_HM_CNTRY_ID
    ,SUM(CASE  WHEN  TAP_CHRG_ITEM_CD = 'E' THEN 60.0000          /* Event based Charge */
               WHEN  TAP_CHRG_ITEM_CD = 'D' THEN ACTL_DURATION    /* Duration based charge */
               ELSE 0.0000
        END)                                    AS ACTL_DUR_SEC
    ,SUM(CASE  WHEN  TAP_CHRG_ITEM_CD = 'E' THEN 60.0000          /* Event based Charge */
               WHEN  TAP_CHRG_ITEM_CD = 'D' THEN ACTL_DURATION    /* Duration based charge */
               ELSE 0.0000
       END)/60.0000                             AS ACTL_DUR_MIN
    ,SUM(CASE WHEN  TAP_CHRG_ITEM_CD = 'E'  THEN 60.0000          /* Event based Charge */
              WHEN  TAP_CHRG_ITEM_CD = 'D'  THEN CHRGD_DURATION   /* Duration based charge */
              ELSE 0.0000
     END)                                       AS CHRG_DUR_SEC
    ,SUM(CASE WHEN  TAP_CHRG_ITEM_CD = 'E' THEN 60.0000           /*Event based Charge */
              WHEN  TAP_CHRG_ITEM_CD = 'D' THEN CHRGD_DURATION    /* Duration based charge */
              ELSE 0.0000
      END)/60.0000                              AS CHRG_DUR_MIN
    ,SUM(CASE WHEN  TAP_CHRG_ITEM_CD = 'X' THEN ACTL_DURATION    /* Volume (total volume) based charge */
              ELSE 0.0000
     END)/1024.0000                             AS ACTL_VOL
    ,SUM(CASE WHEN  TAP_CHRG_ITEM_CD = 'X' THEN CHRGD_DURATION   /* Volume (total volume) based charge */
              ELSE 0.0000
      END)/1024.0000                            AS CHRG_VOL
    ,SUM(ZEROIFNULL(TAP.NTWK_ACTVTY_SDR_COST))  AS SDR_AMNT
FROM  DTPVTC.USG_T_NTWK_ACTVTY_TAP_DATA     AS TAP
WHERE START_DATE = '${DATE_DATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
)
SEGMENTED BY HASH( NTWK_ACTY_START_DTTM,ORIGNG_SRVC_NUM_VAL,NTWK_ACTVTY_DIRCTN_ID,SRVC_TYPE_CD ) ALL NODES KSAFE 1;

----------------------------------------------------------------------------------------------------
-- 4. Join table IDD & TAP
----------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDDTAP;
CREATE TABLE ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDDTAP
AS (
SELECT
  IDDTAP.*
 ,(CASE WHEN IDDTAP.ORIGNG_CNTRY_ID = IDDTAP.TRMNG_CNTRY_ID THEN 0 /* Back Home */
        WHEN IDDTAP.CNTRY_NM = 'THAILAND'                   THEN 1 /* Local */
        WHEN IDDTAP.ORIGNG_CNTRY_ID IS NULL AND IDDTAP.TRMNG_CNTRY_ID IS NULL THEN 5 /* Not Available */
   ELSE 2 /* International */
   END)  AS CALL_DEST
FROM (
 SELECT
      USG.*
     ,(CASE WHEN DIRCTN.NTWK_ACTY_DIRCTN_DESC = 'Incoming' THEN TAP.TRMNG_HM_NTWK_OPR_ID ELSE TAP.ORIGNG_HM_NTWK_OPR_ID END)  AS ORIGNG_NTWK_CD
     ,(CASE WHEN DIRCTN.NTWK_ACTY_DIRCTN_DESC = 'Incoming' THEN TAP.CALLD_TO_HM_CNTRY_ID ELSE TAP.CALLD_FROM_HM_CNTRY_ID END) AS ORIGNG_CNTRY_ID
     ,USG.CALLD_TO_HM_CNTRY_ID                                             AS TRMNG_CNTRY_ID
     ,(CASE WHEN TAP.CAMEL_SRVC_LVL_TYPE_CD IS NOT NULL THEN 1 ELSE 0 END) AS CAML_IND
     ,CTHC.CNTRY_NM
     ,TAP.ACTL_DUR_SEC
     ,TAP.ACTL_DUR_MIN
     ,TAP.CHRG_DUR_SEC
     ,TAP.CHRG_DUR_MIN
     ,TAP.ACTL_VOL
     ,TAP.CHRG_VOL
     ,TAP.SDR_AMNT
 FROM ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_IDD      AS USG
 LEFT JOIN DTPVTA.CNTRY                                  AS CTHC
     ON coalesce(USG.CALLD_TO_HM_CNTRY_ID,'0') = CTHC.CNTRY_ID
    AND CTHC.INS_PROC_NAME = 'DIM_CBS_TB_COUNTRYDEF'
 LEFT JOIN ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM_TAP AS TAP
     ON USG.ORIGNG_IMSI_NUM       = TAP.ORIGNG_IMSI_NUM
    AND USG.NTWK_ACTVTY_DIRCTN_ID = TAP.NTWK_ACTVTY_DIRCTN_ID
    AND USG.NTWK_ACTY_START_DTTM  = TAP.NTWK_ACTY_START_DTTM
    AND USG.SRVC_TYPE_CD          = TAP.SRVC_TYPE_CD
    AND USG.TRMNG_SRVC_NUM_VAL    = TAP.TRMNG_SRVC_NUM_VAL
 LEFT JOIN DTPVWA.NTWK_ACTY_DIRCTN                       AS DIRCTN
     ON USG.NTWK_ACTVTY_DIRCTN_ID = DIRCTN.NTWK_ACTY_DIRCTN_CD
 ) AS IDDTAP
)
 SEGMENTED BY HASH( NTWK_ACTY_START_DTTM,ORIGNG_SRVC_NUM_VAL,ORIGNG_IMSI_NUM,NTWK_ACTVTY_DIRCTN_ID,SRVC_TYPE_CD ) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM
AS (
SELECT
     CAST(NTWK_ACTY_START_DTTM AS DATE) AS NTWK_ACTY_START_DT
    ,ORIGNG_SRVC_NUM_VAL
    ,CAST(NULL AS INTEGER) AS SBSCRPN_ID
    ,NTWK_ACTVTY_DIRCTN_ID AS NTWK_ACTY_DIRCTN_CD
    ,CAST(NULL AS INTEGER) AS AIRTM_TYPE_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD::INT     AS SRVC_TYPE_CD
    ,ORIGNG_NTWK_CD
    ,replace(ORIGNG_CNTRY_ID,'-','-1')::INT AS ORIGNG_CNTRY_ID
    ,replace(TRMNG_CNTRY_ID,'-','-1')::INT  AS TRMNG_CNTRY_ID
    ,CAST(NULL AS INTEGER) AS TRMNG_CONTINENT_ZONE_ID
    ,CAST(NULL AS INTEGER) AS TRMNG_TELNR_GRP_ID
    ,CALL_DEST
    ,CAST(NULL AS INTEGER) AS ORIGNG_CELL_SITE_ID
    ,CAML_IND
    ,2           AS INFO_SRC  /*TAP*/
    ,CO_PARTY_ID AS CO_TYPE_CD
	,ORIGNG_IMSI_NUM AS IMSI_NUM
    ,COUNT(DISTINCT to_char(NTWK_ACTY_START_DTTM,'YYYYMMDDHHMISS')||TRIM(ORIGNG_IMSI_NUM)||NTWK_ACTVTY_DIRCTN_ID||TRIM(SRVC_TYPE_CD) ) AS NCALL
    ,SUM(ACTL_DUR_SEC) AS ACTL_DUR_SEC /* TAP      */
    ,SUM(ACTL_DUR_MIN) AS ACTL_DUR_MIN /* TAP      */
    ,SUM(CHRG_DUR_SEC) AS CHRG_DUR_SEC /* TAP      */
    ,SUM(CHRG_DUR_MIN) AS CHRG_DUR_MIN /* TAP      */
    ,SUM(ACTL_VOL)     AS ACTL_VOL     /* TAP      */
    ,SUM(CHRG_VOL)     AS CHRG_VOL     /* TAP      */
    ,SUM(ACTL_AMNT)    AS ACTL_AMNT    /* IDD_CHRG */
    ,SUM(SDR_AMNT)     AS SDR_AMNT     /* TAP_CHRG */
    ,SUM(BASE_AMNT)    AS BASE_AMNT    /* IDD_CHRG */
FROM ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_IDDTAP
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
)
SEGMENTED BY HASH(ORIGNG_SRVC_NUM_VAL) ALL NODES KSAFE 1;

-- Insert to ready to target : dtpvtt.dail_ir_inbound_usg_usage
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
  (
     NTWK_ACTY_START_DT
    ,ORIGNG_SRVC_NUM_VAL
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,TRMNG_TELNR_GRP_ID
    ,CALL_DEST
    ,ORIGNG_CELL_SITE_ID
    ,CAML_IND
    ,INFO_SRC
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    ,ACTL_AMNT
    ,SDR_AMNT
    ,BASE_AMNT
    ,CO_TYPE_CD
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,BUSINESS_DATE
	,IMSI_NUM
  )
SELECT
     NTWK_ACTY_START_DT
    ,ORIGNG_SRVC_NUM_VAL
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,TRMNG_TELNR_GRP_ID
    ,CALL_DEST
    ,ORIGNG_CELL_SITE_ID
    ,CAML_IND
    ,INFO_SRC
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    ,ACTL_AMNT
    ,SDR_AMNT
    ,BASE_AMNT
    ,CO_TYPE_CD
    ,'${DATE_DATE} 00:00:00'          AS REC_START_DT
    ,'9999-12-31 23:59:59'            AS REC_END_DT
    ,'0'                              AS REC_DELETED_FLAG
    ,'0'                              AS CTL_ID
    ,'${PROCESS_NAME}'                AS INS_PROC_NAME
    ,${EXECUTION_ID}                  AS INS_TXF_BATCHID
    ,NULL                             AS UPD_PROC_NAME
    ,NULL                             AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE             AS BUSINESS_DATE
	,IMSI_NUM
FROM  ${DB_STAGE}.USAGE_DAIL_IR_INBOUND_USG_SUM;

