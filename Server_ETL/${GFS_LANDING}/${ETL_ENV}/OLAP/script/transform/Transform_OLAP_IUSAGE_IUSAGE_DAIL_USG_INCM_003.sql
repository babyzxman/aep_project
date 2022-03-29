/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_003.sql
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
--#VOL_CDR_INCM_SUMM
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_SUMM;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_SUMM
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT  COALESCE(A.CALL_START_DT,B.CALL_START_DT) AS CALL_START_DT,
        COALESCE(A.ACCS_METH_ID,B.ACCS_METH_ID)   AS ACCS_METH_ID,
        COALESCE(A.ACCS_METH_VAL,B.ACCS_METH_VAL) AS ACCS_METH_VAL,
        COALESCE(A.DTAC_VC_CNT , 0 )              AS  DTAC_VC_CNT  ,
        COALESCE(A.DTAC_VC_DURN, 0 )              AS  DTAC_VC_DURN ,
        COALESCE(A.DTAC_SMS_CNT, 0 )              AS  DTAC_SMS_CNT ,
        COALESCE(A.DTAC_MMS_CNT, 0 )              AS  DTAC_MMS_CNT ,
        COALESCE(A.DTAC_MMS_NBYTE, 0 )            AS  DTAC_MMS_NBYTE ,
        COALESCE(A.TRINET_VC_CNT , 0 )            AS  TRINET_VC_CNT  ,
        COALESCE(A.TRINET_VC_DURN, 0 )            AS  TRINET_VC_DURN ,
        COALESCE(A.TRINET_SMS_CNT, 0 )            AS  TRINET_SMS_CNT ,
        COALESCE(A.TRINET_MMS_CNT, 0 )            AS  TRINET_MMS_CNT ,
        COALESCE(A.TRINET_MMS_NBYTE, 0 )          AS  TRINET_MMS_NBYTE ,
        COALESCE(B.AIS_VC_CNT , 0 )               AS  AIS_VC_CNT   ,
        COALESCE(B.AIS_VC_DURN, 0 )               AS  AIS_VC_DURN  ,
        COALESCE(B.AIS_SMS_CNT, 0 )               AS  AIS_SMS_CNT  ,
        COALESCE(B.AIS_MMS_CNT, 0 )               AS  AIS_MMS_CNT  ,
        COALESCE(B.AIS_MMS_NBYTE, 0 )             AS  AIS_MMS_NBYTE  ,
        COALESCE(B.DPC_VC_CNT , 0 )               AS  DPC_VC_CNT   ,
        COALESCE(B.DPC_VC_DURN, 0 )               AS  DPC_VC_DURN  ,
        COALESCE(B.DPC_SMS_CNT, 0 )               AS  DPC_SMS_CNT  ,
        COALESCE(B.DPC_MMS_CNT, 0 )               AS  DPC_MMS_CNT  ,
        COALESCE(B.DPC_MMS_NBYTE, 0 )             AS  DPC_MMS_NBYTE  ,
        COALESCE(B.DTN_VC_CNT , 0 )               AS  DTN_VC_CNT   ,
        COALESCE(B.DTN_VC_DURN, 0 )               AS  DTN_VC_DURN  ,
        COALESCE(B.DTN_SMS_CNT, 0 )               AS  DTN_SMS_CNT  ,
        COALESCE(B.DTN_MMS_CNT, 0 )               AS  DTN_MMS_CNT  ,
        COALESCE(B.DTN_MMS_NBYTE, 0 )             AS  DTN_MMS_NBYTE  ,
        COALESCE(B.HUTCH_VC_CNT , 0 )             AS  HUTCH_VC_CNT ,
        COALESCE(B.HUTCH_VC_DURN, 0 )             AS  HUTCH_VC_DURN,
        COALESCE(B.HUTCH_SMS_CNT, 0 )             AS  HUTCH_SMS_CNT,
        COALESCE(B.HUTCH_MMS_CNT, 0 )             AS  HUTCH_MMS_CNT,
        COALESCE(B.HUTCH_MMS_NBYTE, 0 )           AS  HUTCH_MMS_NBYTE,
        COALESCE(B.TRUE_VC_CNT , 0 )              AS  TRUE_VC_CNT  ,
        COALESCE(B.TRUE_VC_DURN, 0 )              AS  TRUE_VC_DURN ,
        COALESCE(B.TRUE_SMS_CNT, 0 )              AS  TRUE_SMS_CNT ,
        COALESCE(B.TRUE_MMS_CNT, 0 )              AS  TRUE_MMS_CNT ,
        COALESCE(B.TRUE_MMS_NBYTE, 0 )            AS  TRUE_MMS_NBYTE ,
        COALESCE(B.TTT_VC_CNT , 0 )               AS  TTT_VC_CNT   ,
        COALESCE(B.TTT_VC_DURN, 0 )               AS  TTT_VC_DURN  ,
        COALESCE(B.OTH_VC_CNT , 0 )               AS  OTH_VC_CNT   ,
        COALESCE(B.OTH_VC_DURN, 0 )               AS  OTH_VC_DURN  ,
        COALESCE(B.OTH_SMS_CNT, 0 )               AS  OTH_SMS_CNT  ,
        COALESCE(B.OTH_MMS_CNT, 0 )               AS  OTH_MMS_CNT  ,
        COALESCE(B.OTH_MMS_NBYTE, 0 )             AS  OTH_MMS_NBYTE
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM  A
FULL OUTER JOIN ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_OFFNET_SUMM B
	ON A.ACCS_METH_VAL = B.ACCS_METH_VAL
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_SUMM;

--
--# Create temporary table for SUB_PROFILE --
--
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
	SELECT SBSCRPN_ID, SBSCRPN_START_DT, SBSCRPN_END_DT, ACCS_METH_VAL, ACCT_ID, MSISDN
	FROM (
	SELECT 
	     skey_sub_id           as SBSCRPN_ID,
	     cast(from_timestamp(start_date,'yyyy-MM-dd') as timestamp) as SBSCRPN_START_DT,
	     cast(from_timestamp(end_date,'yyyy-MM-dd') as timestamp)   as SBSCRPN_END_DT,
	     msisdn_encr           as ACCS_METH_VAL,
	     sub_id                as ACCT_ID,
	     cast(msisdn as bigint) as msisdn,
	     row_number () over (partition by skey_sub_id order by end_date desc) as rank_no
	FROM ${DB_BASE}.DWL_PRIMARY_MSISDN_LKP
	WHERE end_date >= date_add(cast('${DATE_DATE}' as timestamp),-30)
	) V
	WHERE V.rank_no = 1
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB;

-- ACCOUNT
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ACCT;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ACCT
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
select sbscrpn_id
      ,cust_numb
      ,subr_numb
      ,telp_type
      ,swon_dttm
      ,swof_dttm
from  DTPHTB.DWR_CCB_CS_SUBR_PCN 
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB_PROF;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB_PROF
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
	SELECT 
		 SB.*
		,ACC.TELP_TYPE
	FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB         AS SB
	INNER JOIN ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ACCT AS ACC 
		ON SB.SBSCRPN_ID = ACC.SBSCRPN_ID
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB_PROF;

--#VOL_CDR_INCM_MAPP: Map profile.
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT A.*,
   COALESCE(B.ACCT_ID, B.msisdn * -1)    AS PARTY_ID,
   COALESCE(B.ACCT_ID, B.msisdn * -1)    AS ACCT_ID,
   COALESCE(B.SBSCRPN_ID, B.msisdn * -1) AS SBSCRPN_ID,
   COALESCE(B.TELP_TYPE,'U')             AS TELP_TYPE
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_SUMM     AS A
LEFT JOIN ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_SB_PROF  AS B
	ON  A.ACCS_METH_VAL  = B.ACCS_METH_VAL
	AND A.CALL_START_DT >= B.SBSCRPN_START_DT
	AND A.CALL_START_DT <= B.SBSCRPN_END_DT
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP;
--#VOL_PROFILE_OFFER_TMP: Get Main pack for each SBSCRPN_ID
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_PROF_OFFER;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_PROF_OFFER
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT 
   A.SBSCRPN_ID,
   A.PACK_CODE,
   B.OFFER_ID,
   CAST(A.PACK_STRT_DTTM as timestamp) AS PACK_STRT_DTTM,
   CAST(COALESCE(A.PACK_END_DTTM,'9999-12-31 23:59:59') as timestamp) AS PACK_END_DTTM
FROM ${DB_BASE}.DWR_CCB_CS_SPKD_PCN AS A
LEFT JOIN ${DB_COMMON}.OFFER as B
	 ON A.PACK_CODE = B.PKG_CD
WHERE CAST(COALESCE(PACK_END_DTTM,'9999-12-31 23:59:59') as timestamp) >= date_add(cast('${DATE_DATE}' as timestamp),-30)
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_PROF_OFFER;

--#VOL_CDR_INCM_MAPP00 & VOL_CDR_INCM_MAPP2 : Merge usage and main pack profile
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP00;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP00
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT V.*
FROM (
SELECT 
	 A.*
	,B.OFFER_ID
	,ROW_NUMBER() OVER (PARTITION BY A.SBSCRPN_ID,A.ACCS_METH_VAL ORDER BY B.PACK_STRT_DTTM DESC) RANK_NO
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP       AS A
LEFT JOIN ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_PROF_OFFER AS B
	ON A.SBSCRPN_ID = B.SBSCRPN_ID
  AND A.CALL_START_DT >= B.PACK_STRT_DTTM
  AND A.CALL_START_DT <= B.PACK_END_DTTM
) V
WHERE V.rank_no = 1
);

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP00;
