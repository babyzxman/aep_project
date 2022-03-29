/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_VCE_USAGE_DAILY_PRE_003.sql
#  Project              :  DTAC - AEP
#  Process name     	:  IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sql
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3
#  Target Table     	:  DTPHTC.USG_A_VCE_USAGE_DAILY_PRE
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
#  1.0     Thanyalak S.            2021-01-18         Initial Version
#  2.0     Gun T.                  2021-03-04         Add col. ntwk_acty_roamg_prtnr_chrg_amt,ntwrk_acty_sub_seq_ref_nm
#  ---------------------------------------------------------------------
########################################################################*/

ALTER TABLE DTPHTC.USG_A_VCE_USAGE_DAILY_PRE DROP IF EXISTS PARTITION (DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)));

INSERT INTO DTPHTC.USG_A_VCE_USAGE_DAILY_PRE PARTITION (DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
     NTWK_ACTY_START_DTTM
    ,CALL_SRVC_TYPE_CD
    ,USG_SRVC_PROD_NM
    ,CALL_TYPE_CAT
    ,CALL_TYPE_GRP
    ,CALL_TYPE_SUB_GRP
    ,DATA_CHRG_METH
    ,NTWRK_ACTY_RERATED_IND
    ,CHRGD_SBSCRPN_ID
    ,CVRG_AREA_TYPE_CD
    ,CVRG_AREA_TYPE_DSC
    ,CHRGD_ACCS_METH_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,NTWK_ACTY_DIRCTN_DSC
    ,NTWK_ACTY_PATH_TYPE_CD
    ,NTWK_ACTY_PATH_TYPE_DSC
    ,CLLNG_LAC
    ,CLLNG_CI
    ,PRE_PST_NOW_PMT_CD
    ,WRLS_RMR_TYPE_CD
    ,WRLS_RMR_TYPE_DSC
    ,TRMNTN_RSN_CD
    ,ORIGNG_SRVC_NUM_VAL
    ,ORIGNG_CELL_SITE_ID
    ,TRMNG_CELL_SITE_ID
    ,ORIGNG_IMSI_NUM
    ,TRMNG_IMSI_NUM
    ,ORIGNG_IMEI_NUM
    ,TRMNG_IMEI_NUM
    ,CALLD_FROM_HM_CNTRY_ID
    ,CALLD_TO_HM_CNTRY_ID
    ,ORIGNG_HM_NTWK_OPR_ID
    ,TRMNG_HM_NTWK_OPR_ID
    ,PRIM_OFFER_ID
    ,PRIM_PROD_ID
    ,RTNG_ONLINE_OFFLINE_IND
    ,CHRGD_ACCT_ID
    ,BLL_CYCL_ID
    ,CHRG_PARTY_IND
    ,ORIGNG_ROAMG_NTWK_OPR_ID
    ,RMNG_OPTR_ID
    ,RMNG_CNTRY_CD
    ,RMNG_CNTRY_NM
    ,CALLD_FROM_ROAMG_CNTRY_ID
    ,CALLD_FROM_ROAMG_CNTRY_NM
    ,PRMRY_SBSCRBR_BLNC
    ,SCNDRY_SBSCRBR_BLNC
    ,SCNDRY_SUBS_TYP
    ,SCNDRY_SUBS_BLL_CYCL_ID
    ,SCNDRY_ACCT_ID
    ,PRCNG_ZN_ID
    ,CALL_TYPE_CD
    ,NCALL
    ,DUR_MEAS
    ,DUR_UOM_CD
    ,CHRG_DUR_RANGE
    ,CHRG_DUR_MEAS
    ,CHRG_DUR_UOM_CD
    ,VAS_IND_POCK
    ,NTWK_ACTY_CHRG_DEBT_AMT
    ,NTWK_ACTY_CHRG_AMT_MAIN
    ,NTWK_ACTY_CHRG_AMT_BONUS
    ,NTWK_ACTY_CHRG_AMT_ALL_BONUS
    ,NTWK_ACTY_CHRG_AMT_BONUS_HAPPY
    ,NTWK_ACTY_CHRG_AMT_OTHER
    ,NTWK_ACTY_CHRG_AMT_LOAN
    ,NTWK_ACTY_TTL_DISC_AMT
    ,PRMRY_ACCT_TTL_CHRG_AMT
    ,PRMRY_ACCT_PREPD_CHRG_AMT
    ,PRMRY_ACCT_PSTPD_CHRG_AMT
    ,PRMRY_ACCT_FREE_CALL_QTY
    ,PRMRY_ACCT_FREE_DUR_SEC
    ,PRMRY_ACCT_FUND_CHRG_AMT
    ,SCNDRY_ACCT_PREPD_CHRG_AMT
    ,SCNDRY_ACCT_FREE_CALL_QTY
    ,SCNDRY_ACCT_FREE_DUR_SEC
    ,SCNDRY_ACCT_FUND_CHRG_AMT
    ,CALL_FRWD_IND
    ,CALLD_TO_ROAMG_CNTRY_ID
    ,CALLD_TO_ROAMG_CNTRY_NM
    ,TRMNG_ROAMG_NTWK_OPR_ID
    ,ATX_PROD_ID
    ,PRIM_DEFND_VAL_ID
    ,USG_SRVC_PROD_ID
    ,IDD_PREFIX
    ,DIALD_SRVC_PREFX_NUM_VAL
    ,DIALLD_NM
    ,NTWK_ACTY_CHRG_AMT
    ,COMP_CD
    ,FILE_DT
    ,PROCESS_NAME
    ,${EXECUTION_ID} AS EXECUTION_ID
    ,CHRG_BYTE_OTHER
    ,CHRG_BYTE
    ,CHRG_TIME_OTHER
    ,CHRG_TIME
    ,TRMNG_ACCS_METH_ID
    ,USG_TYPE_CD
    ,NTWRK_ACTVTY_ID
    ,CALL_NATION
    ,DATA_CONNECTIVITY
    ,TRMNG_SBSCRPN_ID
    ,ACTVTY_TMSTMP
    ,HR
    ,NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT -- add new
    ,NTWRK_ACTY_SUB_SEQ_REF_NM      -- add new
FROM ${DB_STAGE}.USG_A_VCE_USAGE_DAILY_TMP1_PRE;
