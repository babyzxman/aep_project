/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_PRP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USG_INCM_PRP
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  DAIL_USG_INCM_PRP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USG_INCM_PRP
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
#  1.0     Ugrite H.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--# Create temporary table for SUB_PROFILE --
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF1;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF1
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
	SELECT SBSCRPN_ID, SBSCRPN_START_DT, SBSCRPN_END_DT, ACCS_METH_VAL, ACCT_ID
	FROM (
	SELECT 
	skey_sub_id as SBSCRPN_ID,
	start_date as SBSCRPN_START_DT,
	end_date as SBSCRPN_END_DT,
	msisdn_encr as ACCS_METH_VAL,
	sub_id as ACCT_ID,
	row_number () over (partition by skey_sub_id order by end_date desc) as rank_no
	FROM ${DB_BASE}.dwl_primary_msisdn_lkp
	WHERE end_date >= date_add(cast('${DATE_DATE}' as timestamp),-30)
	) V
	WHERE V.rank_no = 1
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF1;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF2;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF2
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
	SELECT 
		PROF.*
		,CAST(CASE ACCT.ACCT_TYPE_CD WHEN 1 THEN 'POST_PAID'
								WHEN 0 THEN 'PRE_PAID'
								ELSE 'UNKNOW'
		 END as STRING) AS TELP_TYPE
	FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF1 as PROF
	LEFT JOIN ${DB_COMMON}.acct as ACCT
		ON PROF.ACCT_ID = ACCT.ACCT_ID
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_SB_PROF2;

--# VOL_CDR_OFFNET_PRE
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_PRE;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_PRE
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'

WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  CAST(IC.NTWK_ACTY_START_DT as timestamp) AS CALL_START_DT,
        --IC.NTWK_ACTY_START_TM AS CALL_START_TM,
        IC.origng_srvc_num_val,
        CAST(NULL as STRING) AS ACCS_METH_ID,
        IC.TRMNTNG_NMBR AS ACCS_METH_VAL,
        IC.ORIGNG_NTWK_CD,
        IC.INTRCONN_PARTY_ID,
        IC.SRVC_TYPE_CD,
        IC.AIRTM_TYPE_CD,
        IC.NET_ACTY_DUR_TM,
        IC.NTWK_ACTY_RAW_QTY,
        NTWK.NTWK_NM as INTC_NTWK_NM
FROM ${DB_COMMON}.IC_USAGE_DAILY AS IC
--LEFT JOIN ${DB_COMMON}.DWB_NTWRK_IC AS NTWK
--ON IC.ORIGNG_NTWK_CD = CAST(NTWK.NTWRK_CD AS VARCHAR(10))
LEFT JOIN DTPV2HTB.NTWK AS NTWK
ON IC.ORIGNG_NTWK_CD = CAST(NTWK.NTWK_CD AS VARCHAR(10))
WHERE cast(IC.DATA_DATE as timestamp) >= date_add(cast('${DATE_DATE}' as timestamp),-2)
AND cast(IC.DATA_DATE as timestamp) <= date_add(cast('${DATE_DATE}' as timestamp),2)
AND IC.NTWK_ACTY_START_DT = '${PREV_DATE_DATE[2]}'
AND IC.NTWK_ACTY_DIRCTN_CD = 1  -- Incoming
AND IC.TRMNTNG_NMBR IS NOT NULL
AND COALESCE(NTWK.NTWK_SRC_CD,'') NOT IN ('0041','0099','0048')  /* 0041 = DTN(Domestic) 0099 = DTAC 0048= DTNFIXED*/
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_PRE;

--# VOL_CDR_OFFNET_SUMM
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_SUMM;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_SUMM
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  A.CALL_START_DT,
        A.ACCS_METH_ID,
        A.ACCS_METH_VAL,
-- AIS
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS AIS_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS AIS_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS AIS_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS AIS_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS AIS_MMS_NBYTE,
-- DPC
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS DPC_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS DPC_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS DPC_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS DPC_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS DPC_MMS_NBYTE,
-- DTN
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS DTN_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS DTN_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS DTN_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS DTN_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS DTN_MMS_NBYTE,
-- Hutch
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS HUTCH_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS HUTCH_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS HUTCH_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS HUTCH_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS HUTCH_MMS_NBYTE,
-- TRUE MOVE
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS TRUE_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS TRUE_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS TRUE_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS TRUE_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                       A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS TRUE_MMS_NBYTE,
-- TTT Broadband
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'TTT Broadband'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS TTT_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'TTT Broadband'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS TTT_VC_DURN,
-- Others add not in (TUC and AWN)
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      1
                 ELSE 0 END)                               AS OTH_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS OTH_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      1
                 ELSE 0 END)                               AS OTH_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      1
                 ELSE 0 END)                               AS OTH_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS OTH_MMS_NBYTE
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_PRE AS A
WHERE A.INTC_NTWK_NM <> 'DTAC'
GROUP BY 1,2,3
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_PRP_OFFNET_SUMM;


