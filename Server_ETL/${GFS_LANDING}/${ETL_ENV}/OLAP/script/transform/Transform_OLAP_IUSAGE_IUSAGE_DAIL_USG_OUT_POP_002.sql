/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_POP_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_DAIL_USG_OUT_POP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.DAIL_USG_OUT_POP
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
#  1.0     Gun T.            2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- --------------------------------------------------
-- GROUP 2: DATA - Volume base.
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T04;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T04
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
 STORED AS PARQUET AS
(
SELECT
    CAST(CDR.NTWK_ACTY_START_DT AS VARCHAR(50))    AS CALL_START_DT
   ,CDR.CHRGD_SBSCRPN_ID                           AS CCB_SBSCRPN_ID
   ,CAST(CDR.CHRGD_ACCS_METH_ID AS VARCHAR(50))    AS ACCS_METH_ID
   ,CAST(CDR.CHRGD_ACCT_ID AS VARCHAR(50))         AS ACCT_ID
   --,CAST(CDR.PRIM_OFFER_ID AS VARCHAR(50))         AS OFFER_ID
   --,CAST(CONCAT('02',CAST(SPKD.PACK_CODE AS VARCHAR(10))) AS VARCHAR(50)) AS OFFER_ID
   ,CAST(CDR.COMP_CD AS VARCHAR(50))               AS CO_TYPE_CD
   ,CAST(CO_TYPE.CO_TYPE_SHRT_NM AS VARCHAR(50))   AS COMP_SHRT_NM
   ,COUNT(1) AS VAS_CNT
   ,SUM(CDR.NTWK_ACTY_CHRG_AMT) AS VAS_AMT
   ,SUM(1) AS GPRS3G_BYTE_CNT
   ,SUM(CDR.CHRG_DUR_MEAS / 1024) AS GPRS3G_BYTE_KBYTE
   ,SUM(CDR.TTL_DATA_VOL_NUM /1024.0000) AS GPRS3G_BYTE_ACTL_KBYTE
   ,SUM(CASE WHEN CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_BYTE_DURN
   ,SUM(CDR.NTWK_ACTY_CHRG_AMT) AS GPRS3G_BYTE_AMT
   ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN 1 ELSE 0 END) AS GPRS3G_850_BYTE_CNT
   ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN ZEROIFNULL(CDR.CHRG_DUR_MEAS) / 1024 ELSE 0 END) AS GPRS3G_850_BYTE_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_850_BYTE_ACTL_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD = '10' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_850_BYTE_DURN
   ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_850_BYTE_AMT
   ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN 1 ELSE 0 END) AS GPRS3G_2100_BYTE_CNT
   ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN ZEROIFNULL(CDR.CHRG_DUR_MEAS) / 1024 ELSE 0 END) AS GPRS3G_2100_BYTE_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_2100_BYTE_ACTL_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD = '20' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_2100_BYTE_DURN
   ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_2100_BYTE_AMT
   ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN 1 ELSE 0 END) AS GPRS3G_UNKN_BYTE_CNT
   ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN ZEROIFNULL(CDR.CHRG_DUR_MEAS) / 1024 ELSE 0 END) AS GPRS3G_UNKN_BYTE_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_UNKN_BYTE_ACTL_KBYTE
   ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_UNKN_BYTE_DURN
   ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_UNKN_BYTE_AMT
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01 AS CDR
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE         AS DCT
ON CDR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
ON CDR.COMP_CD = CO_TYPE.CO_TYPE_CD   
--LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SPKD_PCN SPKD
--ON CDR.CHRGD_SBSCRPN_ID = SPKD.SBSCRPN_ID
--AND (CAST('${DATE_DATE}' AS TIMESTAMP) BETWEEN CAST(SPKD.PACK_STRT_DTTM AS TIMESTAMP) AND CAST(SPKD.PACK_END_DTTM AS TIMESTAMP ))
--AND SPKD.PACK_TYPE = '10'
WHERE DCT.SRC_FLAG = 'U' /*USAGE SERVICE PRODUCT TYPE*/
  AND DCT.CALL_TYPE_GRP = 'DATA'
  AND DCT.DATA_CONNECTIVITY = '3G'
--  AND CDR.USG_SRVC_PROD_ID = '279538' /* DATA 3G Domestic Volume-based charging (TOP 1 300M) */
--  AND DCT.USG_SRVC_PROD_ID = '279538'
  AND CDR.USG_SRVC_PROD_ID = '1413' /* DATA 3G Domestic Volume-based charging (TOP 1 300M) */
  AND DCT.USG_SRVC_PROD_ID = '1413'
  AND DCT.DATA_CHRG_METH = 'Volume-based charging'
  AND DCT.CALL_NATION = 'Domestic'
  AND CDR.CONTNT_APP_CD NOT IN ('0','1','2','9999')
GROUP BY 1,2,3,4,5,6
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T04;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_02;

CREATE TABLE ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_02
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT MAX(CONCAT(CAST(SPKD.PACK_STRT_DTTM AS VARCHAR(10)),CAST(SPKD.PACK_CODE AS VARCHAR(10)))) AS OFFER_ID
                ,CDR.CCB_SBSCRPN_ID
                ,CDR.CALL_START_DT
FROM DTPHTT.IUSAGE_DAIL_USG_OUT_POP_T04 AS CDR
INNER JOIN DTPHTB.DWR_CCB_CS_SPKD_PCN SPKD
ON CDR.CCB_SBSCRPN_ID = SPKD.SBSCRPN_ID
WHERE (CAST(CDR.CALL_START_DT AS TIMESTAMP) BETWEEN CAST(SPKD.PACK_STRT_DTTM AS TIMESTAMP) AND COALESCE(CAST(SPKD.PACK_END_DTTM AS TIMESTAMP ),'9999-12-31 23:59:59') )
AND SPKD.PACK_TYPE = '10'
GROUP BY CDR.CCB_SBSCRPN_ID,CDR.CALL_START_DT
);

REFRESH ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_02;

-- --------------------------------------------------
-- INSERT TEMP ALL (IUSAGE_DAIL_USG_OUT_POP_T02_ALL)
-- --------------------------------------------------
INSERT INTO ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL
(
   call_start_dt
  ,ccb_sbscrpn_id
  ,accs_meth_id
  ,acct_id
  ,offer_id
  ,co_type_cd
  ,COMP_SHRT_NM
  ,vas_cnt
  ,vas_amt
  ,gprs3g_byte_cnt
  ,gprs3g_byte_kbyte
  ,gprs3g_byte_actl_kbyte
  ,gprs3g_byte_durn
  ,gprs3g_byte_amt
  ,gprs3g_850_byte_cnt
  ,gprs3g_850_byte_kbyte
  ,gprs3g_850_byte_actl_kbyte
  ,gprs3g_850_byte_durn
  ,gprs3g_850_byte_amt
  ,gprs3g_2100_byte_cnt
  ,gprs3g_2100_byte_kbyte
  ,gprs3g_2100_byte_actl_kbyte
  ,gprs3g_2100_byte_durn
  ,gprs3g_2100_byte_amt
  ,gprs3g_unkn_byte_cnt
  ,gprs3g_unkn_byte_kbyte
  ,gprs3g_unkn_byte_actl_kbyte
  ,gprs3g_unkn_byte_durn
  ,gprs3g_unkn_byte_amt
   )
SELECT
   a.call_start_dt
  ,a.ccb_sbscrpn_id
  ,accs_meth_id
  ,acct_id
  ,CAST(CONCAT('02',STRRIGHT(OFFER_ID, 8)) AS VARCHAR(50)) as offer_id
  ,co_type_cd
  ,COMP_SHRT_NM
  ,vas_cnt
  ,vas_amt
  ,gprs3g_byte_cnt
  ,CAST(gprs3g_byte_kbyte       AS DECIMAL(38,6))
  ,gprs3g_byte_actl_kbyte
  ,gprs3g_byte_durn
  ,gprs3g_byte_amt
  ,gprs3g_850_byte_cnt
  ,CAST(gprs3g_850_byte_kbyte   AS DECIMAL(38,6))
  ,gprs3g_850_byte_actl_kbyte
  ,gprs3g_850_byte_durn
  ,gprs3g_850_byte_amt
  ,gprs3g_2100_byte_cnt
  ,CAST(gprs3g_2100_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_2100_byte_actl_kbyte
  ,gprs3g_2100_byte_durn
  ,gprs3g_2100_byte_amt
  ,gprs3g_unkn_byte_cnt
  ,CAST(gprs3g_unkn_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_unkn_byte_actl_kbyte
  ,gprs3g_unkn_byte_durn
  ,gprs3g_unkn_byte_amt
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T04 A
LEFT JOIN ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_02 B
ON A.CCB_SBSCRPN_ID = B.CCB_SBSCRPN_ID
AND A.CALL_START_DT = B.CALL_START_DT;

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL;
