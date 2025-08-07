/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USSD_AUTO_BRRW_002.sql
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
#  1.0     Varaporn L.            2025-06-12         Initial Version
#
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------------
-- R24 auto borrow service
----------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01_R24;
CREATE TABLE ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01_R24 AS
(
SELECT
         LOAN.ENTRY_DATE AS TIME_STAMP
        ,MAX(CASE WHEN MON.ELAPSECYCLES > 1 THEN 'Recurring' ELSE 'Other' END) AS USER1
        ,LOAN.PRI_IDENTITY AS SUBRNUMB
        ,'-' AS OTHER
        ,SUM(LOAN.INIT_LOAN_AMT)/10000 AS INIT_LOAN_AMT
FROM ${DB_ODS}.EXT_DWO_PHX_CBS_CDR_LOAN LOAN
LEFT JOIN ${DB_ODS}.EXT_DWO_PHX_CBS_CDR_MON MON
ON LOAN.PURCHASESEQUENCE = MON.PURCHASESEQUENCE
AND LOAN.FILE_DATE = MON.FILE_DATE
WHERE LOAN.OPER_TYPE = 'V'
AND MON.AUTOBORROWRENTALFLAG = '1'
AND LOAN.FILE_DATE = '${DATE_DATE}'
GROUP BY 1,3,4
);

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
      ,A.INIT_LOAN_AMT      AS AUTO_BRRW_RATE
      ,1 AS AUTO_BRRW_SCCS_FLAG
      ,1 AS PKG_FEE_SCCS_FLAG
      ,COUNT(*) AS NTRNS
FROM ${DB_STAGE}.USAGE_TRNS_USSD_AUTO_BRRW_T01_R24 AS A
LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP        AS MSISDN
   ON MSISDN.MSISDN_ENCR = A.SUBRNUMB
  AND A.TIME_STAMP BETWEEN MSISDN.START_DATE AND MSISDN.END_DATE
GROUP BY 1,2,3,4,5,6,7
SEGMENTED BY HASH(CHANNEL,USSD_CODE) ALL NODES KSAFE 1;

/* DTPVTT.DAIL_USSD_AUTO_BRRW_USAGE */
--TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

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
