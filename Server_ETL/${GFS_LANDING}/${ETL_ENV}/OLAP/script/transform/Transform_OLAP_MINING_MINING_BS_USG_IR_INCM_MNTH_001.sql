-- ======================================================================================================================
-- Script Name    : Transform_OLAP_MINING_MINING_BS_USG_IR_INCM_MNTH_001.sql
-- Project        : 
-- Area           : Subscription
-- Source table   : ${DB_AGG_MN}.BS_CUST_MNTH
--                  ${DB_AGG}.FCT_IR_USG
--                  ${DB_AGG}.DIM_CALL_TYPE
--
-- Target table   : ${DB_AGG_MN}.BS_USG_IR_INCM_MNTH
-- 
-- Author         : Paradee L.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 
--======================================================================================================================

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      ROOT_SBSCRPN_ID
      ,CURR_SBSCRPN_ID
      ,KEY_MNTH
      ,FULL_MNTH_FLG
      ,IR_INCM_VC_CNT
      ,IR_INCM_MMS_CNT
      ,IR_INCM_SMS_CNT
      ,IR_INCM_VC_ACTL_DUR
      ,IR_INCM_VC_MOU
      ,START_DATE
      ,END_DATE
      ,RECORD_DELETED_FLAG
      ,CTL_ID
      ,PROCESS_ID
      ,UPDATE_PROCESS_NAME
      ,UPDATE_PROCESS_ID
      ,START_TS
      ,END_TS
      ,BUSINESS_DATE
)
SELECT CUST.ROOT_SBSCRPN_ID
      ,CUST.CURR_SBSCRPN_ID
      ,CUST.KEY_MNTH
      ,CUST.FULL_MNTH_FLG
      ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN ZEROIFNULL(IR.NO_OF_EVENTS) ELSE 0 END) AS IR_INCM_VC_CNT
      ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' THEN ZEROIFNULL(IR.NO_OF_EVENTS) ELSE 0 END) AS IR_INCM_MMS_CNT
      ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' THEN ZEROIFNULL(IR.NO_OF_EVENTS) ELSE 0 END) AS IR_INCM_SMS_CNT
      ,CAST(SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN (COALESCE(IR.SUM_OF_ACTL_DUR, 0)) ELSE 0 END) AS DECIMAL(18,4)) AS IR_INCM_VC_ACTL_DUR
      ,CAST(SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN (COALESCE(IR.SUM_OF_MOU, 0)) ELSE 0 END) AS DECIMAL(18,4)) AS IR_INCM_VC_MOU
      ,'${DATE_DATE}' AS START_DATE
      ,'9999-12-31' AS END_DATE
      ,0 AS RECORD_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS PROCESS_ID
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID
      ,NULL AS START_TS
      ,NULL AS END_TS
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_AGG_MN}.BS_CUST_MNTH AS CUST
INNER JOIN ${DB_AGG}.FCT_IR_USG AS IR
ON    CUST.ROOT_SBSCRPN_ID = IR.SUBR_ID
AND   IR.DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
AND   IR.INCMNG_OUTGNG_IND = 'Incoming'

INNER JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
ON    IR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
AND   DCT.CALL_NATION = 'Roaming'

WHERE CUST.KEY_MNTH = ${MONTH_ID}
GROUP BY 1,2,3,4
;

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_USG_IR_INCM_MNTH', ${MONTH_ID}, ${MONTH_ID});

