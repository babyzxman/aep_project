/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_MMS_USAGE_DAILY_POS_001.sql
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_MMS_USAGE_DAILY_POS
#  Team                 :  BI
#  Developer        	:  Gun Thep-injai
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_MMS_USAGE_DAILY_POS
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

/* STEP 1: Retrieves MMS usage and insert into temporary table. */
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_MMS_USG_TMP1_POS;

CREATE TABLE ${DB_STAGE}.IUSAGE_MMS_USG_TMP1_POS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
 SELECT *,
        row_number() over (partition by ntwrk_actvty_id, rated_tmstmp order by actvty_tmstmp desc) as seq
 FROM ${DB_BASE}.DWB_NTWRK_MMS_USG
 Where DATA_DATE_P = '${DATE_DATE}'   /* Business_date */
   AND CALL_CMPLTN_TYP_CD = 0         /* 0: Call Success */
   AND CHRGD_SUBS_TYP = '1'           /* 1: Postpaid */
  -- AND ntwrk_actvty_id  in ( '40000000000013990780000000000000000000YQqU5W1DEF2','40000000000013990770000000000000000000ZjYtWn9F4yq')
 );

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_NTWRK_MMS_USG_TMP1_POS;

CREATE TABLE ${DB_STAGE}.DWT_NTWRK_MMS_USG_TMP1_POS
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
 SELECT
    HR_KEY,
    NTWRK_ACTVTY_ID,
    NTWRK_ACTY_RERATED_IND,
    SBSCRPTN_ID,
    CHRGD_MSISDN,
    ACTVTY_TMSTMP,
    ACCT_ID,
    CALL_DRCTN_TYP_CD,
    NTWRK_ACTY_ROAMG_PRTNR_CHRG_AMT,
    USG_SB_TYP_CD,
    USG_SB_TYP_DSC,
    CLLNG_LAC,
    CLLNG_CI,
    CHRGD_SUBS_TYP,
    RMNG_TYP_CD,
    WRLS_RMR_TYP_DSC,
    ORGNTNG_NM,
    ORGNTNG_CELLID,
    TRMNTNG_CELLID,
    ORGNTNG_IMSI_NM,
    TRMNTNG_IMSI_NM,
    ORGNTNG_IMEI_NM,
    TRMNTNG_IMEI_NM,
    ORGNTNG_HME_CNTRY_CD,
    TRMNTNG_HME_CNTRY_CD,
    CAST(ORGNTNG_HME_NTWRK_OPRTR_CD AS STRING) AS ORGNTNG_HME_NTWRK_OPRTR_CD,
    CAST(TRMNTNG_HME_NTWRK_OPRTR_CD AS STRING) AS TRMNTNG_HME_NTWRK_OPRTR_CD,
    RATED_TMSTMP,
    PRMRY_OFFR_ID,
    SPPLMNTRY_OFFR_ID,
    RTNG_MD_IND,
    CHRGD_ACCOUNT_ID,
    BLL_CYCL_ID,
    CHRG_TYP_CD,
    ORGNTNG_ROAM_NTWRK_OPRTR_CD,
    ORGNTNG_ROAM_CNTRY_CD,
    PRMRY_SBSCRBR_BLNC,
    SCNDRY_SBSCRBR_BLNC,
    SCNDRY_SUBS_TYP,
    SCNDRY_SUBS_BLL_CYCL_ID,
    SCNDRY_ACCT_ID,
    PRCNG_ZN_ID,
    ACTVTY_DRTN,
    ACTVTY_DRTN_UOM_CD,
    CHRG_DRTN,
    CAST(DSCNT_AMT AS BIGINT)       AS DSCNT_AMT,
    PRMRY_ACCT_PREPD_CHRG,
    PRMRY_ACCT_PSTPD_CHRG,
    PRMRY_ACCT_QTY_CHRG,
    PRMRY_ACCT_DRTN_CHRG,
    PRMRY_ACCT_MNTRY_CHRG,
    SCNDRY_ACCT_PREPD_CHRG,
    SCNDRY_ACCT_QTY_CHRG,
    SCNDRY_ACCT_DRTN_CHRG,
    SCNDRY_ACCT_MNTRY_CHRG,
    TRMNTNG_ROAM_CNTRY_CD,
    TRMNTNG_ROAM_NTWRK_OPRTR_CD,
    PRMRY_SUB_ACCT_ID,
    CAST(USG_SRVC_TYP_CD AS STRING)  AS USG_SRVC_TYP_CD,
    CAST(RVNUE_AMT AS DECIMAL(18,4)) AS RVNUE_AMT,
    SRC_SYSTM_CD,
    FLE_DT,
    DATA_DATE_P,
    PROCESS_NAME_P,
    TRMNTNG_NM,
    USG_TYP_CD                       AS USG_TYPE_CD,
    ntwrk_acty_roamg_prtnr_chrg_amt  AS NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT,  -- Add new.
    ntwrk_acty_sub_seq_ref_nm        AS NTWK_ACTY_SUB_SEQ_REF_NUM        -- Add new.
FROM  ${DB_STAGE}.IUSAGE_MMS_USG_TMP1_POS
WHERE SEQ = 1
);

REFRESH ${DB_STAGE}.DWT_NTWRK_MMS_USG_TMP1_POS;


