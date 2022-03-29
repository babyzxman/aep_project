/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_DATA_USAGE_DAILY_POS_001.sql
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_DATA_USAGE_DAILY_POS
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_DATA_USAGE_DAILY_POS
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
#  1.0     Gun T.            2021-01-21         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
/*STEP 1. Retrieves Data usage and insert into temporary table*/
/*POST PAID*/
DROP TABLE IF EXISTS ${DB_STAGE}.DWB_NTWRK_DTA_USG_POS_TMP1;

CREATE TABLE ${DB_STAGE}.DWB_NTWRK_DTA_USG_POS_TMP1
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
 (
  SELECT
	ntwrk_actvty_id,
	hr_key,
	dy_key,
	year_key,
	ntwrk_acty_srl_ref_nm,
	ntwrk_acty_sub_seq_ref_nm,
	ntwrk_acty_rerated_ind,
	sbscrptn_id,
	chrgd_msisdn,
	actvty_tmstmp,
	acct_id,
	actvty_drtn,
	actvty_drtn_uom_cd,
	actvty_typ_cd,
	actvty_typ_dsc,
	usg_typ_cd as usg_type_cd,
	cllng_lac,
	cllng_ci,
	call_cmpltn_typ_cd,
	chrgd_subs_typ,
	rmng_typ_cd,
	wrls_rmr_typ_dsc,
	orgntng_nm,
	orgntng_cellid,
	orgntng_imsi_nm,
	orgntng_imei_nm,
	orgntng_hme_cntry_cd,
	orgntng_hme_ntwrk_oprtr_cd,
	trmntng_hme_ntwrk_oprtr_cd,
	rated_tmstmp,
	prmry_offr_id,
	spplmntry_offr_id,
	rtng_md_ind,
	chrgd_account_id,
	bll_cycl_id,
	subscriberid_src,
	orgntng_roam_ntwrk_oprtr_cd,
	orgntng_roam_cntry_cd,
	dscnt_amt,
	prmry_sbscrbr_blnc,
	scndry_sbscrbr_blnc,
	scndry_subs_typ,
	scndry_subs_bll_cycl_id,
	scndry_acct_id,
	prcng_zn_id,
	chrg_drtn,
	chrg_dur_uom_cd,
	chrg_qty,
	chrg_qty_uom_cd,
	prmry_acct_prepd_chrg,
	prmry_acct_pstpd_chrg,
	prmry_acct_qty_chrg,
	prmry_acct_drtn_chrg,
	prmry_acct_mntry_chrg,
	scndry_acct_prepd_chrg,
	scndry_acct_qty_chrg,
	scndry_acct_drtn_chrg,
	scndry_acct_mntry_chrg,
	orgntng_roam_area_cd,
	prmry_sub_acct_id,
	usg_srvc_typ_cd,
	rvnue_amt,
	ttal_traffc,
	ttal_traffc_uom_cd,
	ntwrk_sesn_id,
	accss_ntwrk_addr,
	apn,
	ggsn_addr,
	gprs_chrg_id,
	contnt_app_cd,
	rat_typ_cd,
	rat_typ_dsc,
	src_systm_cd,
	process_name,
	execution_id,
	fle_id,
	fle_dt,
	load_user,
	load_date,
	dw_last_update_time,
	process_name_p,
        hour_key_p,
        chrgd_subs_typ as chrg_typ_cd,
        data_date_p
FROM ${DB_BASE}.DWB_NTWRK_DTA_USG
WHERE DATA_DATE_P = '${DATE_DATE}' 
  AND CALL_CMPLTN_TYP_CD = 0   /* 0: Call Success */
  AND CHRGD_SUBS_TYP = '1'     /* 1: Postpaid     */
  -- and ntwrk_actvty_id in ( '30000000066209409480000000000000000000wxwhO2NHtd1','30000000065085998220000000000000000000GcUxkpantsJ')
);

/* Ranking get uniqe record. */
DROP TABLE IF EXISTS ${DB_STAGE}.DWB_NTWRK_DATA_USG_POS_RANK;

CREATE TABLE ${DB_STAGE}.DWB_NTWRK_DATA_USG_POS_RANK
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(   SELECT
    STG.*,
    row_number() over (partition by ntwrk_actvty_id,rated_tmstmp,actvty_tmstmp order by actvty_tmstmp desc) as rank_no
    FROM ${DB_STAGE}.DWB_NTWRK_DTA_USG_POS_TMP1 AS STG
);

DROP TABLE IF EXISTS ${DB_STAGE}.DWB_NTWRK_DTA_USG_TMP1_POS;

CREATE TABLE ${DB_STAGE}.DWB_NTWRK_DTA_USG_TMP1_POS
(
    ntwrk_actvty_id STRING,
    hr_key INT,
    dy_key INT,
    year_key INT,
    ntwrk_acty_srl_ref_nm BIGINT,
    ntwrk_acty_sub_seq_ref_nm INT,
    ntwrk_acty_rerated_ind INT,
    sbscrptn_id BIGINT,
    chrgd_msisdn STRING,
    actvty_tmstmp TIMESTAMP,
    acct_id BIGINT,
    actvty_drtn INT,
    actvty_drtn_uom_cd STRING,
    actvty_typ_cd INT,
    actvty_typ_dsc STRING,
    usg_type_cd STRING,
    cllng_lac STRING,
    cllng_ci STRING,
    call_cmpltn_typ_cd INT,
    chrgd_subs_typ STRING,
    rmng_typ_cd STRING,
    wrls_rmr_typ_dsc STRING,
    orgntng_nm STRING,
    orgntng_cellid STRING,
    orgntng_imsi_nm STRING,
    orgntng_imei_nm STRING,
    orgntng_hme_cntry_cd STRING,
    orgntng_hme_ntwrk_oprtr_cd INT,
    trmntng_hme_ntwrk_oprtr_cd INT,
    rated_tmstmp TIMESTAMP,
    prmry_offr_id STRING,
    spplmntry_offr_id STRING,
    rtng_md_ind INT,
    chrgd_account_id BIGINT,
    bll_cycl_id STRING,
    subscriberid_src INT,
    orgntng_roam_ntwrk_oprtr_cd BIGINT,
    orgntng_roam_cntry_cd STRING,
    dscnt_amt DECIMAL(18,6),
    prmry_sbscrbr_blnc BIGINT,
    scndry_sbscrbr_blnc BIGINT,
    scndry_subs_typ STRING,
    scndry_subs_bll_cycl_id STRING,
    scndry_acct_id BIGINT,
    prcng_zn_id INT,
    chrg_drtn BIGINT,
    chrg_dur_uom_cd STRING,
    chrg_qty BIGINT,
    chrg_qty_uom_cd STRING,
    prmry_acct_prepd_chrg BIGINT,
    prmry_acct_pstpd_chrg BIGINT,
    prmry_acct_qty_chrg BIGINT,
    prmry_acct_drtn_chrg BIGINT,
    prmry_acct_mntry_chrg BIGINT,
    scndry_acct_prepd_chrg BIGINT,
    scndry_acct_qty_chrg   BIGINT,
    scndry_acct_drtn_chrg  BIGINT,
    scndry_acct_mntry_chrg BIGINT,
    orgntng_roam_area_cd INT,
    prmry_sub_acct_id STRING,
    usg_srvc_typ_cd INT,
    rvnue_amt DECIMAL(30,5),
    ttal_traffc BIGINT,
    ttal_traffc_uom_cd STRING,
    ntwrk_sesn_id STRING,
    accss_ntwrk_addr STRING,
    apn STRING,
    ggsn_addr STRING,
    gprs_chrg_id STRING,
    contnt_app_cd STRING,
    rat_typ_cd INT,
    rat_typ_dsc STRING,
    src_systm_cd STRING,
    process_name STRING,
    execution_id BIGINT,
    fle_id BIGINT,
    fle_dt STRING,
    load_user STRING,
    load_date TIMESTAMP,
    dw_last_update_time TIMESTAMP,
    process_name_p STRING,
    hour_key_p STRING,
    chrg_typ_cd STRING
) PARTITIONED BY (DATA_DATE_P STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET;

INSERT INTO ${DB_STAGE}.DWB_NTWRK_DTA_USG_TMP1_POS PARTITION(DATA_DATE_P='${DATE_DATE}')
SELECT     
    DTA.ntwrk_actvty_id AS ntwrk_actvty_id,
    DTA.hr_key,
    DTA.dy_key,
    DTA.year_key,
    DTA.ntwrk_acty_srl_ref_nm,
    DTA.ntwrk_acty_sub_seq_ref_nm,
    DTA.ntwrk_acty_rerated_ind,
    DTA.sbscrptn_id,
    DTA.chrgd_msisdn,
    DTA.actvty_tmstmp,
    DTA.acct_id,
    DTA.actvty_drtn,
    DTA.actvty_drtn_uom_cd,
    DTA.actvty_typ_cd,
    DTA.actvty_typ_dsc,
    DTA.usg_type_cd,
    DTA.cllng_lac,
    DTA.cllng_ci,
    DTA.call_cmpltn_typ_cd,
    DTA.chrgd_subs_typ,
    DTA.rmng_typ_cd,
    DTA.wrls_rmr_typ_dsc,
    DTA.orgntng_nm,
    DTA.orgntng_cellid,
    DTA.orgntng_imsi_nm,
    DTA.orgntng_imei_nm,
    DTA.orgntng_hme_cntry_cd,
    DTA.orgntng_hme_ntwrk_oprtr_cd,
    DTA.trmntng_hme_ntwrk_oprtr_cd,
    DTA.rated_tmstmp,
    DTA.prmry_offr_id,
    DTA.spplmntry_offr_id,
    DTA.rtng_md_ind,
    DTA.chrgd_account_id,
    DTA.bll_cycl_id,
    DTA.subscriberid_src,
    DTA.orgntng_roam_ntwrk_oprtr_cd,
    DTA.orgntng_roam_cntry_cd,
    DTA.dscnt_amt,
    DTA.prmry_sbscrbr_blnc,
    DTA.scndry_sbscrbr_blnc,
    DTA.scndry_subs_typ,
    DTA.scndry_subs_bll_cycl_id,
    DTA.scndry_acct_id,
    DTA.prcng_zn_id,
    DTA.chrg_drtn,
    DTA.chrg_dur_uom_cd,
    DTA.chrg_qty,
    DTA.chrg_qty_uom_cd,
    DTA.prmry_acct_prepd_chrg,
    DTA.prmry_acct_pstpd_chrg,
    DTA.prmry_acct_qty_chrg,
    DTA.prmry_acct_drtn_chrg,
    DTA.prmry_acct_mntry_chrg,
    DTA.scndry_acct_prepd_chrg,
    DTA.scndry_acct_qty_chrg,
    DTA.scndry_acct_drtn_chrg,
    DTA.scndry_acct_mntry_chrg,
    DTA.orgntng_roam_area_cd,
    DTA.prmry_sub_acct_id,
    DTA.usg_srvc_typ_cd,
    DTA.rvnue_amt,
    DTA.ttal_traffc,
    DTA.ttal_traffc_uom_cd,
    DTA.ntwrk_sesn_id,
    DTA.accss_ntwrk_addr,
    DTA.apn,
    DTA.ggsn_addr,
    DTA.gprs_chrg_id,
    DTA.contnt_app_cd,
    DTA.rat_typ_cd,
    DTA.rat_typ_dsc,
    DTA.src_systm_cd,
    DTA.process_name,
    DTA.execution_id,
    DTA.fle_id,
    DTA.fle_dt,
    DTA.load_user,
    DTA.load_date,
    DTA.dw_last_update_time,
    DTA.process_name_p,
    DTA.hour_key_p AS hour_key_p,
    DTA.chrg_typ_cd
FROM ${DB_STAGE}.DWB_NTWRK_DATA_USG_POS_RANK AS DTA
WHERE DTA.RANK_NO = 1
;
