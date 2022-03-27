/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USSD_AUTO_BRRW_ERR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USSD_AUTO_BRRW_ERR
#  Team                 :  BI
#  Developer            :  Chutima K.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_USSD_AUTO_BRRW_ERR
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USSD_AUTO_BRRW_ERR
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
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------------
-- Subscriber does not opt-in for auto borrow service. 
----------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T01;
CREATE TABLE ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T01 AS
SELECT 
	       A.FILE_DATE
	      ,A.USER1
	      ,COALESCE(B.STATUS, A.STATUS) AS STATUS 
	      ,COALESCE(B.ERRCODE, A.ERRCODE) AS ERRCODE
	      ,COALESCE(B.ERRMSG, A.ERRMSG) AS ERRMSG
	      ,A.OTHER2
	FROM DTPVTO.DWO_USSD_ALL_TRANS  AS A
	LEFT JOIN DTPVTO.DWO_USSD_ALL_TRANS AS B
		ON A.OTHER2 = B.OTHER2
		AND B.FUNTION = '32' -- Service Auto borrow in case user not OP-IN
	WHERE A.FUNTION = '31'   -- UDDS Auto Borrow
	AND COALESCE(A.ERRMSG,'') LIKE '%22104%'  
	AND A.FILE_DATE = '${DATE_DATE}'
	AND COALESCE(B.STATUS, A.STATUS) = '-1' 
SEGMENTED BY HASH(OTHER2) ALL NODES KSAFE 1;

---------------------------------------------------
-- Subscriber does opt-in for auto borrow service.  
---------------------------------------------------
INSERT INTO ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T01
SELECT 
       FILE_DATE
      ,USER1
      ,STATUS
      ,ERRCODE 
      ,ERRMSG
      ,OTHER2
FROM DTPVTO.DWO_USSD_ALL_TRANS  AS A
WHERE A.FUNTION = '31'   -- UDDS Auto Borrow
AND COALESCE(A.ERRMSG,'') NOT LIKE '%22104%'  
AND A.FILE_DATE = '${DATE_DATE}'
AND A.STATUS = '-1' ;

---------------------------------------------------
--LBCS Auto Borrow Recurring Package
---------------------------------------------------
-- Fail
INSERT INTO ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T01
SELECT 
       A.FILE_DATE
      ,'Recurring' AS USER1 
      ,A.STATUS
      ,NULL AS ERRCODE 
      ,ERRMSG
      ,NULL AS OTHER2
FROM DTPVTO.DWO_MD_LCBS_AUTOBORROW_ERROR  AS A
WHERE A.FILE_DATE = '${DATE_DATE}';

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_ERR_T02;
CREATE TABLE ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_ERR_T02 AS
SELECT 
       A.FILE_DATE AS DAY_ID
      ,A.USER1 AS CHANNEL
      ,Substr(A.ERRMSG, 0 , Position(':' IN A.ERRMSG)) AS ERR_CODE
      ,Substr(A.ERRMSG, Position(':' IN A.ERRMSG) + 1) AS ERR_MSG
      ,COUNT(*) AS NTRNS
FROM ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_T01  AS A
GROUP BY 1,2,3,4
SEGMENTED BY HASH(CHANNEL,ERR_CODE) ALL NODES KSAFE 1;

/* DTPVTT.DAIL_USSD_AUTO_BRRW_ERR_USAGE */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
     DAY_ID 
      ,CHANNEL  
      ,ERR_CODE
      ,ERR_MSG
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
      ,ERR_CODE
      ,ERR_MSG
      ,NTRNS
      ,'${DATE_DATE} 00:00:00'::timestamp(0)      AS REC_START_DT
      ,'9999-12-31 23:59:59'::timestamp(0)        AS REC_END_DT
      ,'0'                                        AS REC_DELETED_FLAG
      ,'0'                                        AS CTL_ID
      ,'${PROCESS_NAME}'                          AS INS_PROC_NAME
      ,'0'									      AS INS_TXF_BATCHID
      ,NULL 									  AS UPD_PROC_NAME
      ,'0' 										  AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::date                       AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_USSD_AUTO_BRRW_ERR_T02
;
