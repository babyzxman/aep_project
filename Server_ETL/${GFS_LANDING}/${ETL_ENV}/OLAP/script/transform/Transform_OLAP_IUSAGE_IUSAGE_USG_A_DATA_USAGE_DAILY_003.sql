/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_DATA_USAGE_DAILY_003.sql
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
/*step 2. Insert rerated transaction to DTA_RERATED_CDR table.*/

create table IF NOT EXISTS ${DB_COMMON}.DATA_USG_RERATED_CDR(
NTWRK_ACTVTY_ID STRING,
NTWRK_ACTY_RERATED_IND INTEGER,
SBSCRPTN_ID BIGINT,
CHRGD_MSISDN STRING,
ACTVTY_TMSTMP TIMESTAMP,
ACCT_ID BIGINT,
CLLNG_LAC STRING,
CLLNG_CI STRING,
CHRGD_SUBS_TYP STRING,
RMNG_TYP_CD STRING,
WRLS_RMR_TYP_DSC STRING,
ORGNTNG_NM STRING,
ORGNTNG_CELLID STRING,
ORGNTNG_IMSI_NM STRING,
ORGNTNG_IMEI_NM STRING,
ORGNTNG_HME_CNTRY_CD STRING,
ORGNTNG_HME_NTWRK_OPRTR_CD INT,
RATED_TMSTMP TIMESTAMP,
PRMRY_OFFR_ID STRING,
SPPLMNTRY_OFFR_ID STRING,
RTNG_MD_IND INTEGER,
CHRGD_ACCOUNT_ID BIGINT,
BLL_CYCL_ID STRING,
ORGNTNG_ROAM_NTWRK_OPRTR_CD BIGINT,
ORGNTNG_ROAM_CNTRY_CD STRING,
CHRG_QTY BIGINT,
CHRG_QTY_UOM_CD STRING,
PRMRY_SBSCRBR_BLNC BIGINT,
SCNDRY_SBSCRBR_BLNC BIGINT,
SCNDRY_SUBS_TYP STRING,
SCNDRY_SUBS_BLL_CYCL_ID STRING,
SCNDRY_ACCT_ID BIGINT,
PRCNG_ZN_ID INTEGER,
ACTVTY_DRTN INTEGER,
ACTVTY_DRTN_UOM_CD STRING,
CHRG_DRTN BIGINT,
CHRG_DUR_UOM_CD STRING,
DSCNT_AMT DECIMAL(18,6),
TTAL_TRAFFC BIGINT,
TTAL_TRAFFC_UOM_CD STRING,
NTWRK_SESN_ID STRING,
ACCSS_NTWRK_ADDR STRING,
APN STRING,
GGSN_ADDR STRING,
GPRS_CHRG_ID STRING,
CONTNT_APP_CD STRING,
RAT_TYP_CD INTEGER,
RAT_TYP_DSC STRING,
PRMRY_ACCT_PREPD_CHRG BIGINT,
PRMRY_ACCT_PSTPD_CHRG BIGINT,
PRMRY_ACCT_QTY_CHRG BIGINT,
PRMRY_ACCT_DRTN_CHRG BIGINT,
PRMRY_ACCT_MNTRY_CHRG BIGINT,
SCNDRY_ACCT_PREPD_CHRG BIGINT,
SCNDRY_ACCT_QTY_CHRG BIGINT,
SCNDRY_ACCT_DRTN_CHRG BIGINT,
SCNDRY_ACCT_MNTRY_CHRG BIGINT,
PRMRY_SUB_ACCT_ID STRING,
USG_SRVC_TYP_CD INTEGER,
RVNUE_AMT DECIMAL(30,5),
SRC_SYSTM_CD STRING,
FLE_DT STRING,
USG_TYPE_CD VARCHAR(50),
hr_key INT,
process_name_p STRING
)PARTITIONED BY (DATA_DATE_P STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

-- Get current rerated transaction
DROP TABLE IF EXISTS ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED;

CREATE TABLE ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED(
    NTWRK_ACTVTY_ID STRING,
    rated_tmstmp TIMESTAMP
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET;

insert into ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED
(NTWRK_ACTVTY_ID, rated_tmstmp)
select ntwrk_actvty_id, rated_tmstmp
from ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP1_po
where ntwrk_acty_rerated_ind = 1
group by 1,2;

-- Insert new current rerated transaction
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR PARTITION(DATA_DATE_P)
SELECT
A.NTWRK_ACTVTY_ID,
A.NTWRK_ACTY_RERATED_IND,
A.SBSCRPTN_ID,
A.CHRGD_MSISDN,
A.ACTVTY_TMSTMP,
A.ACCT_ID,
A.CLLNG_LAC,
A.CLLNG_CI,
A.CHRGD_SUBS_TYP,
A.RMNG_TYP_CD,
A.WRLS_RMR_TYP_DSC,
A.ORGNTNG_NM,
A.ORGNTNG_CELLID,
A.ORGNTNG_IMSI_NM,
A.ORGNTNG_IMEI_NM,
A.ORGNTNG_HME_CNTRY_CD,
A.ORGNTNG_HME_NTWRK_OPRTR_CD,
A.rated_tmstmp,
A.PRMRY_OFFR_ID,
A.SPPLMNTRY_OFFR_ID,
A.RTNG_MD_IND,
cast(A.CHRGD_ACCOUNT_ID AS INT),
A.BLL_CYCL_ID,
A.ORGNTNG_ROAM_NTWRK_OPRTR_CD,
A.ORGNTNG_ROAM_CNTRY_CD,
A.CHRG_QTY,
A.CHRG_QTY_UOM_CD,
A.PRMRY_SBSCRBR_BLNC,
A.SCNDRY_SBSCRBR_BLNC,
A.SCNDRY_SUBS_TYP,
A.SCNDRY_SUBS_BLL_CYCL_ID,
A.SCNDRY_ACCT_ID,
A.PRCNG_ZN_ID,
A.ACTVTY_DRTN,
A.ACTVTY_DRTN_UOM_CD,
A.CHRG_DRTN,
A.CHRG_DUR_UOM_CD,
cast(A.DSCNT_AMT AS DECIMAL(18,6)),
A.TTAL_TRAFFC,
A.TTAL_TRAFFC_UOM_CD,
A.NTWRK_SESN_ID,
A.ACCSS_NTWRK_ADDR,
A.APN,
A.GGSN_ADDR,
A.GPRS_CHRG_ID,
A.CONTNT_APP_CD,
A.RAT_TYP_CD,
A.RAT_TYP_DSC,
A.PRMRY_ACCT_PREPD_CHRG,
A.PRMRY_ACCT_PSTPD_CHRG,
A.PRMRY_ACCT_QTY_CHRG,
A.PRMRY_ACCT_DRTN_CHRG,
A.PRMRY_ACCT_MNTRY_CHRG,
A.SCNDRY_ACCT_PREPD_CHRG,
A.SCNDRY_ACCT_QTY_CHRG,
A.SCNDRY_ACCT_DRTN_CHRG,
A.SCNDRY_ACCT_MNTRY_CHRG,
A.PRMRY_SUB_ACCT_ID,
A.USG_SRVC_TYP_CD,
A.RVNUE_AMT,
A.SRC_SYSTM_CD,
A.FLE_DT,
A.USG_TYPE_CD,
A.HR_KEY,
A.PROCESS_NAME_P,
A.DATA_DATE_P
From ${DB_STAGE}.DWT_NTWRK_DATA_USG_TMP1 as A
Left outer join ${DB_COMMON}.DATA_USG_RERATED_CDR as B
  on A.ntwrk_actvty_id = B.ntwrk_actvty_id
 and A.actvty_tmstmp = B.actvty_tmstmp
Where A.ntwrk_acty_rerated_ind = 1  --# Rerate cdr
 and B.ntwrk_actvty_id is null
 and B.actvty_tmstmp is null;

-- Insert new for previous normal rated due to have rerated in current.
DROP TABLE IF EXISTS ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK;

create table ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK(
NTWRK_ACTVTY_ID STRING,
NTWRK_ACTY_RERATED_IND INTEGER,
SBSCRPTN_ID BIGINT,
CHRGD_MSISDN STRING,
ACTVTY_TMSTMP TIMESTAMP,
ACCT_ID BIGINT,
CLLNG_LAC STRING,
CLLNG_CI STRING,
CHRGD_SUBS_TYP STRING,
RMNG_TYP_CD STRING,
WRLS_RMR_TYP_DSC STRING,
ORGNTNG_NM STRING,
ORGNTNG_CELLID STRING,
ORGNTNG_IMSI_NM STRING,
ORGNTNG_IMEI_NM STRING,
ORGNTNG_HME_CNTRY_CD STRING,
ORGNTNG_HME_NTWRK_OPRTR_CD INT,
RATED_TMSTMP TIMESTAMP,
PRMRY_OFFR_ID STRING,
SPPLMNTRY_OFFR_ID STRING,
RTNG_MD_IND INTEGER,
CHRGD_ACCOUNT_ID BIGINT,
BLL_CYCL_ID STRING,
ORGNTNG_ROAM_NTWRK_OPRTR_CD BIGINT,
ORGNTNG_ROAM_CNTRY_CD STRING,
CHRG_QTY BIGINT,
CHRG_QTY_UOM_CD STRING,
PRMRY_SBSCRBR_BLNC BIGINT,
SCNDRY_SBSCRBR_BLNC BIGINT,
SCNDRY_SUBS_TYP STRING,
SCNDRY_SUBS_BLL_CYCL_ID STRING,
SCNDRY_ACCT_ID BIGINT,
PRCNG_ZN_ID INTEGER,
ACTVTY_DRTN INTEGER,
ACTVTY_DRTN_UOM_CD STRING,
CHRG_DRTN BIGINT,
CHRG_DUR_UOM_CD STRING,
DSCNT_AMT DECIMAL(18,6),
TTAL_TRAFFC BIGINT,
TTAL_TRAFFC_UOM_CD STRING,
NTWRK_SESN_ID STRING,
ACCSS_NTWRK_ADDR STRING,
APN STRING,
GGSN_ADDR STRING,
GPRS_CHRG_ID STRING,
CONTNT_APP_CD STRING,
RAT_TYP_CD INTEGER,
RAT_TYP_DSC STRING,
PRMRY_ACCT_PREPD_CHRG BIGINT,
PRMRY_ACCT_PSTPD_CHRG BIGINT,
PRMRY_ACCT_QTY_CHRG BIGINT,
PRMRY_ACCT_DRTN_CHRG BIGINT,
PRMRY_ACCT_MNTRY_CHRG BIGINT,
SCNDRY_ACCT_PREPD_CHRG BIGINT,
SCNDRY_ACCT_QTY_CHRG BIGINT,
SCNDRY_ACCT_DRTN_CHRG BIGINT,
SCNDRY_ACCT_MNTRY_CHRG BIGINT,
PRMRY_SUB_ACCT_ID STRING,
USG_SRVC_TYP_CD INTEGER,
RVNUE_AMT DECIMAL(30,5),
SRC_SYSTM_CD STRING,
FLE_DT STRING,
USG_TYPE_CD VARCHAR(50),
hr_key INT,
process_name_p STRING
)PARTITIONED BY (DATA_DATE_P STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

--1--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[31]}' 
AND A.DATA_DATE_P < '${PREV_DATE_DATE[26]}' 
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

--2--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[26]}' 
AND A.DATA_DATE_P < '${PREV_DATE_DATE[21]}' 
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

--3--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[21]}' 
AND A.DATA_DATE_P < '${PREV_DATE_DATE[16]}'
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

--4--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[16]}' 
AND A.DATA_DATE_P < '${PREV_DATE_DATE[11]}' 
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

--5--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[11]}' 
AND A.DATA_DATE_P < '${PREV_DATE_DATE[6]}' 
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

--6--
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        CAST(A.USG_TYP_CD AS VARCHAR(50)) as USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
From ${DB_BASE}.DWB_NTWRK_DTA_USG AS A
inner join ${DB_STAGE}.DWB_NTWRK_DATA_USG_CURR_RERATED AS B
on A.NTWRK_ACTVTY_ID = B.NTWRK_ACTVTY_ID
and A.rated_tmstmp = B.rated_tmstmp
left join ${DB_COMMON}.DATA_USG_RERATED_CDR AS C
on A.NTWRK_ACTVTY_ID = C.NTWRK_ACTVTY_ID
and A.actvty_tmstmp = C.actvty_tmstmp
WHERE A.DATA_DATE_P >= '${PREV_DATE_DATE[6]}' 
AND A.DATA_DATE_P < '${DATE_DATE}'
AND A.CHRGD_SUBS_TYP = '1'
AND A.CALL_CMPLTN_TYP_CD = 0   /*Call Success*/
AND A.ntwrk_acty_rerated_ind = 0
and C.NTWRK_ACTVTY_ID is null
and C.actvty_tmstmp is null;

-- rownumber
INSERT INTO ${DB_COMMON}.DATA_USG_RERATED_CDR PARTITION(DATA_DATE_P)
Select
        A.ntwrk_actvty_id,
        A.ntwrk_acty_rerated_ind,
        A.sbscrptn_id,
        A.chrgd_msisdn,
        A.actvty_tmstmp,
        A.acct_id,
        A.cllng_lac,
        A.cllng_ci,
        A.chrgd_subs_typ,
        A.rmng_typ_cd,
        A.wrls_rmr_typ_dsc,
        A.orgntng_nm,
        A.orgntng_cellid,
        A.orgntng_imsi_nm,
        A.orgntng_imei_nm,
        A.orgntng_hme_cntry_cd,
        A.orgntng_hme_ntwrk_oprtr_cd,
        A.rated_tmstmp,
        A.prmry_offr_id,
        A.spplmntry_offr_id,
        A.rtng_md_ind,
        A.chrgd_account_id,
        A.bll_cycl_id,
        A.orgntng_roam_ntwrk_oprtr_cd,
        A.orgntng_roam_cntry_cd,
        A.chrg_qty,
        A.chrg_qty_uom_cd,
        A.prmry_sbscrbr_blnc,
        A.scndry_sbscrbr_blnc,
        A.scndry_subs_typ,
        A.scndry_subs_bll_cycl_id,
        A.scndry_acct_id,
        A.prcng_zn_id,
        A.actvty_drtn,
        A.actvty_drtn_uom_cd,
        A.chrg_drtn,
        A.chrg_dur_uom_cd,
        A.dscnt_amt,
        A.ttal_traffc,
        A.ttal_traffc_uom_cd,
        A.ntwrk_sesn_id,
        A.accss_ntwrk_addr,
        A.apn,
        A.ggsn_addr,
        A.gprs_chrg_id,
        A.contnt_app_cd,
        A.rat_typ_cd,
        A.rat_typ_dsc,
        A.prmry_acct_prepd_chrg,
        A.prmry_acct_pstpd_chrg,
        A.prmry_acct_qty_chrg,
        A.prmry_acct_drtn_chrg,
        A.prmry_acct_mntry_chrg,
        A.scndry_acct_prepd_chrg,
        A.scndry_acct_qty_chrg,
        A.scndry_acct_drtn_chrg,
        A.scndry_acct_mntry_chrg,
        A.prmry_sub_acct_id,
        A.usg_srvc_typ_cd,
        A.rvnue_amt,
        A.src_systm_cd,
        A.fle_dt,
        A.USG_TYPE_CD,
        A.hr_key,
        A.process_name_p,        
        A.data_date_p
FROM(
 		SELECT  *,
		row_number() over (partition by ntwrk_actvty_id,ACTVTY_TMSTMP ORDER BY ntwrk_actvty_id,ACTVTY_TMSTMP) as rowid
		FROM ${DB_COMMON}.DATA_USG_RERATED_CDR_RANK
 ) A 
 WHERE A.rowid = 1;
