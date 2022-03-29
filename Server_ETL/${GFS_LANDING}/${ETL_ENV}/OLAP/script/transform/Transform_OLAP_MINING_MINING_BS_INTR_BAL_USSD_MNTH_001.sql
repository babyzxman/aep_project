-- ======================================================================================================================
-- Script Name    : Transform_OLAP_MINING_MINING_BS_INTR_BAL_USSD_MNTH_001.sql
-- Project        :
-- Area           : Mining
-- Source table   :  
-- Target table   : DTPVTA.BS_INTR_BAL_USSD_MNTH
--                
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
-- VARIABLE {DB_AGG_MN}  -> DTPVTA_MN
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 22-02-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

CREATE LOCAL TEMPORARY TABLE V_BS_INTR_BAL_USSD_MNTH
 ON COMMIT PRESERVE ROWS AS
SELECT 
	   _twmVC0.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	  ,_twmVC0.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	  ,_twmVC0.KEY_MNTH AS KEY_MNTH
	  ,_twmVC0.FULL_MNTH_FLG AS FULL_MNTH_FLG
	  ,COUNT(_twmVC1.MSISDN) AS CHK_BAL_USSD_CNT
FROM  ${DB_AGG_MN}.BS_CUST_MNTH AS _twmVC0
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS _twmVC2
ON    _twmVC0.ROOT_SBSCRPN_ID = _twmVC2.SUBR_ID
INNER JOIN 
(     --OBSOLETED
      --SELECT
      -- 	  MSISDN
      --	 ,PREF
      --	 ,DATE_TIME
      --FROM 
      --( 
      --SELECT 
      --	   _twmVC0.MSISDN AS MSISDN
      --	  ,_twmVC0.PREF AS PREF
      --	  ,CAST(MIN(_twmVC0.DATE_TIME) AS TIMESTAMP(6)) AS DATE_TIME
      --FROM  PDUVREDW.ODS_USSD_BH_TRNS_USSD_CDR AS _twmVC0
      --WHERE (_twmVC0.DATE_TIME BETWEEN 
      --(SELECT 
      --	 _twmVC0.PERIOD_START_DTTM AS PERIOD_START_DTTM
      --FROM PDUVRMN.V_CNF_PROCESS_BS_MNTH AS _twmVC0
      --WHERE _twmVC0.PROCESS_NAME = 'P_SE_BS_INTR_BAL_USSD_MNTH_M') AND 
      --(SELECT 
      --	 _twmVC0.PERIOD_END_DTTM AS PERIOD_END_DTTM
      --FROM PDUVRMN.V_CNF_PROCESS_BS_MNTH AS _twmVC0
      --WHERE _twmVC0.PROCESS_NAME = 'P_SE_BS_INTR_BAL_USSD_MNTH_M')) 
      --AND _twmVC0.SRVC_NM IN ('101*', '101*9#')
      --GROUP BY 1, 2
      --) AS _twm_T1
      --UNION ALL

      SELECT 
      	     TRIM(_twmVC0.SUBRNUMB) AS MSISDN
      	    ,CAST(0 AS VARCHAR(50)) AS PREF
      	    ,_twmVC0.TIME_STAMP AS DATE_TIME
      FROM  ${DB_ODS}.DWO_USSD_ALL_TRANS AS _twmVC0 --${DB_AGG}.ODS_CDR_USSD_ALL_TRANS AS _twmVC0 
      WHERE _twmVC0.TIME_STAMP BETWEEN CAST('${MONTH_FDATE} 00:00:00' AS TIMESTAMP) AND CAST('${MONTH_LDATE} 23:59:59' AS TIMESTAMP)
      AND   _twmVC0.FILE_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
      AND   TRIM(_twmVC0.OTHER) IN ('*121#', '*121*9#')
      AND   _twmVC0.STATUS = '0'
) AS _twmVC1
ON    _twmVC2.MSISDN = _twmVC1.MSISDN
AND   _twmVC1.DATE_TIME BETWEEN _twmVC2.SBSCRPN_START_DT AND _twmVC2.SBSCRPN_END_DT
WHERE _twmVC0.KEY_MNTH = ${MONTH_ID}
AND   _twmVC2.SBSCRPN_START_DT <= CAST('${MONTH_LDATE} 23:59:59' AS TIMESTAMP)
AND   _twmVC2.SBSCRPN_END_DT   >= CAST('${MONTH_FDATE} 00:00:00' AS TIMESTAMP) 
GROUP BY 1, 2, 3, 4;


-----------------------------------------------------------
-- INSERT TO TARGET TABLE 
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       ROOT_SBSCRPN_ID
      ,CURR_SBSCRPN_ID
      ,KEY_MNTH
      ,FULL_MNTH_FLG
      ,CHK_BAL_USSD_CNT
      ,START_DATE
      ,END_DATE
      ,RECORD_DELETED_FLAG
      ,CTL_ID
      --,PROCESS_NAME
      ,PROCESS_ID
      ,UPDATE_PROCESS_NAME
      ,UPDATE_PROCESS_ID
      ,START_TS
      ,END_TS
      ,BUSINESS_DATE
)
SELECT
       ROOT_SBSCRPN_ID
      ,CURR_SBSCRPN_ID
      ,KEY_MNTH
      ,FULL_MNTH_FLG
      ,CHK_BAL_USSD_CNT
      ,CAST('${MONTH_LDATE}' AS DATE) AS START_DATE
      ,CAST('9999-12-31' AS DATE) AS END_DATE
      ,'0' AS RECORD_DELETED_FLAG
      ,NULL  AS CTL_ID
      --,NULL  AS PROCESS_NAME
      ,NULL AS PROCESS_ID
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID
      ,CAST('${MONTH_LDATE} 00:00:00' AS TIMESTAMP(0)) AS START_TS
      ,'9999-12-31 23:59:59' AS END_TS
      ,CAST('${MONTH_LDATE}' AS DATE) AS BUSINESS_DATE
FROM  V_BS_INTR_BAL_USSD_MNTH ;

