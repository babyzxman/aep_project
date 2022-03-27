-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_CLSTR_MNTH_PACK_FEE_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTA.CLSTR_DAIL_PACK_FEE
-- Target table   : DTPVTA.CLSTR_MNTH_PACK_FEE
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
-- ======================================================================================================================

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_TRG}.CLSTR_MNTH_PACK_FEE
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
      ,ACCT_CLASS_CD
      ,CORP_GRP_CD
      ,SGMT_CD
      ,AOU_SEG
      ,RTR_ID
      ,DTR_ID
      ,CHNL
      ,SWTCH_ON_DT
      ,OFFER_ID
      ,PKGP_CD
      ,CORP_M2M
      ,ACTVN
      ,PORT_IN
      ,PP2PO
      ,DSCT_AMNT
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
SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS INTEGER) AS MNTH_ID
      ,COALESCE(PROVNC_CD,'-1') AS PROVNC_CD
      ,COALESCE(AMPHUR_CD,'-1') AS AMPHUR_CD
      ,COALESCE(TMBN_CD,'-1')   AS TMBN_CD
      ,COMP_CD
      ,ACCT_CLASS_CD
      ,CORP_GRP_CD
      ,SGMT_CD
      ,AOU_SEG
      ,RTR_ID
      ,DTR_ID
      ,CHNL
      ,SWTCH_ON_DT
      ,OFFER_ID
      ,PKGP_CD
      ,CORP_M2M
      ,SUM(ACTVN)   AS ACTVN
      ,SUM(PORT_IN) AS PORT_IN
      ,SUM(PP2PO)   AS PP2PO
      ,SUM(DSCT_AMNT) AS DSCT_AMNT
      ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(0))  AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${MONTH_LDATE}' AS DATE) AS BUSINESS_DATE
FROM  ${DB_AGG}.CLSTR_DAIL_PACK_FEE
WHERE DAY_ID = DATE '${MONTH_LDATE}'
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16;

