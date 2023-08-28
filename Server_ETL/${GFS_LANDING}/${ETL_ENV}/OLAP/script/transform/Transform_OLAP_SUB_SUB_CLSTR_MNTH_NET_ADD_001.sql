-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_CLSTR_MNTH_NET_ADD_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTA.CLSTR_DAIL_NET_ADD
-- Target table   : DTPVTA.CLSTR_MNTH_NET_ADD
--                
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 20-01-2021   Sunisa N.              Create Version 1.0
-- 01-07-2023   Kosin Y.               Add Column  - INACT_SUB_POST , REACT_POST , INACT_OUT_POST
-- ======================================================================================================================

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_TRG}.CLSTR_MNTH_NET_ADD
--WHERE  MNTH_ID = ${MONTH_ID};

-----------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       MNTH_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,COMP_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,CORP_GRP_CD
      ,SGMT_CD
      ,OFFER_ID
      ,AOU_SEG
      ,RTR_ID
      ,DTR_ID
      ,CHNL
      ,TOURIST_SIM_CODE
      ,CORP_M2M
      ,ACTVN
      ,PORT_IN
      ,PP2PO
      ,CLSE_CHURN
      ,FRC_CHURN
      ,PORT_OUT
      ,PO2PP
      ,ADJ_SALE
      ,ADJ_CHURN
      ,TRINET_PORT_IN
      ,TRINET_PORT_OUT
      ,INACT_SUB_PRE
      ,REACT_PRE
      ,INACT_OUT_PRE
	  ,INACT_SUB_POST
	  ,REACT_POST
	  ,INACT_OUT_POST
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
SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS INTEGER)
      ,COALESCE(PROVNC_CD,'-1') 
      ,COALESCE(AMPHUR_CD,'-1')
      ,COALESCE(TMBN_CD,'-1')
      ,COMP_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,CORP_GRP_CD
      ,SGMT_CD
      ,OFFER_ID
      ,AOU_SEG
      ,RTR_ID
      ,DTR_ID
      ,CHNL
      ,TOURIST_SIM_CODE
      ,CORP_M2M
      ,SUM(ACTVN)
      ,SUM(PORT_IN)
      ,SUM(PP2PO)
      ,SUM(CLSE_CHURN)
      ,SUM(FRC_CHURN)
      ,SUM(PORT_OUT)
      ,SUM(PO2PP)
      ,SUM(ADJ_SALE)
      ,SUM(ADJ_CHURN)
      ,SUM(TRINET_PORT_IN)
      ,SUM(TRINET_PORT_OUT)
      ,SUM(INACT_SUB_PRE)
      ,SUM(REACT_PRE)
      ,SUM(INACT_OUT_PRE)
	  ,SUM(INACT_SUB_POST)
	  ,SUM(REACT_POST)
	  ,SUM(INACT_OUT_POST)
      ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(0))  AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${MONTH_LDATE}' AS DATE) AS BUSINESS_DATE
FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD 
WHERE DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16;

