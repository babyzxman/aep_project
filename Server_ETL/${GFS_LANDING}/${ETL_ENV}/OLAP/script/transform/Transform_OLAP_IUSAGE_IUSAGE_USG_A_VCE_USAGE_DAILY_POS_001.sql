/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_VCE_USAGE_DAILY_POS_001.sql
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_VCE_USAGE_DAILY_POS
#  Team                 :  BI
#  Developer        	:  Gun Thep-injai
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3
#  Target Table     	:  DTPHTC.USG_A_VCE_USAGE_DAILY_POS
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
#  1.0     Gun Thep-injai       2021-01-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*Step 1. Insert data for short number operator information into temp table.*/
DROP TABLE IF EXISTS ${DB_STAGE}.DIM_SHORTNUM_OPTR_VCE_POS;

CREATE TABLE ${DB_STAGE}.DIM_SHORTNUM_OPTR_VCE_POS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
  SELECT DISTINCT DIALDIGIT,
     CAST(USAGESERVICETYPE AS INT) AS USAGESERVICETYPE,
     CAST(OPERATORCODE AS INT) AS OPERATORCODE
  FROM DTPHTO.DIM_DEF_CBS_MAST_SHORTNUM_OPTR
);

/*Step 2. Retrieves Voice usage and insert into temporary table*/
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_VCE_USG_TMP2_POS;

CREATE TABLE ${DB_STAGE}.IUSAGE_VCE_USG_TMP2_POS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
 SELECT
     VCE.NTWRK_ACTVTY_ID
	,VCE.HR_KEY
	,VCE.DY_KEY
	,VCE.YEAR_KEY
	,VCE.NTWRK_ACTY_SRL_REF_NM
	,VCE.NTWK_ACTY_RERATED_IND
	,VCE.SBSCRPTN_ID
	,VCE.CVRG_AREA_TYP_CD
	,VCE.CVRG_AREA_TYP_DSC
	,VCE.CHRGD_MSISDN
	,VCE.ACTVTY_TMSTMP
	,VCE.ACCT_ID
	,VCE.ACTVTY_DRTN
	,VCE.ACTVTY_DRTN_UOM_CD
	,VCE.ACTVTY_TYP_CD
	,VCE.ACTVTY_TYP_DSC
	,VCE.USG_TYP_CD
	,VCE.CALL_DRCTN_TYP_CD
	,VCE.CALL_DRCTN_TYP_DSC
	,VCE.USG_SB_TYP_CD
	,VCE.USG_SB_TYP_DSC
	,VCE.CLLNG_LAC
	,VCE.CLLNG_CI
	,VCE.CALL_CMPLTN_TYP_CD
	,VCE.CHRGD_SUBS_TYP
	,VCE.RMNG_TYP_CD
	,VCE.WRLS_RMR_TYP_DSC
	,VCE.TRMNTN_RSN_CD
	,VCE.ORGNTNG_NM
	,VCE.ORGNTNG_CELLID
	,VCE.TRMNTNG_CELLID
	,VCE.TRMNTNG_NM
	,VCE.ORGNTNG_IMSI_NM
	,VCE.TRMNTNG_IMSI_NM
	,VCE.ORGNTNG_IMEI_NM
	,VCE.TRMNTNG_IMEI_NM
	,VCE.ORGNTNG_HME_CNTRY_CD
	,VCE.TRMNTNG_HME_CNTRY_CD
	,VCE.ORGNTNG_HME_NTWRK_OPRTR_CD
        ,CASE WHEN VCE.usg_srvc_typ_cd = 1133 THEN 1300
              WHEN VCE.usg_srvc_typ_cd = 1112 THEN 1302
              WHEN VCE.usg_srvc_typ_cd = 1134 THEN 1301
              ELSE VCE.TRMNTNG_HME_NTWRK_OPRTR_CD END AS TRMNTNG_HME_NTWRK_OPRTR_CD
	,VCE.RATED_TMSTMP
	,VCE.PRMRY_OFFR_ID
	,VCE.SPPLMNTRY_OFFR_ID
	,VCE.RTNG_MD_IND
	,VCE.CHRGD_ACCOUNT_ID
	,VCE.BLL_CYCL_ID
	,VCE.CHRG_TYP_CD
	,VCE.SUBSCRIBERID_SRC
	,VCE.ORGNTNG_ROAM_NTWRK_OPRTR_CD
	,VCE.ORGNTNG_ROAM_CNTRY_CD
	,VCE.DSCNT_AMT
	,VCE.PRMRY_SBSCRBR_BLNC
	,VCE.SCNDRY_SBSCRBR_BLNC
	,VCE.SCNDRY_SUBS_TYP
	,VCE.SCNDRY_SUBS_BLL_CYCL_ID
	,VCE.SCNDRY_ACCT_ID
	,VCE.PRCNG_ZN_ID
	,VCE.CHRG_DRTN
	,VCE.CHRG_DUR_UOM_CD
	,VCE.CHRG_QTY
	,VCE.CHRG_QTY_UOM_CD
	,VCE.PRMRY_ACCT_PREPD_CHRG
	,VCE.PRMRY_ACCT_PSTPD_CHRG
	,VCE.PRMRY_ACCT_QTY_CHRG
	,VCE.PRMRY_ACCT_DRTN_CHRG
	,VCE.PRMRY_ACCT_MNTRY_CHRG
	,VCE.SCNDRY_ACCT_PREPD_CHRG
	,VCE.SCNDRY_ACCT_QTY_CHRG
	,VCE.SCNDRY_ACCT_DRTN_CHRG
	,VCE.SCNDRY_ACCT_MNTRY_CHRG
	,VCE.CALL_FRWD_IND
	,VCE.TRMNTNG_ROAM_CNTRY_CD
	,VCE.TRMNTNG_ROAM_NTWRK_OPRTR_CD
	,VCE.ORGNTNG_ROAM_AREA_CD
	,VCE.TRMNTNG_ROAM_AREA_CD
	,VCE.SPCL_NMBR
	,VCE.PRMRY_SUB_ACCT_ID
	,VCE.USG_SRVC_TYP_CD
	,VCE.DIALD_SRVC_PREFX_NM_VAL
	,VCE.DIALLD_NM
	,VCE.RVNUE_AMT
	,VCE.SRC_SYSTM_CD
	,VCE.PROCESS_NAME
	,VCE.EXECUTION_ID
	,VCE.FLE_ID
	,VCE.FLE_DT
	,VCE.LOAD_USER
	,VCE.LOAD_DATE
	,VCE.DW_LAST_UPDATE_TIME
	,VCE.DATA_DATE_P
	,VCE.PROCESS_NAME_P
	,VCE.HOUR_KEY_P
	,VCE.NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT  -- add new
	,VCE.NTWRK_ACTY_SUB_SEQ_REF_NM       -- add new
	,SHR.DIALDIGIT
	,SHR.USAGESERVICETYPE
	,SHR.OPERATORCODE
FROM ${DB_BASE}.DWB_NTWRK_VCE_USG               AS VCE
LEFT JOIN /*+ broadcast */ ${DB_STAGE}.DIM_SHORTNUM_OPTR_VCE_POS AS SHR
   ON VCE.TRMNTNG_NM = SHR.DIALDIGIT
  AND VCE.USG_SRVC_TYP_CD = SHR.USAGESERVICETYPE
WHERE DATA_DATE_P = '${DATE_DATE}'
  AND CALL_CMPLTN_TYP_CD = 0       -- 0: Call Success
  AND CHRGD_SUBS_TYP = '1'         -- 1: Postpaid
  -- AND NTWRK_ACTVTY_ID = '10000000000007123720000000000000000000jehkJxczJob'
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_VCE_USG_RANKING_POS;

CREATE TABLE ${DB_STAGE}.IUSAGE_VCE_USG_RANKING_POS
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
	ntwk_acty_rerated_ind,
	sbscrptn_id,
	cvrg_area_typ_cd,
	cvrg_area_typ_dsc,
	chrgd_msisdn,
	actvty_tmstmp,
	acct_id,
	actvty_drtn,
	actvty_drtn_uom_cd,
	actvty_typ_cd,
	actvty_typ_dsc,
	usg_typ_cd,
	call_drctn_typ_cd,
	call_drctn_typ_dsc,
	usg_sb_typ_cd,
	usg_sb_typ_dsc,
	cllng_lac,
	cllng_ci,
	call_cmpltn_typ_cd,
	chrgd_subs_typ,
	rmng_typ_cd,
	wrls_rmr_typ_dsc,
	trmntn_rsn_cd,
	orgntng_nm,
	orgntng_cellid,
	trmntng_cellid,
	trmntng_nm,
	orgntng_imsi_nm,
	trmntng_imsi_nm,
	orgntng_imei_nm,
	trmntng_imei_nm,
	orgntng_hme_cntry_cd,
	trmntng_hme_cntry_cd,
	orgntng_hme_ntwrk_oprtr_cd,
	trmntng_hme_ntwrk_oprtr_cd,
	rated_tmstmp,
	prmry_offr_id,
	spplmntry_offr_id,
	rtng_md_ind,
	chrgd_account_id,
	bll_cycl_id,
	chrg_typ_cd,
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
	call_frwd_ind,
	trmntng_roam_cntry_cd,
	trmntng_roam_ntwrk_oprtr_cd,
	orgntng_roam_area_cd,
	trmntng_roam_area_cd,
	spcl_nmbr,
	prmry_sub_acct_id,
	usg_srvc_typ_cd,
	diald_srvc_prefx_nm_val,
	dialld_nm,
	rvnue_amt,
	src_systm_cd,
	process_name,
	execution_id,
	fle_id,
	fle_dt,
	load_user,
	load_date,
	dw_last_update_time,
	data_date_p,
	process_name_p,
	hour_key_p,
	dialdigit,
	usageservicetype,
	operatorcode,
	NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT, -- add new
	NTWRK_ACTY_SUB_SEQ_REF_NM,      -- add new
    row_number() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp order by actvty_tmstmp desc) as rank_no
FROM ${DB_STAGE}.IUSAGE_VCE_USG_TMP2_POS
);

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_NTWRK_VCE_USG_TMP1_POS;

CREATE TABLE ${DB_STAGE}.DWT_NTWRK_VCE_USG_TMP1_POS
(
     HR_KEY                      INT
    ,NTWRK_ACTVTY_ID             STRING
    ,NTWRK_ACTY_RERATED_IND      INT
    ,SBSCRPTN_ID                 BIGINT
    ,CVRG_AREA_TYP_CD            STRING
    ,CVRG_AREA_TYP_DSC           STRING
    ,CHRGD_MSISDN                STRING
    ,ACTVTY_TMSTMP               TIMESTAMP
    ,ACCT_ID                     BIGINT
    ,CALL_DRCTN_TYP_CD           STRING
    ,CALL_DRCTN_TYP_DSC          STRING
    ,USG_SB_TYP_CD               INT
    ,USG_SB_TYP_DSC              STRING
    ,CLLNG_LAC                   STRING
    ,CLLNG_CI                    STRING
    ,CHRGD_SUBS_TYP              STRING
    ,RMNG_TYP_CD                 STRING
    ,WRLS_RMR_TYP_DSC            STRING
    ,TRMNTN_RSN_CD               INT
    ,ORGNTNG_NM                  STRING
    ,ORGNTNG_CELLID              STRING
    ,TRMNTNG_CELLID              STRING
    ,ORGNTNG_IMSI_NM             STRING
    ,TRMNTNG_IMSI_NM             STRING
    ,ORGNTNG_IMEI_NM             STRING
    ,TRMNTNG_IMEI_NM             STRING
    ,ORGNTNG_HME_CNTRY_CD        STRING
    ,TRMNTNG_HME_CNTRY_CD        STRING
    ,ORGNTNG_HME_NTWRK_OPRTR_CD  STRING
    ,TRMNTNG_HME_NTWRK_OPRTR_CD  STRING
    ,RATED_TMSTMP                TIMESTAMP
    ,PRMRY_OFFR_ID               STRING
    ,SPPLMNTRY_OFFR_ID           STRING
    ,RTNG_MD_IND                 BIGINT
    ,CHRGD_ACCOUNT_ID            BIGINT
    ,BLL_CYCL_ID                 STRING
    ,CHRG_TYP_CD                 STRING
    ,ORGNTNG_ROAM_NTWRK_OPRTR_CD BIGINT
    ,ORGNTNG_ROAM_CNTRY_CD       STRING
    ,PRMRY_SBSCRBR_BLNC          BIGINT
    ,SCNDRY_SBSCRBR_BLNC         BIGINT
    ,SCNDRY_SUBS_TYP             STRING
    ,SCNDRY_SUBS_BLL_CYCL_ID     STRING
    ,SCNDRY_ACCT_ID              BIGINT
    ,PRCNG_ZN_ID                 INT
    ,ACTVTY_DRTN                 INT
    ,ACTVTY_DRTN_UOM_CD          STRING
    ,CHRG_DRTN                   INT
    ,CHRG_DUR_UOM_CD             STRING
    ,DSCNT_AMT                   BIGINT
    ,PRMRY_ACCT_PREPD_CHRG       BIGINT
    ,PRMRY_ACCT_PSTPD_CHRG       BIGINT
    ,PRMRY_ACCT_QTY_CHRG         BIGINT
    ,PRMRY_ACCT_DRTN_CHRG        BIGINT
    ,PRMRY_ACCT_MNTRY_CHRG       BIGINT
    ,SCNDRY_ACCT_PREPD_CHRG      BIGINT
    ,SCNDRY_ACCT_QTY_CHRG        BIGINT
    ,SCNDRY_ACCT_DRTN_CHRG       BIGINT
    ,SCNDRY_ACCT_MNTRY_CHRG      BIGINT
    ,CALL_FRWD_IND               STRING
    ,TRMNTNG_ROAM_CNTRY_CD       STRING
    ,TRMNTNG_ROAM_NTWRK_OPRTR_CD BIGINT
    ,DESC_CD                     STRING
    ,SPCL_NMBR                   STRING
    ,PRMRY_SUB_ACCT_ID           STRING
    ,USG_SRVC_TYP_CD             STRING
    ,DIALD_SRVC_PREFX_NM_VAL     STRING
    ,DIALLD_NM                   STRING
    ,RVNUE_AMT                   DECIMAL(18,4)
    ,SRC_SYSTM_CD                STRING
    ,FLE_DT                      STRING
    ,PROCESS_NAME_P              STRING
    ,TRMNTNG_NM                  STRING
    ,USG_TYPE_CD                 STRING
	,NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT BIGINT  -- add new
	,NTWRK_ACTY_SUB_SEQ_REF_NM      BIGINT  -- add new
)PARTITIONED BY (DATA_DATE_P STRING)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

-- temp1
INSERT INTO ${DB_STAGE}.DWT_NTWRK_VCE_USG_TMP1_POS PARTITION(DATA_DATE_P='${DATE_DATE}')
SELECT  A.HR_KEY,
        A.NTWRK_ACTVTY_ID,
        A.NTWK_ACTY_RERATED_IND                     AS NTWRK_ACTY_RERATED_IND,
        A.SBSCRPTN_ID,
        A.CVRG_AREA_TYP_CD,
        A.CVRG_AREA_TYP_DSC,
        A.CHRGD_MSISDN,
        A.ACTVTY_TMSTMP,
        A.ACCT_ID,
        A.CALL_DRCTN_TYP_CD,
        A.CALL_DRCTN_TYP_DSC,
	    CAST(A.USG_SB_TYP_CD AS INT)                 AS USG_SB_TYP_CD,
        A.USG_SB_TYP_DSC,
        A.CLLNG_LAC,
        A.CLLNG_CI,
        A.CHRGD_SUBS_TYP,
        A.RMNG_TYP_CD,
        A.WRLS_RMR_TYP_DSC,
        A.TRMNTN_RSN_CD,
        A.ORGNTNG_NM,
        A.ORGNTNG_CELLID,
        A.TRMNTNG_CELLID,
        A.ORGNTNG_IMSI_NM,
        A.TRMNTNG_IMSI_NM,
        A.ORGNTNG_IMEI_NM,
        A.TRMNTNG_IMEI_NM,
        A.ORGNTNG_HME_CNTRY_CD,
        A.TRMNTNG_HME_CNTRY_CD,
        CAST(A.ORGNTNG_HME_NTWRK_OPRTR_CD AS STRING) AS ORGNTNG_HME_NTWRK_OPRTR_CD,
        CAST(A.TRMNTNG_HME_NTWRK_OPRTR_CD AS STRING) AS TRMNTNG_HME_NTWRK_OPRTR_CD,
        A.RATED_TMSTMP,
        A.PRMRY_OFFR_ID,
        A.SPPLMNTRY_OFFR_ID,
        A.RTNG_MD_IND,
        A.CHRGD_ACCOUNT_ID,
        A.BLL_CYCL_ID,
        A.CHRG_TYP_CD,
        A.ORGNTNG_ROAM_NTWRK_OPRTR_CD,
        A.ORGNTNG_ROAM_CNTRY_CD,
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
        CAST(A.DSCNT_AMT AS BIGINT)        AS DSCNT_AMT,
        A.PRMRY_ACCT_PREPD_CHRG,
        A.PRMRY_ACCT_PSTPD_CHRG,
        A.PRMRY_ACCT_QTY_CHRG,
        A.PRMRY_ACCT_DRTN_CHRG,
        A.PRMRY_ACCT_MNTRY_CHRG,
        A.SCNDRY_ACCT_PREPD_CHRG,
        A.SCNDRY_ACCT_QTY_CHRG,
        A.SCNDRY_ACCT_DRTN_CHRG,
        A.SCNDRY_ACCT_MNTRY_CHRG,
        A.CALL_FRWD_IND,
        A.TRMNTNG_ROAM_CNTRY_CD,
        A.TRMNTNG_ROAM_NTWRK_OPRTR_CD,
        CASE WHEN A.CALL_DRCTN_TYP_CD = '2'      -- Incoming
             THEN COALESCE(A.TRMNTNG_ROAM_CNTRY_CD,'-1')
             ELSE COALESCE(A.ORGNTNG_ROAM_CNTRY_CD,'-1')
        END                                AS DESC_CD,
        A.SPCL_NMBR,
        A.PRMRY_SUB_ACCT_ID,
        CAST(A.USG_SRVC_TYP_CD AS STRING)  AS USG_SRVC_TYP_CD,
        A.DIALD_SRVC_PREFX_NM_VAL,
        A.DIALLD_NM,
        CAST(A.RVNUE_AMT AS DECIMAL(18,4)) AS RVNUE_AMT,
        A.SRC_SYSTM_CD,
        A.FLE_DT,
        A.PROCESS_NAME_P,
        A.TRMNTNG_NM,
        A.USG_TYP_CD                       AS USG_TYPE_CD,
		A.NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT,  -- add new
		A.NTWRK_ACTY_SUB_SEQ_REF_NM        -- add new
FROM ${DB_STAGE}.IUSAGE_VCE_USG_RANKING_POS AS A
WHERE A.RANK_NO = 1;

-- DROP TABLE IF EXISTS ${DB_STAGE}.DIM_SHORTNUM_OPTR_VCE_POS;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_VCE_USG_TMP2_POS;
-- DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_VCE_USG_RANKING_POS;

