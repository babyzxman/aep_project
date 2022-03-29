/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_POS_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - VOICE
#  Target Table         :  DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY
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
#  1.0     Gun T.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-- --------------------------------------------------
-- 1 : Prepare transaction VOICE.
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1 
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
(
 SELECT VCE.*
 FROM 
 ( SELECT 
     ntwrk_actvty_id          -- AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    ,cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,sb_acct_id               AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             -- AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           -- AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,cast(sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            -- AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)  AS USG_TYPE_CD
    ,process_name_p           AS PROCESS_NAME
    ,fle_dt                   AS FILE_DT
    ,fle_dt                   as data_dt
    ,rank() over (partition by ntwrk_actvty_id,ntwrk_acty_rerated_ind order by actvty_tmstmp desc) as rank_no
  -- FROM  ${DB_BASE}.DWB_NTWRK_VCE_USG_SB_ACCT 
  FROM  DTPHTT.TMP_DWB_NTWRK_VCE_USG_SB_ACCT_NEW 
  WHERE fle_dt = '${DATE_DATE}' -- 1-Feb-21
    and chrgd_subs_typ = '1'    -- 1: Postpaid
    and ntwrk_actvty_id IN ('10000000038567518880000000000000000000wxwhO2NHtd1', 
	'10000000025055893750000000000000000000qW2vsAMuveQ', 
	'10000000043033796020000000000000000000Tk2QvXk30vF',
	'10000000038567518880000000000000000000wxwhO2NHtd1')
  ) AS  VCE
 where VCE.rank_no = 1
 );

-- --------------------------------------------------
-- STEP Rerated
-- --------------------------------------------------
/* 1 Record normal current_date */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT * 
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1 
  WHERE NTWRK_ACTY_RERATED_IND = 0
    AND RANK_NO = 1
	AND chrgd_subs_typ = '1'    /* 1: Postpaid */
 );

/* 2. All rerated records. */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP2;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP2
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT * 
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1 
  WHERE NTWRK_ACTY_RERATED_IND = 1
    AND RANK_NO = 1
	AND chrgd_subs_typ = '1'    /* 1: Postpaid */
 );
 
/* 3. Rerated records in current_date. */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT T2.*
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP2 AS T2,
     (SELECT NTWRK_ACTVTY_ID, RATED_TMSTMP 
      FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1
      GROUP BY 1,2)	AS T1
  WHERE T2.ntwrk_actvty_id = T1.ntwrk_actvty_id
    AND T2.RATED_TMSTMP = T1.RATED_TMSTMP
);

/* 4. Rerated records in different day. */ 
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT T2.*
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP2      AS T2
  LEFT JOIN (
   SELECT NTWRK_ACTVTY_ID, RATED_TMSTMP 
   FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3 
   GROUP BY 1,2) AS T3
    ON T2.NTWRK_ACTVTY_ID = T3.NTWRK_ACTVTY_ID
   AND T2.RATED_TMSTMP    = T3.RATED_TMSTMP
  WHERE T3.NTWRK_ACTVTY_ID IS NULL
    AND T3.RATED_TMSTMP IS NULL
);

/* 5. Get cdr back date 45days */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
 SELECT
     A.ntwrk_actvty_id 
    ,A.hr_key                   AS HR
    ,cast(coalesce(A.ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,A.sb_acct_id               AS DEFND_VAL_ID
    ,A.sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,A.sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,A.rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,A.ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(A.sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,A.sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,A.usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,A.prmry_offr_id            AS MAIN_OFFER_ID
    ,A.chrgd_acct_id            AS CHRGD_ACCT_ID
    ,A.chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,A.chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,A.chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,A.chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,A.chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,A.bll_cycl_id              AS BLL_CYCL_ID
    ,A.chrg_offr_id             AS CHRGD_PROD_ID
    ,cast(A.sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,A.sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,A.actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)    AS USG_TYPE_CD
    ,A.process_name_p           AS PROCESS_NAME
    ,A.fle_dt                   AS FILE_DT
    ,CAST('${DATE_DATE}' AS STRING) AS DATA_DT
-- FROM ${DB_BASE}.DWB_NTWRK_VCE_USG_SB_ACCT AS A
FROM  DTPHTT.TMP_DWB_NTWRK_VCE_USG_SB_ACCT_NEW AS A
INNER JOIN 
(SELECT NTWRK_ACTVTY_ID,RATED_TMSTMP FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4 GROUP BY 1,2) AS B
   ON A.NTWRK_ACTVTY_ID = B.ntwrk_actvty_id
  AND A.RATED_TMSTMP    = B.RATED_TMSTMP
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[10]}'
  AND A.DATA_DATE_P <= '${PREV_DATE_DATE[1]}'
  AND A.CHRGD_SUBS_TYP  = '1'          /* 1: Postpaid */
);

INSERT INTO ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY
SELECT
     A.NTWRK_ACTVTY_ID 
    ,A.hr_key                   AS HR
    ,cast(coalesce(A.ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,A.sb_acct_id               AS DEFND_VAL_ID
    ,A.sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,A.sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,A.rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,A.ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(A.sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,A.sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,A.usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,A.prmry_offr_id            AS MAIN_OFFER_ID
    ,A.chrgd_acct_id            AS CHRGD_ACCT_ID
    ,A.chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,A.chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,A.chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,A.chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,A.chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,A.bll_cycl_id              AS BLL_CYCL_ID
    ,A.chrg_offr_id             AS CHRGD_PROD_ID
    ,cast(A.sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,A.sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,A.actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)    AS USG_TYPE_CD
    ,A.process_name_p           AS PROCESS_NAME
    ,A.fle_dt                   AS FILE_DT
    ,'${DATE_DATE}'             as DATA_DT
-- FROM ${DB_BASE}.DWB_NTWRK_VCE_USG_SB_ACCT AS A
FROM  DTPHTT.TMP_DWB_NTWRK_VCE_USG_SB_ACCT_NEW AS A
INNER JOIN 
(SELECT NTWRK_ACTVTY_ID,RATED_TMSTMP FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4 GROUP BY 1,2) AS B
   ON A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
  AND A.RATED_TMSTMP    = B.RATED_TMSTMP
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[20]}'
  AND A.DATA_DATE_P <= '${PREV_DATE_DATE[11]}'
  AND A.CHRGD_SUBS_TYP  = '1'          /* 1: Postpaid */
;

INSERT INTO ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY
SELECT
     A.NTWRK_ACTVTY_ID 
    ,A.hr_key                   AS HR
    ,cast(coalesce(A.ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,A.sb_acct_id               AS DEFND_VAL_ID
    ,A.sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,A.sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,A.rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,A.ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(A.sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,A.sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,A.usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,A.prmry_offr_id            AS MAIN_OFFER_ID
    ,A.chrgd_acct_id            AS CHRGD_ACCT_ID
    ,A.chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,A.chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,A.chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,A.chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,A.chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,A.bll_cycl_id              AS BLL_CYCL_ID
    ,A.chrg_offr_id             AS CHRGD_PROD_ID
    ,cast(A.sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,A.sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,A.actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)    AS USG_TYPE_CD
    ,A.process_name_p           AS PROCESS_NAME
    ,A.fle_dt                   AS FILE_DT
    ,'${DATE_DATE}'             as DATA_DT
-- FROM ${DB_BASE}.DWB_NTWRK_VCE_USG_SB_ACCT AS A
FROM  DTPHTT.TMP_DWB_NTWRK_VCE_USG_SB_ACCT_NEW AS A
INNER JOIN 
(SELECT NTWRK_ACTVTY_ID,RATED_TMSTMP FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4 GROUP BY 1,2) AS B
   ON A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
  AND A.RATED_TMSTMP    = B.RATED_TMSTMP
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[30]}'
  AND A.DATA_DATE_P <= '${PREV_DATE_DATE[21]}'
  AND A.CHRGD_SUBS_TYP  = '1'          /* 1: Postpaid */
;

INSERT INTO ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY
SELECT
     A.NTWRK_ACTVTY_ID 
    ,A.hr_key                   AS HR
    ,cast(coalesce(A.ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,A.sb_acct_id               AS DEFND_VAL_ID
    ,A.sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,A.sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,A.rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,A.ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(A.sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,A.sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,A.usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,A.prmry_offr_id            AS MAIN_OFFER_ID
    ,A.chrgd_acct_id            AS CHRGD_ACCT_ID
    ,A.chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,A.chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,A.chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,A.chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,A.chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,A.bll_cycl_id              AS BLL_CYCL_ID
    ,A.chrg_offr_id             AS CHRGD_PROD_ID
    ,cast(A.sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,A.sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,A.actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)    AS USG_TYPE_CD
    ,A.process_name_p           AS PROCESS_NAME
    ,A.fle_dt                   AS FILE_DT
    ,'${DATE_DATE}'             as DATA_DT
-- FROM ${DB_BASE}.DWB_NTWRK_VCE_USG_SB_ACCT AS A
FROM  DTPHTT.TMP_DWB_NTWRK_VCE_USG_SB_ACCT_NEW AS A
INNER JOIN 
(SELECT NTWRK_ACTVTY_ID,RATED_TMSTMP FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4 GROUP BY 1,2) AS B
   ON A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
  AND A.RATED_TMSTMP    = B.RATED_TMSTMP
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[45]}'
  AND A.DATA_DATE_P <= '${PREV_DATE_DATE[31]}'
  AND A.CHRGD_SUBS_TYP  = '1'          /* 1: Postpaid */
;

/* 6. Qualify keep lasted record. */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP5;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP5
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT T.*
  FROM (
  SELECT *,rank() over (partition by NTWRK_ACTVTY_ID order by ntwk_acty_stat_dttm desc) as seq
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY
  ) AS T
  WHERE T.seq = 1
 );

/* 7. Record normal adjustment in current_date. */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP6;

CREATE TABLE ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP6
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT T1.*
  FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1 AS T1,
       (SELECT NTWRK_ACTVTY_ID,RATED_TMSTMP FROM ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3 GROUP BY 1,2) AS T3
  WHERE T1.NTWRK_ACTVTY_ID = T3.NTWRK_ACTVTY_ID
    AND T1.RATED_TMSTMP    = T3.RATED_TMSTMP
);

/* 8. Merge temp1, temp3, temp4 + temp5(adj) + temp6(adj). */
DROP TABLE IF EXISTS ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS;

-- temp1
CREATE TABLE ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT
     A.NTWRK_ACTVTY_ID AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.RATED_TMSTMP    AS NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.CHRGD_SUBS_TYP  AS PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.ACTVTY_TMSTMP   AS NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,CAST('${DATE_DATE}' AS STRING) AS DATA_DT
    ,CAST(0 AS INT)                 AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1 AS A
);

-- temp3
INSERT INTO ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS
SELECT
     A.NTWRK_ACTVTY_ID AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.RATED_TMSTMP    AS NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.CHRGD_SUBS_TYP  AS PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.ACTVTY_TMSTMP   AS NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,'${DATE_DATE}' AS DATA_DT
    ,0              AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3 AS A;

-- temp4
INSERT INTO ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS
SELECT
     A.NTWRK_ACTVTY_ID AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.RATED_TMSTMP    AS NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.CHRGD_SUBS_TYP  AS PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.ACTVTY_TMSTMP   AS NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,'${DATE_DATE}' AS DATA_DT
    ,0              AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4 AS A;

-- temp5(record previous.)
INSERT INTO ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS
SELECT
     A.NTWRK_ACTVTY_ID AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,'${DATE_DATE}' AS DATA_DT
    ,1              AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP5 AS A;

-- temp6(record previous.)
INSERT INTO ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS
SELECT
     A.NTWRK_ACTVTY_ID AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.RATED_TMSTMP    AS NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.CHRGD_SUBS_TYP  AS PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.ACTVTY_TMSTMP   AS NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,'${DATE_DATE}' AS DATA_DT
    ,1              AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP6 AS A;

/*
-- Prepaid
-- 
INSERT INTO ${DB_STAGE}.VCE_USG_SB_ACCT_T01
SELECT
     A.NTWRK_ACTVTY_ID          AS NTWK_ACTY_ID
    ,A.HR
    ,A.NTWRK_ACTY_CHRG_AMT
    ,A.DEFND_VAL_ID
    ,A.DEFND_VAL_FEE_TYPE_CD
    ,A.DEFND_VAL_FEE_CLASS_CD
    ,A.RATED_TMSTMP             AS NTWK_ACTY_START_DTTM
    ,A.NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,A.SUB_ACCT_CHRG_AMT
    ,A.SUB_ACCT_CHRG_UOM_CD
    ,A.USG_SRVC_PROD_ID
    ,A.MAIN_OFFER_ID
    ,A.CHRGD_ACCT_ID
    ,A.CHRGD_SBSCRPN_ID
    ,A.CHRGD_ACCS_METH_ID
    ,A.DEFND_VAL_CHRG_DUR_MEAS
    ,A.DEFND_VAL_CHRG_DUR_UOM_CD
    ,A.NTWRK_ACTY_RERATED_IND
    ,A.CHRGD_SUBS_TYP           AS PRE_PST_NOW_PMT_CD
    ,A.BLL_CYCL_ID
    ,A.CHRGD_PROD_ID
    ,A.NTWK_ACTY_BAL_AFT_AMT
    ,A.NTWK_ACTY_BAL_UOM_CD
    ,A.ACTVTY_TMSTMP            AS NTWK_ACTY_STAT_DTTM
    ,A.USG_TYPE_CD
    ,A.PROCESS_NAME
    ,A.FILE_DT
    ,'${DATE_DATE}'             AS DATA_DT
    ,0                          AS ADJUSTMENT_FLAG
FROM  ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1 AS A
WHERE A.CHRGD_SUBS_TYP = '0'; -- 0: Prepaid
*/

REFRESH ${DB_STAGE}.VCE_USG_SB_ACCT_T01_POS;

-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_RANK1;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP1;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP2;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP3;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP4;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP45DAY;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP5;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_T_SUB_ACCT_VCE_POS_TEMP6;

