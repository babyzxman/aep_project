/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_002.sql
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
#  2.0     Nathawut K.          2023-08-24         Add condition in step IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS => COALESCE(TRMNG_HM_NTWK_OPR_ID,'-1') <> '1007'
#  ---------------------------------------------------------------------
########################################################################*/

--# RATE_USAGE: Create temp table for Usage Daily
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  NARU.NTWRK_ACTVTY_ID,
        NARU.DATA_DT,
        CAST(NARU.NTWK_ACTY_START_DTTM as timestamp) as NTWK_ACTY_START_DTTM,
        CAST(NARU.NTWK_ACTY_START_DT   as timestamp) AS CALL_START_DT,
	NARU.call_srvc_type_cd         AS call_nation,
	NARU.call_type_cat             AS call_type_cat,
	NARU.call_type_grp             AS call_type_grp,
        NARU.ORIGNG_SRVC_NUM_VAL       AS ORIGNG_SRVC_NUM_VAL,
        CAST(NULL as STRING)           AS ACCS_METH_ID,
        NARU.TRMNG_ACCS_METH_ID        AS ACCS_METH_VAL,
	NARU.COMP_CD                   AS COMP_CD,
        sum(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN NARU.DUR_MEAS END ) AS MD_DUR_TM,
	sum(ncall)                     AS ncall
FROM ${DB_COMMON}.USG_A_USAGE_DAILY    AS NARU
WHERE NARU.DATA_DT >= '${PREV_DATE_DATE[1]}'
  AND NARU.DATA_DT  < '${NEXT_DATE_DATE[2]}'
  AND NARU.NTWK_ACTY_START_DT     = '${DATE_DATE}'
  AND NARU.NTWK_ACTY_PATH_TYPE_CD = 0 -- OnNet
  AND NARU.TRMNG_ACCS_METH_ID IS NOT NULL
  AND COALESCE(NARU.TRMNG_HM_NTWK_OPR_ID,'-1') <> '1007'
  group by 1,2,3,4,5,6,7,8,9,10,11
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS;

/*
--# RATE_USAGE_CHARGE: Create temp table for Usage Daily Sub Acct.
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_USG_SBACCT;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_USG_SBACCT
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  NTWK_ACTY_ID as NTWRK_ACTVTY_ID,
		DATA_DT,
		NTWK_ACTY_START_DTTM,
		USG_SRVC_PROD_ID,
		CHRGD_ACCS_METH_ID,
		SUM(COALESCE(NTWRK_ACTY_CHRG_AMT,0)) AS NTWK_ACTY_CHRG_AMT
FROM ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY AS NARUC
WHERE cast(DATA_DT as timestamp) >= date_add(cast('${DATE_DATE}' as timestamp),-3)
  AND cast(DATA_DT as timestamp) < date_add(cast('${DATE_DATE}' as timestamp), 2)
  AND cast(NTWK_ACTY_START_DTTM as timestamp) >= cast('${PREV_DATE_DATE[2]}' as timestamp)
  AND cast(NTWK_ACTY_START_DTTM as timestamp) <  date_add(cast('${PREV_DATE_DATE[2]}' as timestamp),1)
  AND COALESCE(NARUC.PRE_PST_NOW_PMT_CD,'99') IN ('0','1')
GROUP BY 1,2,3,4,5
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_USG_SBACCT;

--#VOL_CDR_ONNET_CBS
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT 
	 NARU.CALL_START_DT
	--,CAST(NARU.NTWK_ACTY_START_DTTM AS TIME(6)) AS CALL_START_TM
	,NARU.ORIGNG_SRVC_NUM_VAL
	,NARU.ACCS_METH_ID
	,NARU.ACCS_METH_VAL
	,NARUC.USG_SRVC_PROD_ID
	,NARUC.NTWK_ACTY_CHRG_AMT AS ACTL_AMT
	,NARU.BASE_AMT
	,NARU.MD_DUR_TM
	,NARU.UNT_QTY
	,NARU.UNT_CNT
	,NARU.CO_PARTY_ID
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_USG_DAIL AS NARU
INNER JOIN ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_USG_SBACCT AS NARUC
	ON NARU.NTWRK_ACTVTY_ID = NARUC.NTWRK_ACTVTY_ID
	AND NARU.NTWK_ACTY_START_DTTM = NARUC.NTWK_ACTY_START_DTTM
	AND NARU.DATA_DT = NARUC.DATA_DT
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS;
*/

--#VOL_CDR_ONNET_SUMM
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  ONNET.CALL_START_DT,
        ONNET.ACCS_METH_ID,
        ONNET.ACCS_METH_VAL,
-- Voice ALL ONNET(DTAC+TRINET)
        SUM(CASE WHEN ONNET.CALL_NATION   = 'Domestic'
			      AND ONNET.CALL_TYPE_CAT = 'Voice'  THEN
                      ONNET.NCALL  ELSE 0 END )                    AS DTAC_VC_CNT,
        SUM(CASE WHEN ONNET.CALL_NATION   = 'Domestic'
				  AND ONNET.CALL_TYPE_CAT = 'Voice'  THEN
                      ONNET.MD_DUR_TM ELSE      0
            END )                                                  AS DTAC_VC_DURN,
-- SMS ALL ONNET(DTAC+TRINET)
       SUM(CASE WHEN ONNET.CALL_NATION  <> 'Roaming'
				 AND ONNET.CALL_TYPE_GRP = 'SMS'  THEN
                     ONNET.NCALL ELSE      0
            END )                                                  AS DTAC_SMS_CNT,
-- MMS ALL ONNET(DTAC+TRINET)
       SUM(CASE WHEN ONNET.CALL_NATION  <> 'Roaming'
				 AND ONNET.CALL_TYPE_GRP = 'MMS'  THEN
                     ONNET.NCALL ELSE      0
            END )                                                  AS DTAC_MMS_CNT,
       0 AS DTAC_MMS_NBYTE,
--TRINET
-- Voice
        SUM(CASE WHEN ONNET.CALL_NATION   = 'Domestic' AND ONNET.COMP_CD = '20'
			      AND ONNET.CALL_TYPE_CAT = 'Voice'  THEN
                      ONNET.NCALL  ELSE      0
            END )                                                  AS TRINET_VC_CNT,
        SUM(CASE WHEN ONNET.CALL_NATION   = 'Domestic' AND ONNET.COMP_CD = '20'
				  AND ONNET.CALL_TYPE_CAT = 'Voice'  THEN
                      ONNET.MD_DUR_TM ELSE      0
            END )                                                  AS TRINET_VC_DURN,
-- SMS
       SUM(CASE WHEN ONNET.CALL_NATION  <> 'Roaming' AND ONNET.COMP_CD = '20'
				 AND ONNET.CALL_TYPE_GRP = 'SMS'  THEN
                     ONNET.NCALL ELSE      0
            END )                                                  AS TRINET_SMS_CNT,
-- MMS
       SUM(CASE WHEN ONNET.CALL_NATION  <> 'Roaming' AND ONNET.COMP_CD = '20'
				 AND ONNET.CALL_TYPE_GRP = 'MMS'  THEN
                     ONNET.NCALL ELSE      0
            END)                                                  AS TRINET_MMS_CNT,
       0 AS TRINET_MMS_NBYTE  /* GAP in ABACUS */
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS AS ONNET
GROUP BY 1,2,3
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM;

