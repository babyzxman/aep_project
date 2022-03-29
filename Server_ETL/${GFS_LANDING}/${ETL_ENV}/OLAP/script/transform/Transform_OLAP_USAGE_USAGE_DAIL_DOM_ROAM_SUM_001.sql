/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_DOM_ROAM_SUM_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_DOM_ROAM_SUM
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_DOM_ROAM_SUM
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.DAIL_DOM_ROAM_SUM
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
#  1.0     Thanyalak S.            2020-11-23              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01;

CREATE EXTERNAL TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT(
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

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01(
	strt_call_dttm TIMESTAMP,
	up_volumn DECIMAL(12,0),
	down_volumn DECIMAL(12,0),
	plmn VARCHAR(20));

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 0 AND 3;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 4 AND 7;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 8 AND 11;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 12 AND 15;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 16 AND 19;

INSERT INTO ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01
SELECT strt_call_dttm,up_volumn,down_volumn,plmn
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT
WHERE file_date_p  = '${DATE_DATE}'
AND hour_key_p BETWEEN 20 AND 23;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T02;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T02 AS(
SELECT 
    strt_call_dttm::DATE AS CALL_START_DT
    ,CASE WHEN PLMN = '52047' THEN 18 ELSE 1309 END AS NTWK_OPR_ID
    ,0 AS VC_MOU
    ,0 AS VC_DURN
    ,0 AS VC_CNT
    ,0 AS SMS_CNT
    ,Sum(UP_VOLUMN + DOWN_VOLUMN) AS DATA_NBYTE
    ,Count(*) AS DATA_CNT
    ,'20' AS COMP_CD
FROM  ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01 NTWK_ACTY_DOM_ROAMG
GROUP BY 1,2,9);

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    CALL_START_DT,
    NTWK_OPR_ID,
    VC_MOU,
    VC_DURN,
    VC_CNT,
    SMS_CNT,
    DATA_NBYTE,
    DATA_CNT,
    COMP_CD,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
    --dw_last_update_time
)SELECT
    CALL_START_DT,
    NTWK_OPR_ID,
    VC_MOU,
    VC_DURN,
    VC_CNT,
    SMS_CNT,
    DATA_NBYTE,
    DATA_CNT,
    COMP_CD,
    CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT,
    CAST('9999-12-31 23:59:59' AS TIMESTAMP)       AS REC_END_DT,
    0           AS REC_DELETED_FLAG,
    NULL        AS CTL_ID,
    NULL        AS INS_PROC_NAME,
    NULL        AS INS_TXF_BATCHID,
    NULL        AS UPD_PROC_NAME,
    NULL        AS UPD_TXF_BATCHID ,
    DATE '${DATE_DATE}'  AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T02;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01;
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T02;
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_DOM_ROAM_SUM_T01_EXT;
