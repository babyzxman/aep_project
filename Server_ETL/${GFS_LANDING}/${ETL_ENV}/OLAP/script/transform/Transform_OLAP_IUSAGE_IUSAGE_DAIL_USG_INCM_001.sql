/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USG_INCM_POP
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  DAIL_USG_INCM_POP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USG_INCM_POP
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

--# VOL_CDR_OFFNET_PRE
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  CAST(IC.NTWK_ACTY_START_DT AS TIMESTAMP) AS CALL_START_DT,
        IC.ORIGNG_SRVC_NUM_VAL,
        CAST(NULL AS STRING)     AS ACCS_METH_ID,
        IC.TRMNTNG_NMBR          AS ACCS_METH_VAL,
        IC.ORIGNG_NTWK_CD,
        IC.INTRCONN_PARTY_ID,
        IC.SRVC_TYPE_CD,
        IC.AIRTM_TYPE_CD,
        IC.NET_ACTY_DUR_TM,
        IC.NTWK_ACTY_RAW_QTY,
		IC.NO_OF_EVENTS,
	    NTWK.NTWK_NM             AS INTC_NTWK_NM
FROM ${DB_COMMON}.IC_USAGE_DAILY AS IC
LEFT JOIN DTPHTA.NTWK AS NTWK
   ON IC.ORIGNG_NTWK_CD      = CAST(NTWK.NTWK_CD AS VARCHAR(10))
WHERE IC.DATA_DATE           >= '${PREV_DATE_DATE[1]}'
  AND IC.DATA_DATE           <= '${NEXT_DATE_DATE[2]}'
  AND IC.NTWK_ACTY_START_DT  = '${DATE_DATE}'
  AND IC.NTWK_ACTY_DIRCTN_CD = 1  -- Incoming
  AND IC.TRMNTNG_NMBR IS NOT NULL
  AND COALESCE(NTWK.NTWK_SRC_CD,'') NOT IN ('0041','0099','0048')  -- 0041 = DTN(Domestic), 0099 = DTAC, 0048 = DTNFIXED
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET;

--# VOL_CDR_OFFNET_SUMM
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET_SUMM;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET_SUMM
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
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS AIS_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS AIS_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS AIS_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS AIS_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'AIS','AWN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS AIS_MMS_NBYTE,
-- DPC
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DPC_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS DPC_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DPC_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DPC_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DPC'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS DPC_MMS_NBYTE,
-- DTN
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DTN_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS DTN_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DTN_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS DTN_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'DTN'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS DTN_MMS_NBYTE,
-- Hutch
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS HUTCH_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS HUTCH_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS HUTCH_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS HUTCH_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'Hutch'
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS HUTCH_MMS_NBYTE,
-- TRUE MOVE
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS TRUE_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS TRUE_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS TRUE_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS TRUE_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') IN ( 'TRUE MOVE','TUC')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                       A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS TRUE_MMS_NBYTE,
-- TTT Broadband
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'TTT Broadband'
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS TTT_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') = 'TTT Broadband'
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS TTT_VC_DURN,
-- Others add not in (TUC and AWN)
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 0  THEN  -- VOICE
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS OTH_VC_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 0  THEN -- VOICE
                      A.NET_ACTY_DUR_TM
                 ELSE 0 END)                               AS OTH_VC_DURN,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 1  THEN -- SMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS OTH_SMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NO_OF_EVENTS
                 ELSE 0 END)                               AS OTH_MMS_CNT,
        SUM(CASE WHEN COALESCE(A.INTC_NTWK_NM,'OTH') NOT IN ('AIS','DPC','Hutch','TRUE MOVE','TTT Broadband','AWN','TUC','DTN')
                 AND  A.SRVC_TYPE_CD = 5  THEN -- MMS
                      A.NTWK_ACTY_RAW_QTY / 1024.00
                 ELSE 0 END)                               AS OTH_MMS_NBYTE
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET AS A
WHERE A.INTC_NTWK_NM <> 'DTAC'
GROUP BY 1,2,3
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET_SUMM;


