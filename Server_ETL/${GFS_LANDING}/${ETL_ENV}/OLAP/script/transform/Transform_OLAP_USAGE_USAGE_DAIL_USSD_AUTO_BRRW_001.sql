/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USSD_AUTO_BRRW_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USSD_AUTO_BRRW
#  Team                 :  BI
#  Developer            :  Chutima K.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_USSD_AUTO_BRRW
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USSD_AUTO_BRRW
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Chutima K.            2021-02-08         Initial Version
#  2.0     Nantana S.            2025-08-02         Phoenix : Exclude migrated prepaid R24
#  ---------------------------------------------------------------------
########################################################################*/
----------------------------------------------------
-- Subscriber doesn not opt-in for auto borrow service.
----------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01;
CREATE TABLE ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01 AS
(
SELECT
         TIME_STAMP
        ,USER1
        ,SUBRNUMB
        ,STATUS
        ,OTHER
        ,OTHER2
        ,SYS_NM
 FROM  ${DB_ODS}.DWO_USSD_ALL_TRANS  AS A
 LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_SUB_IDEN AS SUB_IDEN ON A.SUBRNUMB=SUB_IDEN.IDENTITY_NUMBER 
 	AND SUB_IDEN.IDENTITY_TYPE ='1'
 	AND A.TIME_STAMP >= (SUB_IDEN.EFFECTIVE_DATE + INTERVAL '7' HOUR)
	AND A.TIME_STAMP <= (SUB_IDEN.EXPIRATION_DATE + INTERVAL '7' HOUR)
 WHERE A.FUNTION = '31'   -- UDDS Auto Borrow
  AND NOT (COALESCE(A.ERRMSG,'') LIKE '%22104%')
  AND A.FILE_DATE = '${DATE_DATE}'::DATE
  AND SUB_IDEN.SUBSCRIBER_ID  IS NULL -- Phoenix : exclude Migrated prepaid R24
) SEGMENTED BY HASH(OTHER2) ALL NODES KSAFE 1;

---------------------------------------------------
-- Subscriber does opt-in for auto borrow service.
---------------------------------------------------
INSERT INTO ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01
SELECT
       A.TIME_STAMP
      ,A.USER1
      ,A.SUBRNUMB
      ,COALESCE(B.STATUS, A.STATUS) AS STATUS
      ,A.OTHER
      ,A.OTHER2
      ,COALESCE(B.SYS_NM, A.SYS_NM) AS SYS_NM
FROM ${DB_ODS}.DWO_USSD_ALL_TRANS      AS A
LEFT JOIN ${DB_ODS}.DWO_USSD_ALL_TRANS AS B
   ON A.OTHER2 = B.OTHER2
  AND B.FUNTION = '32'   -- Service Auto borrow in case user not OP-IN
LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_SUB_IDEN AS SUB_IDEN ON A.SUBRNUMB=SUB_IDEN.IDENTITY_NUMBER 
 	AND SUB_IDEN.IDENTITY_TYPE ='1'
 	AND A.TIME_STAMP >= (SUB_IDEN.EFFECTIVE_DATE + INTERVAL '7' HOUR)
	AND A.TIME_STAMP <= (SUB_IDEN.EXPIRATION_DATE + INTERVAL '7' HOUR)
WHERE A.FUNTION = '31'   -- UDDS Auto Borrow
 AND COALESCE(A.ERRMSG,'') LIKE '%22104%'
 AND A.FILE_DATE = '${DATE_DATE}'::DATE
 AND SUB_IDEN.SUBSCRIBER_ID  IS NULL; -- Phoenix : exclude Migrated prepaid R24

---------------------------------------------------
--LBCS Auto Borrow Recurring Package
---------------------------------------------------
-- Success
INSERT INTO ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01
SELECT
       A.TIME_STAMP
      ,'Recurring' AS USER1
      ,A.SUBR_NUMB
      ,A.STATUS AS STATUS
      ,'-' AS OTHER
      ,NULL AS OTHER2
      ,A.BRRW_AMT AS SYS_NM
FROM ${DB_ODS}.DWO_MD_LCBS_AUTOBORROW  AS A
WHERE A.FILE_DATE = '${DATE_DATE}'::DATE;

-- Fail
INSERT INTO ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01
SELECT
       A.TIME_STAMP
      ,'Recurring' AS USER1
      ,A.SUBR_NUMB
      ,A.STATUS AS STATUS
      ,'-' AS OTHER
      ,NULL AS OTHER2
      ,A.BRRW_AMT AS SYS_NM
FROM ${DB_ODS}.DWO_MD_LCBS_AUTOBORROW_ERROR  AS A
WHERE A.FILE_DATE = '${DATE_DATE}'::DATE;

---------------------------------------------------
-- Summary ussd auto borrow transaction
---------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T02;

CREATE TABLE ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T02 AS
SELECT
       A.TIME_STAMP::DATE   AS DAY_ID
      ,A.USER1              AS CHANNEL
      ,A.OTHER              AS USSD_CODE
      ,MSISDN.SKEY_SUB_ID   AS SBSCRPN_ID
      ,CASE WHEN ZEROIFNULL(TO_NUMBER(A.SYS_NM)) > 0 THEN TO_NUMBER(A.SYS_NM) END AS AUTO_BRRW_RATE
      ,CASE WHEN ZEROIFNULL(TO_NUMBER(A.SYS_NM)) > 0 THEN 1 ELSE 0 END AS AUTO_BRRW_SCCS_FLAG
      ,CASE WHEN A.STATUS = '0' THEN 1 ELSE 0 END AS PKG_FEE_SCCS_FLAG
      ,COUNT(*) AS NTRNS
FROM ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01 AS A
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP        AS MSISDN
   ON MSISDN.MSISDN_ENCR = A.SUBRNUMB
  AND A.TIME_STAMP BETWEEN MSISDN.START_DATE AND MSISDN.END_DATE
GROUP BY 1,2,3,4,5,6,7
SEGMENTED BY HASH(CHANNEL,USSD_CODE) ALL NODES KSAFE 1;

/* DTPVTT.DAIL_USSD_AUTO_BRRW_USAGE */
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,CHANNEL
      ,USSD_CODE
      ,SBSCRPN_ID
      ,AUTO_BRRW_RATE
      ,AUTO_BRRW_SCCS_FLAG
      ,PKG_FEE_SCCS_FLAG
      ,NTRNS
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
)
SELECT
       DAY_ID
      ,CHANNEL
      ,USSD_CODE
      ,SBSCRPN_ID
      ,AUTO_BRRW_RATE
      ,AUTO_BRRW_SCCS_FLAG
      ,PKG_FEE_SCCS_FLAG
      ,NTRNS
      ,'${DATE_DATE} 00:00:00'::timestamp(0)      AS REC_START_DT
      ,'9999-12-31 23:59:59'::timestamp(0)        AS REC_END_DT
      ,'0'                                        AS REC_DELETED_FLAG
      ,'0'                                        AS CTL_ID
      ,'${PROCESS_NAME}'                          AS INS_PROC_NAME
      ,'0'                                        AS INS_TXF_BATCHID
      ,NULL                                       AS UPD_PROC_NAME
      ,'0'                                        AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::date                       AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T02;
