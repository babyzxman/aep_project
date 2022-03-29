/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_SNP_DAIL_SLNT_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SNP_DAIL_SLNT
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  IUSAGE_SNP_DAIL_SLNT
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.SNP_DAIL_SLNT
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
#  1.0     Thanyalak S.            2020-11-04              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_T01;

CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_T01 AS (
    SELECT
	ntwk_acty_start_dttm,
	CAST(ntwk_acty_start_dt AS VARCHAR(20)) AS ntwk_acty_start_dt,
	srvc_type_cd,
	airtm_type_cd,
	CAST(sbscrpn_id AS DECIMAL(30,4)) AS sbscrpn_id,
	CAST(acct_id AS DECIMAL(30,4)) AS acct_id,
	onnet_offnet_ind,
	trnst_intrconn_ntwk_cd,
	CAST(trnst_geog_area_id AS VARCHAR(20)) AS trnst_geog_area_id,
	ntwk_acty_dirctn_cd,
	incmng_outgng_ind,
	peak_off_peak_period,
	origng_srvc_num_val,
	origng_ntwk_cd,
	origng_optr_id,
	CAST(trmntng_nmbr AS VARCHAR(20)) AS trmntng_nmbr,
	trmng_optr_id,
	trmng_vmsc_ntwk_cd,
	poi_optr_id,
	co_party_id,
	intrconn_party_id,
	net_acty_path_type_cd,
	ntwk_acty_intrconn_type_cd,
	ntwk_acty_cmpltn_class_cd,
	CAST(calld_from_geog_area_id AS VARCHAR(20)) AS calld_from_geog_area_id,
	CAST(calld_to_geog_area_id AS VARCHAR(20)) AS calld_to_geog_area_id,
	no_of_events,
	net_acty_dur_tm,
	sum_of_actl_dur,
	sum_of_mou,
	ntwk_acty_raw_qty,
	ntwk_acty_actl_amt,
	CAST(data_date AS VARCHAR(20)) AS data_date
FROM dtphtc.ic_usage_daily
WHERE ntwk_acty_start_dt = '${DATE_DATE}'
AND NTWK_ACTY_DIRCTN_CD = 1);

DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_T02;

CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_T02 (
    ntwk_acty_start_dttm TIMESTAMP,
	ntwk_acty_start_dt VARCHAR(20),
	srvc_type_cd INT,
	airtm_type_cd INT,
	sbscrpn_id DECIMAL(30,4),
	acct_id DECIMAL(30,4),
    onnet_offnet_ind VARCHAR(6),
	trnst_intrconn_ntwk_cd INT,
	trnst_geog_area_id VARCHAR(20),
	ntwk_acty_dirctn_cd INT,
	incmng_outgng_ind VARCHAR(8),
	peak_off_peak_period VARCHAR(8),
	origng_srvc_num_val VARCHAR(11),
	origng_ntwk_cd INT,
	origng_optr_id INT,
	trmntng_nmbr VARCHAR(20),
	trmng_optr_id INT,
	trmng_vmsc_ntwk_cd INT,
	poi_optr_id INT,
	co_party_id INT,
	intrconn_party_id INT,
	net_acty_path_type_cd INT,
	ntwk_acty_intrconn_type_cd INT,
	ntwk_acty_cmpltn_class_cd INT,
	calld_from_geog_area_id VARCHAR(20),
	calld_to_geog_area_id VARCHAR(20),
	no_of_events INT,
	net_acty_dur_tm INT,
	sum_of_actl_dur DECIMAL(18,4),
	sum_of_mou INT,
	ntwk_acty_raw_qty INT,
	ntwk_acty_actl_amt DECIMAL(30,4),
	data_date VARCHAR(20)
)STORED AS PARQUET 
LOCATION 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/ic_usage_daily_t02';

INSERT INTO ${DB_STAGE}.IC_USAGE_DAILY_T02
    SELECT
	ntwk_acty_start_dttm,
	ntwk_acty_start_dt,
	srvc_type_cd,
	airtm_type_cd,
	sbscrpn_id,
	acct_id,
	onnet_offnet_ind,
	trnst_intrconn_ntwk_cd,
	trnst_geog_area_id,
	ntwk_acty_dirctn_cd,
	incmng_outgng_ind,
	peak_off_peak_period,
	origng_srvc_num_val,
	origng_ntwk_cd,
	origng_optr_id,
	trmntng_nmbr,
	trmng_optr_id,
	trmng_vmsc_ntwk_cd,
	poi_optr_id,
	co_party_id,
	intrconn_party_id,
	net_acty_path_type_cd,
	ntwk_acty_intrconn_type_cd,
	ntwk_acty_cmpltn_class_cd,
	calld_from_geog_area_id,
	calld_to_geog_area_id,
	no_of_events,
	net_acty_dur_tm,
	sum_of_actl_dur,
	sum_of_mou,
	ntwk_acty_raw_qty,
	ntwk_acty_actl_amt,
	data_date
FROM ${DB_STAGE}.IC_USAGE_DAILY_T01;

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	ntwk_acty_start_dttm,
	ntwk_acty_start_dt,
	srvc_type_cd,
	airtm_type_cd,
	sbscrpn_id,
	acct_id,
	onnet_offnet_ind,
	trnst_intrconn_ntwk_cd,
	trnst_geog_area_id,
	ntwk_acty_dirctn_cd,
	incmng_outgng_ind,
	peak_off_peak_period,
	origng_srvc_num_val,
	origng_ntwk_cd,
	origng_optr_id,
	trmntng_nmbr,
	trmng_optr_id,
	trmng_vmsc_ntwk_cd,
	poi_optr_id,
	co_party_id,
	intrconn_party_id,
	net_acty_path_type_cd,
	ntwk_acty_intrconn_type_cd,
	ntwk_acty_cmpltn_class_cd,
	calld_from_geog_area_id,
	calld_to_geog_area_id,
	no_of_events,
	net_acty_dur_tm,
	sum_of_actl_dur,
	sum_of_mou,
	ntwk_acty_raw_qty,
	ntwk_acty_actl_amt,
	data_date,
    BUSINESS_DATE
)SELECT
	ntwk_acty_start_dttm,
	ntwk_acty_start_dt,
	srvc_type_cd,
	airtm_type_cd,
	sbscrpn_id,
	acct_id,
	onnet_offnet_ind,
	trnst_intrconn_ntwk_cd,
	trnst_geog_area_id,
	ntwk_acty_dirctn_cd,
	incmng_outgng_ind,
	peak_off_peak_period,
	origng_srvc_num_val,
	origng_ntwk_cd,
	origng_optr_id,
	trmntng_nmbr,
	trmng_optr_id,
	trmng_vmsc_ntwk_cd,
	poi_optr_id,
	co_party_id,
	intrconn_party_id,
	net_acty_path_type_cd,
	ntwk_acty_intrconn_type_cd,
	ntwk_acty_cmpltn_class_cd,
	calld_from_geog_area_id,
	calld_to_geog_area_id,
	no_of_events,
	net_acty_dur_tm,
	sum_of_actl_dur,
	sum_of_mou,
	ntwk_acty_raw_qty,
	ntwk_acty_actl_amt,
	data_date,
    CAST('${DATE_DATE}' AS VARCHAR(10)) AS BUSINESS_DATE
FROM ${DB_STAGE}.IC_USAGE_DAILY_T02;
