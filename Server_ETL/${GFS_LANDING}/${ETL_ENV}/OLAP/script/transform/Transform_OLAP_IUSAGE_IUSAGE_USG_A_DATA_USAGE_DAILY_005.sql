/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_DATA_USAGE_DAILY_005.sql
#  Project              :  DTAC - AEP
#  Process name    	:  IUSAGE_USG_A_DATA_USAGE_DAILY.sql 
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_DATA_USAGE_DAILY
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
#  1.0     Thanyalak S.            2020-09-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
/*step 4. Insert data for country information into temp table.*/
DROP TABLE IF EXISTS ${DB_STAGE}.DIM_COUNTRYDEF_TMP1_DTA;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DIM_COUNTRYDEF_TMP1_DTA (
        countrycode INT,
        name_lang1 STRING,
        name_lang2 STRING,
        name_lang3 STRING,
        countrycode_var STRING
)ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

insert into ${DB_STAGE}.DIM_COUNTRYDEF_TMP1_DTA
select cast(COUNTRYCODE as INT) as COUNTRYCODE,
        NAME_LANG1,
        NAME_LANG2,
        NAME_LANG3,
        cast(COUNTRYCODE as STRING) AS COUNTRYCODE_var
From DTPHTC.DIM_CBS_TB_COUNTRYDEF;

/*step 5. Insert data about usage service type  information into temp table.*/
DROP TABLE IF EXISTS ${DB_STAGE}.DWR_DIM_USG_SVC_TYPE_DTA;

CREATE TABLE ${DB_STAGE}.DWR_DIM_USG_SVC_TYPE_DTA(
	USG_SRVC_PROD_ID STRING,
	CALL_NATION STRING,
	USG_SRVC_PROD_NM STRING,
	CALL_TYPE_CAT STRING,
	CALL_TYPE_GRP STRING,
	CALL_TYPE_SUB_GRP STRING,
	DATA_CHRG_METH STRING,
	DATA_CONNECTIVITY STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

insert into ${DB_STAGE}.DWR_DIM_USG_SVC_TYPE_DTA
select 
	USG_SRVC_PROD_ID,
	CALL_NATION,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH,
    DATA_CONNECTIVITY
From DTPHTB.DWR_DIM_USG_SVC_TYPE
Where rcrd_end_dt='9999-12-31 23:59:59';
/*step 6. Insert data about subaccounttype charge amount into temp table.*/
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_DTA_SB_ACCT_CHRGD_TMP1;

CREATE TABLE ${DB_STAGE}.DWT_DTA_SB_ACCT_CHRGD_TMP1(
NTWRK_ACTVTY_ID STRING,
CHRGD_SBSCRPN_ID BIGINT,
CHRGD_ACCS_METH_ID STRING,
NTWK_ACTY_CHRG_DEBT_AMT DECIMAL(18,4),
NTWK_ACTY_CHRG_AMT_MAIN DECIMAL(38,6),
NTWK_ACTY_CHRG_AMT_BONUS DECIMAL(38,6),
NTWK_ACTY_CHRG_AMT_ALL_BONUS DECIMAL(38,6),
NTWK_ACTY_CHRG_AMT_BONUS_HAPPY DECIMAL(38,6),
NTWK_ACTY_CHRG_AMT_OTHER DECIMAL(38,6),
NTWK_ACTY_CHRG_AMT_LOAN DECIMAL(38,6),
VAS_IND_POCK INTEGER,
CHRG_BYTE_OTHER DECIMAL(38,6),
CHRG_BYTE DECIMAL(38,6),
CHRG_TIME_OTHER DECIMAL(38,6),
CHRG_TIME DECIMAL(38,6),
NTWK_ACTY_START_DTTM TIMESTAMP
)PARTITIONED BY (hr_key INT , process_name_p STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DATA_USG_TMP3;

CREATE TABLE ${DB_STAGE}.IUSAGE_DATA_USG_TMP3
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
Select CAST(DEFND_VAL_SRC_CD_VAL AS STRING) AS DEFND_VAL_SRC_CD_VAL,
DEFND_VAL_CLASS_TYPE_GRP_NM
From DTPHTA.MAPP_POCKET
Group by 1,2);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DATA_USG_TMP4;

CREATE TABLE ${DB_STAGE}.IUSAGE_DATA_USG_TMP4(
	defnd_val_src_cd_val STRING,
	defnd_val_class_type_grp_nm VARCHAR(20),
	ntwk_acty_id STRING,
	hr INT,
	ntwrk_acty_chrg_amt DECIMAL(38,4),
	defnd_val_id STRING,
	defnd_val_fee_type_cd INT,
	defnd_val_fee_class_cd BIGINT,
	ntwk_acty_start_dttm TIMESTAMP,
	ntwk_acty_appl_chrg_seq_num BIGINT,
	sub_acct_chrg_amt DECIMAL(38,4),
	sub_acct_chrg_uom_cd STRING,
	usg_srvc_prod_id INT,
	main_offer_id STRING,
	chrgd_acct_id STRING,
	chrgd_sbscrpn_id BIGINT,
	chrgd_accs_meth_id STRING,
	defnd_val_chrg_dur_meas INT,
	defnd_val_chrg_dur_uom_cd STRING,
	ntwrk_acty_rerated_ind INT,
	pre_pst_now_pmt_cd STRING,
	bll_cycl_id STRING,
	chrgd_prod_id STRING,
	ntwk_acty_bal_aft_amt DECIMAL(38,4),
	ntwk_acty_bal_uom_cd STRING,
	ntwk_acty_stat_dttm TIMESTAMP,
	usg_type_cd STRING,
	file_dt STRING,
	execution_id BIGINT,
	data_dt STRING
)PARTITIONED BY (process_name STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

INSERT INTO ${DB_STAGE}.IUSAGE_DATA_USG_TMP4 partition(process_name)
SELECT
	B.defnd_val_src_cd_val AS defnd_val_src_cd_val,
	B.defnd_val_class_type_grp_nm AS defnd_val_class_type_grp_nm,
	ntwk_acty_id,
	hr,
	ntwrk_acty_chrg_amt,
	defnd_val_id,
	defnd_val_fee_type_cd,
	defnd_val_fee_class_cd,
	ntwk_acty_start_dttm,
	ntwk_acty_appl_chrg_seq_num,
	sub_acct_chrg_amt,
	sub_acct_chrg_uom_cd,
	usg_srvc_prod_id,
	main_offer_id,
	chrgd_acct_id,
	chrgd_sbscrpn_id,
	chrgd_accs_meth_id,
	defnd_val_chrg_dur_meas,
	defnd_val_chrg_dur_uom_cd,
	ntwrk_acty_rerated_ind,
	pre_pst_now_pmt_cd,
	bll_cycl_id,
	chrgd_prod_id,
	ntwk_acty_bal_aft_amt,
	ntwk_acty_bal_uom_cd,
	ntwk_acty_stat_dttm,
	usg_type_cd,
	file_dt,
	execution_id,
	data_dt,
    process_name
From DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY as A
Left Join ${DB_STAGE}.IUSAGE_DATA_USG_TMP3 as B
On A.DEFND_VAL_ID = B.DEFND_VAL_SRC_CD_VAL
Where A.data_dt = '${DATE_DATE}' --# Business_date
and pre_pst_now_pmt_cd = '0'
and A.usg_type_cd ='DATA'
;

INSERT INTO ${DB_STAGE}.IUSAGE_DATA_USG_TMP4 partition(process_name)
SELECT
	B.defnd_val_src_cd_val AS defnd_val_src_cd_val,
	B.defnd_val_class_type_grp_nm AS defnd_val_class_type_grp_nm,
	ntwk_acty_id,
	hr,
	ntwrk_acty_chrg_amt,
	defnd_val_id,
	defnd_val_fee_type_cd,
	defnd_val_fee_class_cd,
	ntwk_acty_start_dttm,
	ntwk_acty_appl_chrg_seq_num,
	sub_acct_chrg_amt,
	sub_acct_chrg_uom_cd,
	usg_srvc_prod_id,
	main_offer_id,
	chrgd_acct_id,
	chrgd_sbscrpn_id,
	chrgd_accs_meth_id,
	defnd_val_chrg_dur_meas,
	defnd_val_chrg_dur_uom_cd,
	ntwrk_acty_rerated_ind,
	pre_pst_now_pmt_cd,
	bll_cycl_id,
	chrgd_prod_id,
	ntwk_acty_bal_aft_amt,
	ntwk_acty_bal_uom_cd,
	ntwk_acty_stat_dttm,
	usg_type_cd,
	file_dt,
	execution_id,
	data_dt,
    process_name
From DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY as A
Left Join ${DB_STAGE}.IUSAGE_DATA_USG_TMP3 as B
On A.DEFND_VAL_ID = B.DEFND_VAL_SRC_CD_VAL
Where A.data_dt = '${DATE_DATE}' --# Business_date
and pre_pst_now_pmt_cd = '1'
and A.usg_type_cd ='DATA'
;

insert into ${DB_STAGE}.DWT_DTA_SB_ACCT_CHRGD_TMP1 partition(hr_key, process_name_p)
select
NTWK_ACTY_ID AS NTWRK_ACTVTY_ID,
CHRGD_SBSCRPN_ID AS CHRGD_SBSCRPN_ID,
CHRGD_ACCS_METH_ID AS CHRGD_ACCS_METH_ID,
0.0000 AS NTWK_ACTY_CHRG_DEBT_AMT,
CAST(SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
      COALESCE(SUB_ACCT_CHRG_AMT,0) 
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_MAIN,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_BONUS,
CAST(SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
      COALESCE(SUB_ACCT_CHRG_AMT,0) 
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_OTHER,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_LOAN,
    CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END)
AS INTEGER) AS VAS_IND_POCK,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Byte' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_BYTE_OTHER,
CAST(SUM(CASE WHEN SUB_ACCT_CHRG_UOM_CD = 'Byte' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_BYTE,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Second' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_TIME_OTHER,
CAST(SUM(CASE WHEN SUB_ACCT_CHRG_UOM_CD = 'Second' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_TIME,
NTWK_ACTY_START_DTTM AS NTWK_ACTY_START_DTTM,
HR AS HR_KEY,
PROCESS_NAME AS PROCESS_NAME_P
FROM ${DB_STAGE}.IUSAGE_DATA_USG_TMP4
WHERE pre_pst_now_pmt_cd = '0'
group by 1,2,3,4,16,17,18;

insert into ${DB_STAGE}.DWT_DTA_SB_ACCT_CHRGD_TMP1 partition(hr_key, process_name_p)
select
NTWK_ACTY_ID AS NTWRK_ACTVTY_ID,
CHRGD_SBSCRPN_ID AS CHRGD_SBSCRPN_ID,
CHRGD_ACCS_METH_ID AS CHRGD_ACCS_METH_ID,
0.0000 AS NTWK_ACTY_CHRG_DEBT_AMT,
CAST(SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
      COALESCE(SUB_ACCT_CHRG_AMT,0) 
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_MAIN,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_BONUS,
CAST(SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
      COALESCE(SUB_ACCT_CHRG_AMT,0) 
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_OTHER,
CAST(SUM(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS NTWK_ACTY_CHRG_AMT_LOAN,
    CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END)
AS INTEGER) AS VAS_IND_POCK,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Byte' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_BYTE_OTHER,
CAST(SUM(CASE WHEN SUB_ACCT_CHRG_UOM_CD = 'Byte' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_BYTE,
CAST(SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Second' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_TIME_OTHER,
CAST(SUM(CASE WHEN SUB_ACCT_CHRG_UOM_CD = 'Second' THEN
   COALESCE(SUB_ACCT_CHRG_AMT,0)
END) AS DECIMAL(38,6)) AS CHRG_TIME,
NTWK_ACTY_START_DTTM AS NTWK_ACTY_START_DTTM,
HR AS HR_KEY,
PROCESS_NAME AS PROCESS_NAME_P
FROM ${DB_STAGE}.IUSAGE_DATA_USG_TMP4
WHERE pre_pst_now_pmt_cd = '1'
group by 1,2,3,4,16,17,18;


