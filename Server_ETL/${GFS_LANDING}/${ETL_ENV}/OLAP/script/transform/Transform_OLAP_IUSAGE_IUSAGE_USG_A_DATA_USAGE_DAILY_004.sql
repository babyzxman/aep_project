/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_DATA_USAGE_DAILY_004.sql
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
/*step 3. Insert rerated transaction into temporary table in order to use for adjustment.*/

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DATA_USG_TMP1;

CREATE TABLE ${DB_STAGE}.IUSAGE_DATA_USG_TMP1
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
SELECT A.*,
rank() over (partition by A.ntwrk_actvty_id order by A.ACTVTY_TMSTMP desc) as rank_no
From ${DB_COMMON}.DATA_USG_RERATED_CDR A
inner join DTPHTT.DWT_NTWRK_DATA_USG_TMP1 B
  on A.ntwrk_actvty_id = B.ntwrk_actvty_id
 and A.rated_tmstmp = B.rated_tmstmp
 and B.ntwrk_acty_rerated_ind = 1 --# Rerate cdr
Where cast('${DATE_DATE} 00:00:00' as timestamp) > A.RATED_TMSTMP
 and cast('${DATE_DATE} 00:00:00' as timestamp) >= A.data_date_p);

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP2;

create table ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP2 PARTITIONED BY (hr_key, process_name_p) STORED AS PARQUET as (
Select
        ntwrk_actvty_id,
	ntwrk_acty_rerated_ind,
	sbscrptn_id,
	chrgd_msisdn,
	actvty_tmstmp,
	acct_id,
	cllng_lac,
	cllng_ci,
	chrgd_subs_typ,
	rmng_typ_cd,
	wrls_rmr_typ_dsc,
	orgntng_nm,
	orgntng_cellid,
	orgntng_imsi_nm,
	orgntng_imei_nm,
	orgntng_hme_cntry_cd,
	orgntng_hme_ntwrk_oprtr_cd,
	rated_tmstmp,
	prmry_offr_id,
	spplmntry_offr_id,
	rtng_md_ind,
	chrgd_account_id,
	bll_cycl_id,
	orgntng_roam_ntwrk_oprtr_cd,
	orgntng_roam_cntry_cd,
	chrg_qty,
	chrg_qty_uom_cd,
	prmry_sbscrbr_blnc,
	scndry_sbscrbr_blnc,
	scndry_subs_typ,
	scndry_subs_bll_cycl_id,
	scndry_acct_id,
	prcng_zn_id,
	actvty_drtn,
	actvty_drtn_uom_cd,
	chrg_drtn,
	chrg_dur_uom_cd,
	dscnt_amt,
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
	prmry_acct_prepd_chrg,
	prmry_acct_pstpd_chrg,
	prmry_acct_qty_chrg,
	prmry_acct_drtn_chrg,
	prmry_acct_mntry_chrg,
	scndry_acct_prepd_chrg,
	scndry_acct_qty_chrg,
	scndry_acct_drtn_chrg,
	scndry_acct_mntry_chrg,
	prmry_sub_acct_id,
	usg_srvc_typ_cd,
	rvnue_amt,
	src_systm_cd,
	fle_dt,
	usg_type_cd,
	'${DATE_DATE}' as data_date_p,
	rank_no,
	hr_key,
	process_name_p
From ${DB_STAGE}.IUSAGE_DATA_USG_TMP1 AS V
Where V.rank_no = 2);

INSERT INTO ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP1(
	ntwrk_actvty_id,
	ntwrk_acty_rerated_ind,
	sbscrptn_id,
	chrgd_msisdn,
	actvty_tmstmp,
	acct_id,
	cllng_lac,
	cllng_ci,
	chrgd_subs_typ,
	rmng_typ_cd,
	wrls_rmr_typ_dsc,
	orgntng_nm,
	orgntng_cellid,
	orgntng_imsi_nm,
	orgntng_imei_nm,
	orgntng_hme_cntry_cd,
	orgntng_hme_ntwrk_oprtr_cd,
	rated_tmstmp,
	prmry_offr_id,
	spplmntry_offr_id,
	rtng_md_ind,
	chrgd_account_id,
	bll_cycl_id,
	orgntng_roam_ntwrk_oprtr_cd,
	orgntng_roam_cntry_cd,
	chrg_qty,
	chrg_qty_uom_cd,
	prmry_sbscrbr_blnc,
	scndry_sbscrbr_blnc,
	scndry_subs_typ,
	scndry_subs_bll_cycl_id,
	scndry_acct_id,
	prcng_zn_id,
	actvty_drtn,
	actvty_drtn_uom_cd,
	chrg_drtn,
	chrg_dur_uom_cd,
	dscnt_amt,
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
	prmry_acct_prepd_chrg,
	prmry_acct_pstpd_chrg,
	prmry_acct_qty_chrg,
	prmry_acct_drtn_chrg,
	prmry_acct_mntry_chrg,
	scndry_acct_prepd_chrg,
	scndry_acct_qty_chrg,
	scndry_acct_drtn_chrg,
	scndry_acct_mntry_chrg,
	prmry_sub_acct_id,
	usg_srvc_typ_cd,
	rvnue_amt,
	src_systm_cd,
	fle_dt,
	usg_type_cd,
	data_date_p,
	rank_no,
	hr_key,
	process_name_p
)SELECT
	ntwrk_actvty_id,
	ntwrk_acty_rerated_ind,
	sbscrptn_id,
	chrgd_msisdn,
	actvty_tmstmp,
	acct_id,
	cllng_lac,
	cllng_ci,
	chrgd_subs_typ,
	rmng_typ_cd,
	wrls_rmr_typ_dsc,
	orgntng_nm,
	orgntng_cellid,
	orgntng_imsi_nm,
	orgntng_imei_nm,
	orgntng_hme_cntry_cd,
	orgntng_hme_ntwrk_oprtr_cd,
	rated_tmstmp,
	prmry_offr_id,
	spplmntry_offr_id,
	rtng_md_ind,
	chrgd_account_id,
	bll_cycl_id,
	orgntng_roam_ntwrk_oprtr_cd,
	orgntng_roam_cntry_cd,
	chrg_qty,
	chrg_qty_uom_cd,
	prmry_sbscrbr_blnc,
	scndry_sbscrbr_blnc,
	scndry_subs_typ,
	scndry_subs_bll_cycl_id,
	scndry_acct_id,
	prcng_zn_id,
	actvty_drtn,
	actvty_drtn_uom_cd,
	chrg_drtn,
	chrg_dur_uom_cd,
	dscnt_amt,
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
	prmry_acct_prepd_chrg,
	prmry_acct_pstpd_chrg,
	prmry_acct_qty_chrg,
	prmry_acct_drtn_chrg,
	prmry_acct_mntry_chrg,
	scndry_acct_prepd_chrg,
	scndry_acct_qty_chrg,
	scndry_acct_drtn_chrg,
	scndry_acct_mntry_chrg,
	prmry_sub_acct_id,
	usg_srvc_typ_cd,
	rvnue_amt,
	src_systm_cd,
	fle_dt,
	usg_type_cd,
	data_date_p,
	rank_no,
	hr_key,
	process_name_p FROM ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP2;


