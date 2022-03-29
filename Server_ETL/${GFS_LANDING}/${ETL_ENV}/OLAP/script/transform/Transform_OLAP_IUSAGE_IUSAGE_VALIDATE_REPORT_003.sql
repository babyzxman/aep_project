--T3

SET MEM_LIMIT = 200g;

truncate DTPHTT.T3_VLDT;

--Voice Prepaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Voice-Prepaid'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_VCE_USG'  AS T2_TABLE
        ,  'USG_A_VCE_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_vce_usage_daily_pre
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '0' --prepaid
group by 1
order by 1;

--SMS Prepaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'SMS-Prepaid'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_SMS_USG'  AS T2_TABLE
        ,  'USG_A_SMS_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_sms_usage_daily_pre
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '0' --prepaid
group by 1
order by 1;

--MMS Prepaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'MMS-Prepaid'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_MMS_USG'  AS T2_TABLE
        ,  'USG_A_MMS_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_mms_usage_daily_pre
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '0' --prepaid
group by 1
order by 1;

--DATA Prepaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'DATA-Prepaid'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_DTA_USG'  AS T2_TABLE
        ,  'USG_A_DATA_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_data_usage_daily_pre
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '0' --prepaid
group by 1
order by 1;

--VAS Prepaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Content-Prepaid'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_VAS_USG'  AS T2_TABLE
        ,  'USG_A_VAS_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_vas_usage_daily_pre
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '0' --prepaid
group by 1
order by 1;

--NON-CHARGE
--Voice Preapid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Non charge - Prepaid - Voice'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
        ,  'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,   CAST(CAST(0  AS DECIMAL(38,6)) AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pre
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Prepaid'
and SRVC_TYPE_CD = 'VOICE' -- SMS, DATA
group by 1
order by 1;

--SMS Preapid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Non charge - Prepaid - SMS'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
        ,  'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,   CAST(0  AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pre
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Prepaid'
and SRVC_TYPE_CD = 'SMS'
group by 1
order by 1;

--DATA Preapid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Non charge - Prepaid - Data'   AS CDR_TYPE	
        ,  'Prepaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
        ,  'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,   CAST(0  AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pre
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Prepaid'
and SRVC_TYPE_CD = 'DATA'
group by 1
order by 1;

--Voice Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'Voice-Postpaid'   AS CDR_TYPE	
        ,  'Postpaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_VCE_USG'  AS T2_TABLE
        ,  'USG_A_VCE_USAGE_DAILY_POS' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.USG_A_VCE_USAGE_DAILY_POS
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '1' --postpaid
group by 1
order by 1;

--SMS Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'SMS-Postpaid'   AS CDR_TYPE	
        ,  'Postpaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_SMS_USG'  AS T2_TABLE
        ,  'USG_A_SMS_USAGE_DAILY_POS' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.USG_A_SMS_USAGE_DAILY_POS
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '1' --postpaid
group by 1
order by 1;

--MMS Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        ,  'MMS-Postpaid'   AS CDR_TYPE	
        ,  'Postpaid'  AS   ACCT_TYPE		
        ,  'DWB_NTWRK_MMS_USG'  AS T2_TABLE
        ,  'USG_A_MMS_USAGE_DAILY_POS' AS  T3_TABLE
		,   count(*)  AS  RECORD_CNT
		,  CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_mms_usage_daily_pos
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '1' --postpaid
group by 1
order by 1;

--DATA Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'DATA-Postpaid'   AS CDR_TYPE	
        , 'Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_DTA_USG'  AS T2_TABLE
        , 'USG_A_DATA_USAGE_DAILY_POS' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_data_usage_daily_pos
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '1' --postpaid
group by 1
order by 1;

--VAS Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'Content-Postpaid'   AS CDR_TYPE	
        , 'Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_VAS_USG'  AS T2_TABLE
        , 'USG_A_VAS_USAGE_DAILY_POS' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(sum(coalesce(ntwk_acty_chrg_amt,0)) AS DECIMAL(38,6)) target_ntwk_acty_chrg_amt
from dtphtc.usg_a_vas_usage_daily_pos
where data_dt = '${DATE_DATE}'
and pre_pst_now_pmt_cd = '1' --postpaid
and not ((CNTNT_PYMNT_IND = 1 and ntwk_acty_chrg_amt < 0 ))
group by 1
order by 1;

--NON-CHARGE
--Voice Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'Non charge - Postpaid - Voice'   AS CDR_TYPE	
        , 'Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
        , 'USG_A_NON_CHRG_USAGE_DAILY_POS' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(0  AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pos
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Postpaid'
and SRVC_TYPE_CD = 'VOICE' -- SMS, DATA
group by 1
order by 1;

--SMS Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'Non charge - Postpaid - SMS'   AS CDR_TYPE	
        , 'Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
        , 'USG_A_NON_CHRG_USAGE_DAILY_POS' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(0  AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pos
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Postpaid'
and SRVC_TYPE_CD = 'SMS'
group by 1
order by 1;

--DATA Postpaid
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'Non charge - Postpaid - Data'   AS CDR_TYPE	
        , 'Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
        , 'USG_A_NON_CHRG_USAGE_DAILY_POS' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(0  AS DECIMAL(38,6))
from dtphtc.usg_a_non_chrg_usage_daily_pos
where data_dt = '${DATE_DATE}'
and PRE_PST_NOW_PMT_CD = 'Postpaid'
and SRVC_TYPE_CD = 'DATA'
group by 1
order by 1;

-- Voice ACCT T3
INSERT INTO DTPHTT.T3_VLDT	
select data_dt as DATA_DATE
        , 'Voice-ACCT'   AS CDR_TYPE	
        , 'Prepaid&Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_VCE_USG_SB_ACCT'  AS T2_TABLE
        , 'USG_T_SUB_ACCT_USAGE_DAILY' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(sum(coalesce(sub_acct_chrg_amt,0)) AS DECIMAL(38,6)) target_sub_acct_chrg_amt
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATE_DATE}'
and usg_type_cd = 'VOICE' --VOICE
group by 1
order by 1;

-- DATA ACCT T3
INSERT INTO DTPHTT.T3_VLDT
select data_dt as DATA_DATE	
        , 'DATA-ACCT'   AS CDR_TYPE	
        , 'Prepaid&Postpaid'  AS   ACCT_TYPE	
        , 'DWB_NTWRK_DTA_USG_SB_ACCT'  AS T2_TABLE
        , 'USG_T_SUB_ACCT_USAGE_DAILY' AS  T3_TABLE
		, count(*)  AS  RECORD_CNT
		, CAST(sum(coalesce(sub_acct_chrg_amt,0)) AS DECIMAL(38,6)) target_sub_acct_chrg_amt
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATE_DATE}'
and usg_type_cd = 'DATA' --DATA
group by 1
order by 1;

-- SMS ACCT T3
INSERT INTO DTPHTT.T3_VLDT
select data_dt as DATA_DATE	
        , 'SMS-ACCT'   AS CDR_TYPE	
        , 'Prepaid&Postpaid'  AS   ACCT_TYPE	
        , 'DWB_NTWRK_SMS_USG_SB_ACCT'  AS T2_TABLE
		, 'USG_T_SUB_ACCT_USAGE_DAILY' AS  T3_TABLE
		, count(*) RECORD_CNT
		, CAST(sum(coalesce(sub_acct_chrg_amt,0)) AS DECIMAL(38,6)) target_sub_acct_chrg_amt
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATE_DATE}'
and usg_type_cd = 'SMS' --SMS
group by 1
order by 1;

-- MMS ACCT T3
INSERT INTO DTPHTT.T3_VLDT
select data_dt as DATA_DATE	
        , 'MMS-ACCT'   AS CDR_TYPE	
        , 'Prepaid&Postpaid'  AS   ACCT_TYPE		
        , 'DWB_NTWRK_MMS_USG_SB_ACCT'  AS T2_TABLE
		, 'USG_T_SUB_ACCT_USAGE_DAILY' AS  T3_TABLE
		, count(*) RECORD_CNT
		, CAST(sum(coalesce(sub_acct_chrg_amt,0)) AS DECIMAL(38,6)) target_sub_acct_chrg_amt
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATE_DATE}'
and usg_type_cd = 'MMS' --MMS
group by 1
order by 1;

-- VAS ACCT T3
INSERT INTO DTPHTT.T3_VLDT
select data_dt as DATA_DATE
		, 'Content-ACCT'   AS CDR_TYPE	
        , 'Prepaid&Postpaid'  AS   ACCT_TYPE	
        , 'DWB_NTWRK_VAS_USG_SB_ACCT'  AS T2_TABLE
		, 'USG_T_SUB_ACCT_USAGE_DAILY' AS  T3_TABLE
		, count(*) RECORD_CNT
		, CAST(sum(coalesce(sub_acct_chrg_amt,0)) AS DECIMAL(38,6)) target_sub_acct_chrg_amt
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATE_DATE}'
and usg_type_cd = 'CONTENT' --CONTENT
group by 1
order by 1;


