/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_DOM_ROAMG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_DOM_ROAMG
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_DOM_ROAMG
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.DAIL_DOM_ROAMG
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
#  1.0     Thanyalak S.            2020-11-19              Initial Version
#  2.0     Watcharin Ko.           2022-08-31              Add condition PLMN = 52099 to INOP0002 --TRUE MOVE
#  3.0	   Weerasak M.			   2023-02-08			   Add LPAD for LAC and CELL_ID at ORIGNG_CELL_SITE_ID
#  4.0     Nattawut K.             2023-10-11              Add condition PLMN = 52019 to INOP0002 --TRUE MOVE
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01;

CREATE EXTERNAL TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT (
    file_id INT,
    file_name VARCHAR(600),
    original_filename VARCHAR(600),
    rcrd_type INT,
    a_numb VARCHAR(128),
    b_numb VARCHAR(128),
    artm_type INT,
    strt_call_dttm TIMESTAMP,
    durn DECIMAL(10,0),
    up_volumn DECIMAL(12,0),
    down_volumn DECIMAL(12,0),
    imsi_numb VARCHAR(64),
    imei_numb VARCHAR(80),
    lac VARCHAR(40),
    cell_id VARCHAR(40),
    sgsn_addr VARCHAR(60),
    pdp_addr VARCHAR(60),
    cdr_stts VARCHAR(4),
    plmn VARCHAR(20),
    rattype INT,
    enode_b VARCHAR(40),
    source_file_name VARCHAR(40),
    file_rcrd_seqn INT,
    file_date VARCHAR(50),
    execution_id INT,
    load_date TIMESTAMP,
    load_user VARCHAR(80),
    process_name VARCHAR(600),
    load_date_p VARCHAR(50),
    file_date_p VARCHAR(50),
    hour_key_p int
) AS
COPY 
FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphto.db/dwo_md_data_roaming/*/*/*/*'
PARQUET (hive_partition_cols='LOAD_DATE_P,FILE_DATE_P,HOUR_KEY_P',allow_no_match='true');

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01 (
    a_numb VARCHAR(128),
    b_numb VARCHAR(128),
    strt_call_dttm TIMESTAMP,
    durn DECIMAL(10,0),
    up_volumn DECIMAL(12,0),
    down_volumn DECIMAL(12,0),
    lac VARCHAR(40),
    cell_id VARCHAR(40),
    plmn VARCHAR(20),
    file_date VARCHAR(50));

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT A_NUMB
      ,B_NUMB
      ,STRT_CALL_DTTM
      ,DURN
      ,UP_VOLUMN
      ,DOWN_VOLUMN
      ,LAC
      ,CELL_ID
      ,PLMN
      ,FILE_DATE
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE STRT_CALL_DTTM BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND CAST(FILE_DATE_P AS DATE) BETWEEN '${DATE_DATE}'::DATE AND '${NEXT_DATE_DATE}'::DATE
;
--AND hour_key_p BETWEEN 0 AND 3;
/*
INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT    a_numb,
    b_numb,
    strt_call_dttm,
    durn,
    up_volumn,
    down_volumn,
    lac,
    cell_id,
    plmn,
    file_date
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE strt_call_dttm BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP - 1 AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND hour_key_p BETWEEN 4 AND 7;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT    a_numb,
    b_numb,
    strt_call_dttm,
    durn,
    up_volumn,
    down_volumn,
    lac,
    cell_id,
    plmn,
    file_date
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE strt_call_dttm BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP - 1 AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND hour_key_p BETWEEN 8 AND 11;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT    a_numb,
    b_numb,
    strt_call_dttm,
    durn,
    up_volumn,
    down_volumn,
    lac,
    cell_id,
    plmn,
    file_date
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE strt_call_dttm BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP - 1 AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND hour_key_p BETWEEN 12 AND 15;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT    a_numb,
    b_numb,
    strt_call_dttm,
    durn,
    up_volumn,
    down_volumn,
    lac,
    cell_id,
    plmn,
    file_date
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE strt_call_dttm BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP - 1 AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND hour_key_p BETWEEN 16 AND 19;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01
SELECT    a_numb,
    b_numb,
    strt_call_dttm,
    durn,
    up_volumn,
    down_volumn,
    lac,
    cell_id,
    plmn,
    file_date
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT
WHERE strt_call_dttm BETWEEN '${DATE_DATE} 00:00:00'::TIMESTAMP - 1 AND '${DATE_DATE} 23:59:59'::TIMESTAMP
AND hour_key_p BETWEEN 20 AND 23;
*/
DROP TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01_EXT;

-- VOL_NTWK_ACTY_DOM_ROAMG 39
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T02;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T02 AS (
SELECT ROAM.STRT_CALL_DTTM AS NTWK_ACTY_START_DTTM
      ,TRIM(ROAM.PLMN)||TRIM(LPAD(ROAM.LAC,5,'0'))||TRIM(LPAD(ROAM.CELL_ID,5,'0')) AS ORIGNG_CELL_SITE_ID
      ,LKP.SKEY_SUB_ID AS ORIGNG_SBSCRPN_ID
      ,ROAM.UP_VOLUMN + ROAM.DOWN_VOLUMN AS TTL_DATA_VOL_NUM
      ,CASE  ROAM.PLMN WHEN '52047' THEN 'INOP0005' /*TOT*/
                       WHEN '52099' THEN 'INOP0002' /*TrueMove*/
		       WHEN '52019' THEN 'INOP0002' /*TrueMove*/
                       ELSE 'INOP0099' /*DTAC to DTN*/ END AS ORIGNG_ROAMG_NTWK_OPR_ID
/*    (Coalesce(Trim(A_NUMB),'') || '_' || Coalesce(Trim(B_NUMB),'') || '_' ||
    Coalesce(Cast(STRT_CALL_DTTM AS DATE)||'','') || '_'  ||
    Coalesce(Trim(Cast(STRT_CALL_DTTM AS CHAR(8))),'')  || '_'  ||
    Coalesce(Trim(Cast(DURN AS VARCHAR)), '') || '_'  ||
    Coalesce(Trim(Cast(UP_VOLUMN AS VARCHAR)), '') || '_'  ||
    Coalesce(Trim(Cast(DOWN_VOLUMN AS VARCHAR)), '')) AS NTWK_ACTY_ID

    ,DURN AS DUR_MEAS
    ,'3' AS DUR_UOM_CD
*/
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T01 AS ROAM
LEFT  JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS LKP
ON    ROAM.A_NUMB = LKP.MSISDN_ENCR 
AND   ROAM.STRT_CALL_DTTM BETWEEN LKP.START_DATE AND LKP.END_DATE
);

-- VOL_NTWK_ACTY_SBSCRPN 63
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T03;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T03 AS (
SELECT ORIGNG_SBSCRPN_ID
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T02
GROUP BY 1
);

-- VOL_SBSCRPN_DOM_ROAMG 80
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T04;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T04 AS(
SELECT ROAM.ORIGNG_SBSCRPN_ID AS SBSCRPN_ID
      ,COALESCE(PROF.COMP_CD,'20') AS COMP_CD
      ,PROF.ACCT_TYPE_CD
      ,PROF.ACCT_CLASS_CD
      ,CASE WHEN (CASE WHEN CAST(PROF.SWTCH_OFF_DT AS DATE) = '9999-12-31' OR PROF.SWTCH_OFF_DT IS NULL 
                       THEN (CAST('${DATE_DATE}' AS DATE) - COALESCE(COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.PREV_DTAC_SWTCH_ON_DT AS DATE)), 
                                                                     COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.SWTCH_ON_DT AS DATE)))
                            ) +1
                       ELSE (CAST(PROF.SWTCH_OFF_DT AS DATE) - COALESCE(COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.PREV_DTAC_SWTCH_ON_DT AS DATE)),
                                                                        COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.SWTCH_ON_DT AS DATE)))
                            )+ 1
                  END) <= 90 OR
                 (CASE WHEN CAST(PROF.SWTCH_OFF_DT AS DATE) = '9999-12-31' OR PROF.SWTCH_OFF_DT IS NULL 
                       THEN (CAST('${DATE_DATE}' AS DATE) - COALESCE(COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.PREV_DTAC_SWTCH_ON_DT AS DATE)),
                                                                     COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.SWTCH_ON_DT AS DATE)))
                            ) +1
                       ELSE (CAST(PROF.SWTCH_OFF_DT AS DATE) - COALESCE(COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.PREV_DTAC_SWTCH_ON_DT AS DATE)),
                                                                        COALESCE(SPCL.FRST_RFLL_DATE, CAST(PROF.SWTCH_ON_DT AS DATE)))
                            )+ 1
                       END) <= 90
            THEN 'Newbies'
            ELSE 'Existing' END AS AOU_SEG
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T03 AS ROAM
LEFT  JOIN ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS PROF
ON    ROAM.ORIGNG_SBSCRPN_ID = PROF.SBSCRPN_ID
AND   PROF.DAY_ID = '${DATE_DATE}'
LEFT  JOIN ${DB_AGG}.DIM_SPCL_SIM AS SPCL
ON    ROAM.ORIGNG_SBSCRPN_ID = SPCL.SBSCRPN_ID
WHERE SPCL.SBSCRPN_ID IS NULL
OR    COALESCE(SPCL.FRST_RFLL_DATE, DATE'${DATE_DATE}'+1) <= DATE'${DATE_DATE}'
);

-- VOL_DAIL_DOM_ROAMG 134
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T05;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T05 AS (
SELECT CAST(NTWK_ACTY_DOM_ROAMG.NTWK_ACTY_START_DTTM AS DATE) AS CALL_START_DT
      ,NTWK_ACTY_DOM_ROAMG.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
      ,COALESCE(MAST_CELL_SITE.PROVINCE_CD,'-1') AS PROVNC_CD
      ,COALESCE(MAST_CELL_SITE.AMPHUR_CD,'-1') AS AMPHUR_CD
      ,COALESCE(MAST_CELL_SITE.TUMBON_CD,'-1') AS TUMBON_CD
      ,COALESCE(VOL_SBSCRPN_DOM_ROAMG.COMP_CD,'20') AS COMP_CD
      ,COALESCE(VOL_SBSCRPN_DOM_ROAMG.ACCT_TYPE_CD,'0') AS ACCT_TYPE_CD
      ,COALESCE(VOL_SBSCRPN_DOM_ROAMG.ACCT_CLASS_CD,'I') AS ACCT_CLASS_CD
      ,COALESCE(VOL_SBSCRPN_DOM_ROAMG.AOU_SEG,'Newbies') AS AOU_SEG
      ,NTWK_ACTY_DOM_ROAMG.ORIGNG_ROAMG_NTWK_OPR_ID AS ROAMG_NTWK_OPR_ID
      ,CAST(CASE WHEN MAST_CELL_SITE.SITE_ID LIKE '%G18' THEN '2G'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%U08' THEN '3G 850MHz'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%U21' THEN '3G 2100MHz'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%L21' THEN '4G 2100MHz'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%L23' THEN '4G 2300MHz'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%L18' THEN '4G 1800MHz'
                 WHEN MAST_CELL_SITE.SITE_ID LIKE '%E18' THEN '4G 1800MHz'
                 ELSE 'N/A' END AS VARCHAR(15)) AS ROAMG_NTWK_CONN
      ,CAST(Sum(CAST(COALESCE(NTWK_ACTY_DOM_ROAMG.TTL_DATA_VOL_NUM) AS DECIMAL(30,2))) AS DECIMAL(30,2)) AS VOL
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T02 AS NTWK_ACTY_DOM_ROAMG
LEFT  JOIN ${DB_AGG}.MAST_CELL_SITE AS MAST_CELL_SITE
ON    NTWK_ACTY_DOM_ROAMG.ORIGNG_CELL_SITE_ID = MAST_CELL_SITE.CELL_ID
LEFT  JOIN ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T04 AS VOL_SBSCRPN_DOM_ROAMG
ON    VOL_SBSCRPN_DOM_ROAMG.SBSCRPN_ID = NTWK_ACTY_DOM_ROAMG.ORIGNG_SBSCRPN_ID
--LEFT JOIN DTPVTA.UOM AS UOM
--ON UOM.UOM_CD = 4 /*BYTE*/
--WHERE NTWK_ACTY_DOM_ROAMG.SRVC_TYPE_NM = 'DATA'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
);

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    CALL_START_DT,
    CELL_SITE_ID,
    PROVNC_CD,
    AMPHUR_CD,
    TUMBON_CD,
    SRVC_TYPE_NM,
    COMP_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    AOU_SEG,
    VOL,
    UOM_NM,
    RATE,
    ROAMG_NTWK_OPR_ID,
    ROAMG_NTWK_CONN,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    BUSINESS_DATE,
    EXECUTION_ID,
    PROCESS_NAME,
    DW_LAST_UPDATE_TIME
)
SELECT CALL_START_DT,
    CELL_SITE_ID,
    PROVNC_CD,
    AMPHUR_CD,
    TUMBON_CD,
    'DATA' AS SRVC_TYPE_NM,
    COMP_CD,
    CAST(ACCT_TYPE_CD AS INT) AS ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    AOU_SEG,
    VOL,
    'BYTE' AS UOM_NM,
    CAST(NULL AS numeric(18,4)) AS RATE,
    ROAMG_NTWK_OPR_ID,
    ROAMG_NTWK_CONN,
    CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP)  AS REC_START_DT,
    CAST('9999-12-31 23:59:59' AS TIMESTAMP)    AS REC_END_DT,
    0                   AS REC_DELETED_FLAG,
    NULL                AS CTL_ID,
    NULL                AS INS_PROC_NAME,
    NULL                AS INS_TXF_BATCHID,
    NULL                AS UPD_PROC_NAME,
    NULL                AS UPD_TXF_BATCHID ,
    DATE '${DATE_DATE}'      AS BUSINESS_DATE,
    '${EXECUTION_ID}'        AS EXECUTION_ID,
    '${PROCESS_NAME}'        AS PROCESS_NAME,
    CURRENT_TIMESTAMP(0)     AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAMG_T05
;

