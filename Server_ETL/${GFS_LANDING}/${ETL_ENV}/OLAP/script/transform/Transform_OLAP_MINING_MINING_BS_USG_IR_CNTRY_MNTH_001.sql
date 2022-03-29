-- ======================================================================================================================
-- Script Name    : Transform_OLAP_MINING_MINING_BS_USG_IR_CNTRY_MNTH_001.sql
-- Project        : 
-- Area           : Subscription
-- Source table   : ${DB_AGG_MN}.BS_CUST_MNTH
--                  ${DB_AGG}.FCT_IR_USG
--                  ${DB_AGG}.DIM_CALL_TYPE
--
-- Target table   : ${DB_AGG_MN}.BS_USG_IR_CNTRY_MNTH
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
      ,RMNG_CNTRY_CD
      ,RMNG_CNTRY_NM
      ,INCMNG_OUTGNG_IND
      ,CALL_TYPE_GRP
      ,NO_OF_EVENTS
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_ACTL_VOL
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
      ,IR.RMNG_CNTRY_CD
      ,IR.RMNG_CNTRY_NM
      ,IR.INCMNG_OUTGNG_IND
      ,DCT.CALL_TYPE_GRP
      ,SUM(IR.NO_OF_EVENTS) AS NO_OF_EVENTS
      ,SUM(IR.SUM_OF_ACTL_DUR) AS SUM_OF_ACTL_DUR
      ,SUM(IR.SUM_OF_ACTL_VOL) AS SUM_OF_ACTL_VOL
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

INNER JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
ON    IR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID

WHERE CUST.KEY_MNTH = ${MONTH_ID}
AND   IR.DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8
;

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_USG_IR_CNTRY_MNTH', ${MONTH_ID}, ${MONTH_ID});

