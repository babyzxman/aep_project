/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_RERATED_001.sql
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_USAGE_DAILY_RERATED
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_USAGE_DAILY_POS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  ${DB_STAGE}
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
#  ---------------------------------------------------------------------
########################################################################*/
REFRESH DTPHTC.USG_A_USAGE_DAILY_RERATED;

-- temp 1 :
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP1;

CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP1
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
 SELECT NTWRK_ACTVTY_ID FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS
 WHERE DATA_DT = '${DATE_DATE}'
   and NTWRK_ACTY_RERATED_IND = 1
 --   and NTWRK_ACTVTY_ID in 
 --  ('10000000038567518880000000000000000000wxwhO2NHtd1'
 --  ,'10000000025055893750000000000000000000qW2vsAMuveQ'
 --  ,'10000000043033796020000000000000000000Tk2QvXk30vF'
 --  ,'30000000081155523080000000000000000000pj50p7izmgt'
 --  ,'30000000085576509170000020000000000000nWY26u6HZkg'
 --  ,'30000000070261172680000000000000000000UH97Hf57fmo'
 --  ,'20000000000133096200000000000000000000iRiGKWHeKTk'
 --  ,'200000000001998872000000000000000000003L44HRnUyG6'
 --  ,'20000000000451460570000000000000000000wxwhO2NHtd1'
 --  ,'400000000000139392000000000000000000003L44HRnUyG6'
 --  ,'40000000000008526530000000000000000000BqEJogfhzsQ'
 --  ,'40000000000008545250000000000000000000BqEJogfhzsQ'
 --  ,'500000000004121517600000000000000000001JWpPmpTtvb'
 --  ,'50000000001192790820000000000000000000wdYdoLUi2qp'
 --  ,'500000000008642423300000000000000000005OWcghmjwQf'
 --  ,'30000000065081172430000000000000000000PuWXWTjxKuc'
 --  ,'300000000372241936800000000000000000002u8Dt2CHGgM'
 --  ,'30000000075513546190000000000000000000mL9hLdWFq4G'
 --  ,'200000000001537477700000000000000000002lI64fDBizX'
 --  ,'20000000000452032780000000000000000000wxwhO2NHtd1'
 --  ,'20000000000133926540000000000000000000iRiGKWHeKTk'
 --  ,'500000000008644614300000000000000000006vGtyhmslbL'
 --  ,'50000000000588995080000000000000000000TnIgC4RVWjS'
 --  ,'50000000000378426420000000000000000000Vt7cROddi38'
 --  ,'10000000025055893750000000000000000000qW2vsAMuveQ'
 --  ,'10000000025070746790000000000000000000qW2vsAMuveQ'
 --  ,'10000000025073015440000000000000000000qW2vsAMuveQ'
 --  ,'10000000025072919400000000000000000000qW2vsAMuveQ'
 --  ,'20000000000190633080000000000000000000qW2vsAMuveQ')
group by 1
);

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP1;

-- temp 2:
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;

CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
 SELECT T2.*
 FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS AS T2
 INNER JOIN /*+ BROADCAST */ DTPHTT.USG_A_USAGE_DAILY_RERATED_TMP1 AS T1
 WHERE T1.NTWRK_ACTVTY_ID = T2.NTWRK_ACTVTY_ID
   and T2.DATA_DT >= '${PREV_DATE_DATE[10]}'
   and T2.DATA_DT <= '${DATE_DATE}'
);

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;

 INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
 SELECT T2.*
 FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS AS T2
 INNER JOIN /*+ BROADCAST */ DTPHTT.USG_A_USAGE_DAILY_RERATED_TMP1 AS T1
 WHERE T1.NTWRK_ACTVTY_ID = T2.NTWRK_ACTVTY_ID
   and T2.DATA_DT >= '${PREV_DATE_DATE[20]}'
   and T2.DATA_DT <= '${PREV_DATE_DATE[11]}';

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;
   
 INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
 SELECT T2.*
 FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS AS T2
 INNER JOIN /*+ BROADCAST */ DTPHTT.USG_A_USAGE_DAILY_RERATED_TMP1 AS T1
 WHERE T1.NTWRK_ACTVTY_ID = T2.NTWRK_ACTVTY_ID
   and T2.DATA_DT >= '${PREV_DATE_DATE[30]}'
   and T2.DATA_DT <= '${PREV_DATE_DATE[21]}';

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;

 INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
 SELECT T2.*
 FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS AS T2
 INNER JOIN /*+ BROADCAST */ DTPHTT.USG_A_USAGE_DAILY_RERATED_TMP1 AS T1
 WHERE T1.NTWRK_ACTVTY_ID = T2.NTWRK_ACTVTY_ID
   and T2.DATA_DT >= '${PREV_DATE_DATE[40]}'
   and T2.DATA_DT <= '${PREV_DATE_DATE[31]}';

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;

 INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
 SELECT T2.*
 FROM ${DB_COMMON}.USG_A_USAGE_DAILY_POS AS T2
 INNER JOIN /*+ BROADCAST */ DTPHTT.USG_A_USAGE_DAILY_RERATED_TMP1 AS T1
 WHERE T1.NTWRK_ACTVTY_ID = T2.NTWRK_ACTVTY_ID
   and T2.DATA_DT >= '${PREV_DATE_DATE[45]}'
   and T2.DATA_DT <= '${PREV_DATE_DATE[41]}';

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;

 -- temp 3: raking
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3;

CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
 SELECT *,
        row_number () over (partition by NTWRK_ACTVTY_ID order by actvty_tmstmp ) as rank1
 FROM ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2
);

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3;

 -- temp 4:
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP4;

CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP4
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
 (
 SELECT 
   bd.call_srvc_type_cd
  ,bd.usg_srvc_prod_nm
  ,bd.call_type_cat
  ,bd.call_type_grp
  ,bd.call_type_sub_grp
  ,bd.data_chrg_meth
  ,bd.ntwrk_acty_rerated_ind
  ,bd.chrgd_sbscrpn_id
  ,bd.cvrg_area_type_cd
  ,bd.cvrg_area_type_dsc
  ,bd.chrgd_accs_meth_id
  ,bd.ntwk_acty_dirctn_cd
  ,bd.ntwk_acty_dirctn_dsc
  ,bd.ntwk_acty_path_type_cd
  ,bd.ntwk_acty_path_type_dsc
  ,bd.cllng_lac
  ,bd.cllng_ci
  ,bd.pre_pst_now_pmt_cd
  ,bd.wrls_rmr_type_cd
  ,bd.wrls_rmr_type_dsc
  ,bd.trmntn_rsn_cd
  ,bd.origng_srvc_num_val
  ,bd.origng_cell_site_id
  ,bd.trmng_cell_site_id
  ,bd.origng_imsi_num
  ,bd.trmng_imsi_num
  ,bd.origng_imei_num
  ,bd.trmng_imei_num
  ,bd.calld_from_hm_cntry_id
  ,bd.calld_to_hm_cntry_id
  ,bd.origng_hm_ntwk_opr_id
  ,bd.trmng_hm_ntwk_opr_id
  ,bd.prim_offer_id
  ,bd.prim_prod_id
  ,bd.rtng_online_offline_ind
  ,bd.chrgd_acct_id
  ,bd.bll_cycl_id
  ,bd.chrg_party_ind
  ,bd.origng_roamg_ntwk_opr_id
  ,bd.rmng_optr_id
  ,bd.rmng_cntry_cd
  ,bd.rmng_cntry_nm
  ,bd.calld_from_roamg_cntry_id
  ,bd.calld_from_roamg_cntry_nm
  ,bd.prmry_sbscrbr_blnc
  ,bd.scndry_sbscrbr_blnc
  ,bd.scndry_subs_typ
  ,bd.scndry_subs_bll_cycl_id
  ,bd.scndry_acct_id
  ,bd.prcng_zn_id
  ,bd.call_type_cd
  ,bd.ncall
  ,bd.dur_meas
  ,bd.dur_uom_cd
  ,bd.chrg_dur_range
  ,bd.chrg_dur_meas
  ,bd.chrg_dur_uom_cd
  ,bd.vas_ind_pock
  ,bd.ntwk_acty_chrg_debt_amt
  ,bd.ntwk_acty_chrg_amt_main
  ,bd.ntwk_acty_chrg_amt_bonus
  ,bd.ntwk_acty_chrg_amt_bonus_happy
  ,bd.ntwk_acty_chrg_amt_other
  ,bd.ntwk_acty_chrg_amt_loan
  ,bd.ntwk_acty_ttl_disc_amt
  ,bd.prmry_acct_ttl_chrg_amt
  ,bd.prmry_acct_prepd_chrg_amt
  ,bd.prmry_acct_pstpd_chrg_amt
  ,bd.prmry_acct_free_call_qty
  ,bd.prmry_acct_free_dur_sec
  ,bd.prmry_acct_fund_chrg_amt
  ,bd.scndry_acct_prepd_chrg_amt
  ,bd.scndry_acct_free_call_qty
  ,bd.scndry_acct_free_dur_sec
  ,bd.scndry_acct_fund_chrg_amt
  ,bd.call_frwd_ind
  ,bd.calld_to_roamg_cntry_id
  ,bd.calld_to_roamg_cntry_nm
  ,bd.trmng_roamg_ntwk_opr_id
  ,bd.atx_prod_id
  ,bd.prim_defnd_val_id
  ,bd.usg_srvc_prod_id
  ,bd.idd_prefix
  ,bd.diald_srvc_prefx_num_val
  ,bd.dialld_nm
  ,bd.ntwk_acty_chrg_amt
  ,bd.comp_cd
  ,bd.process_name
  ,bd.execution_id
  ,bd.apn_id_val
  ,bd.contnt_app_cd
  ,bd.rat_type_cd
  ,bd.rat_type_dsc
  ,bd.ttl_data_vol_num
  ,bd.ttl_data_vol_num_uom_cd
  ,bd.contnt_item_prod_id
  ,bd.cntnt_pymnt_ind
  ,bd.gprs_chrg_id
  ,bd.ggsn_ip_addr
  ,bd.srvc_type_cd
  ,bd.artm_type
  ,bd.ntwk_acty_chrg_amt_all_bonus
  ,bd.chrg_byte_other
  ,bd.chrg_byte
  ,bd.chrg_time_other
  ,bd.chrg_time
  ,bd.trmng_accs_meth_id
  ,bd.usg_type_cd
  ,bd.ntwrk_actvty_id
  ,bd.ntwk_acty_start_dttm
  ,bd.call_nation
  ,bd.data_connectivity
  ,bd.trmng_sbscrpn_id
  ,bd.actvty_tmstmp
  ,bd.ntwk_acty_start_dt
  ,bd.hr
  ,bd.data_dt
  ,bd.ntwk_acty_roamg_prtnr_chrg_amt -- add new
  ,bd.ntwk_acty_sub_seq_ref_num      -- add new
 FROM ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3       AS RT
 INNER JOIN ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3 AS BD
   ON RT.NTWRK_ACTVTY_ID = BD.NTWRK_ACTVTY_ID
  AND RT.rank1 - 1       = BD.rank1
 where rt.ntwrk_acty_rerated_ind = 1
   and rt.data_dt = '${DATE_DATE}'
);

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP4;

/*##############################################################################
#                   ${DB_COMMON}.USG_A_USAGE_DAILY_RERATED
##############################################################################*/

ALTER TABLE DTPHTC.USG_A_USAGE_DAILY_RERATED DROP IF EXISTS PARTITION (DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)));

REFRESH DTPHTC.USG_A_USAGE_DAILY_RERATED;

INSERT INTO DTPHTC.USG_A_USAGE_DAILY_RERATED PARTITION (DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
  CALL_SRVC_TYPE_CD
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
 ,CAST(PRMRY_SBSCRBR_BLNC * -1 AS DECIMAL(18,4))  AS PRMRY_SBSCRBR_BLNC
 ,CAST(SCNDRY_SBSCRBR_BLNC * -1 AS DECIMAL(18,4)) AS SCNDRY_SBSCRBR_BLNC
 ,SCNDRY_SUBS_TYP
 ,SCNDRY_SUBS_BLL_CYCL_ID
 ,SCNDRY_ACCT_ID
 ,PRCNG_ZN_ID
 ,CALL_TYPE_CD
 ,(NCALL * -1) AS NCALL
 ,CAST(DUR_MEAS * -1 AS DECIMAL(18,4)) AS DUR_MEAS
 ,DUR_UOM_CD
 ,CHRG_DUR_RANGE
 ,CAST(CHRG_DUR_MEAS * -1 AS DECIMAL(18,4)) AS CHRG_DUR_MEAS
 ,CHRG_DUR_UOM_CD
 ,VAS_IND_POCK
 ,CAST(NTWK_ACTY_CHRG_DEBT_AMT * -1 AS DECIMAL(18,4))        AS NTWK_ACTY_CHRG_DEBT_AMT
 ,CAST(NTWK_ACTY_CHRG_AMT_MAIN * -1 AS DECIMAL(18,4))        AS NTWK_ACTY_CHRG_AMT_MAIN
 ,CAST(NTWK_ACTY_CHRG_AMT_BONUS * -1 AS DECIMAL(18,4))       AS NTWK_ACTY_CHRG_AMT_BONUS
 ,CAST(NTWK_ACTY_CHRG_AMT_BONUS_HAPPY * -1 AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY
 ,CAST(NTWK_ACTY_CHRG_AMT_OTHER * -1 AS DECIMAL(18,4))       AS NTWK_ACTY_CHRG_AMT_OTHER
 ,CAST(NTWK_ACTY_CHRG_AMT_LOAN * -1 AS DECIMAL(18,4))        AS NTWK_ACTY_CHRG_AMT_LOAN
 ,CAST(NTWK_ACTY_TTL_DISC_AMT * -1 AS DECIMAL(18,4))         AS NTWK_ACTY_TTL_DISC_AMT
 ,CAST(PRMRY_ACCT_TTL_CHRG_AMT * -1 AS DECIMAL(18,4))        AS PRMRY_ACCT_TTL_CHRG_AMT
 ,CAST(PRMRY_ACCT_PREPD_CHRG_AMT * -1 AS DECIMAL(18,4))      AS PRMRY_ACCT_PREPD_CHRG_AMT
 ,CAST(PRMRY_ACCT_PSTPD_CHRG_AMT * -1 AS DECIMAL(18,4))      AS PRMRY_ACCT_PSTPD_CHRG_AMT
 ,CAST(PRMRY_ACCT_FREE_CALL_QTY  * -1 AS DECIMAL(18,4))      AS PRMRY_ACCT_FREE_CALL_QTY
 ,CAST(PRMRY_ACCT_FREE_DUR_SEC * -1 AS DECIMAL(18,4))        AS PRMRY_ACCT_FREE_DUR_SEC
 ,CAST(PRMRY_ACCT_FUND_CHRG_AMT * -1 AS DECIMAL(18,4))       AS PRMRY_ACCT_FUND_CHRG_AMT
 ,CAST(SCNDRY_ACCT_PREPD_CHRG_AMT * -1 AS DECIMAL(18,4))     AS SCNDRY_ACCT_PREPD_CHRG_AMT
 ,CAST(SCNDRY_ACCT_FREE_CALL_QTY * -1 AS DECIMAL(18,4))      AS SCNDRY_ACCT_FREE_CALL_QTY
 ,CAST(SCNDRY_ACCT_FREE_DUR_SEC * -1 AS DECIMAL(18,4))       AS SCNDRY_ACCT_FREE_DUR_SEC
 ,CAST(SCNDRY_ACCT_FUND_CHRG_AMT * -1 AS DECIMAL(18,4))      AS SCNDRY_ACCT_FUND_CHRG_AMT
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
 ,CAST(NTWK_ACTY_CHRG_AMT * -1 AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT
 ,COMP_CD
 ,PROCESS_NAME
 ,EXECUTION_ID
 ,APN_ID_VAL
 ,CONTNT_APP_CD
 ,RAT_TYPE_CD
 ,RAT_TYPE_DSC
 ,CAST(TTL_DATA_VOL_NUM * -1 AS DECIMAL(38,4)) AS TTL_DATA_VOL_NUM
 ,TTL_DATA_VOL_NUM_UOM_CD
 ,CONTNT_ITEM_PROD_ID
 ,CNTNT_PYMNT_IND
 ,GPRS_CHRG_ID
 ,GGSN_IP_ADDR
 ,SRVC_TYPE_CD
 ,ARTM_TYPE
 ,CAST(NTWK_ACTY_CHRG_AMT_ALL_BONUS * -1 AS DECIMAL(18,4)) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS
 ,CAST(CHRG_BYTE_OTHER * -1 AS DECIMAL(18,4))              AS CHRG_BYTE_OTHER
 ,CAST(CHRG_BYTE * -1 AS DECIMAL(18,4))                    AS CHRG_BYTE
 ,CAST(CHRG_TIME_OTHER * -1 AS DECIMAL(18,4))              AS CHRG_TIME_OTHER
 ,CAST(CHRG_TIME * -1 AS DECIMAL(18,4))                    AS CHRG_TIME
 ,TRMNG_ACCS_METH_ID
 ,USG_TYPE_CD
 ,NTWRK_ACTVTY_ID
 ,NTWK_ACTY_START_DTTM
 ,CALL_NATION
 ,DATA_CONNECTIVITY
 ,TRMNG_SBSCRPN_ID
 ,ACTVTY_TMSTMP
 ,NTWK_ACTY_START_DT
 ,HR
 ,CAST(NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT * -1 AS BIGINT) AS NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT -- add new
 ,NTWK_ACTY_SUB_SEQ_REF_NUM      -- add new
FROM ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP4;

REFRESH DTPHTC.USG_A_USAGE_DAILY_RERATED;

-- DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP1;
-- DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP2;
-- DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP3;
-- DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RERATED_TMP4;
	
