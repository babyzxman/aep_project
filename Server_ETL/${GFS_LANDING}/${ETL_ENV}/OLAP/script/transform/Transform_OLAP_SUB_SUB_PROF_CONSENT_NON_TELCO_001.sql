-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_PROF_CONSENT_NON_TELCO_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTB.DWR_CCB_CS_CNST_SVGP
--                : DTPVTB.DWR_CCB_CS_CNST_NTEL
--                : DTPVTO.DIM_CCB_CS_CNSG_MAST
-- Target table   : DTPVTA.PROF_CONSENT_NON_TELCO_DTL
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
-- 28-12-2020   Sunisa N.              Create Version 1.0
-- 09-03-2022   Sunisa N.              Change join condition for get SBSCRPN_ID ,SUBR_ID
-- 31-10-2022   Kanokwan R.            Add column CNST_VRSN_TYPE
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_CNST_NON_TELCO
 ON COMMIT PRESERVE ROWS AS
SELECT
       SVGP.SEQN
      ,SVGP.CNST_SEQN
      ,NTEL.CUST_NUMB
      ,NTEL.SUBR_NUMB
      ,SVGP.SBSCRPN_ID
      ,SL.SUBR_ID
      ,NTEL.CNST_VRSN
	  ,NTEL.CNST_VRSN_TYPE
      ,SVGP.CNST_CHNL
      ,SVGP.SVGP_CODE
      ,MAST.SVGP_DESC
      ,SVGP.STRT_DTTM
      ,CASE WHEN NTEL.END_DTTM IS NULL THEN SVGP.END_DTTM ELSE NTEL.END_DTTM END AS END_DTTM
      ,SVGP.CRTD_DTTM
      ,SVGP.CRTD_BY
      ,SVGP.LAST_CHNG_DTTM
      ,SVGP.LAST_CHNG_BY
FROM  ${DB_BASE}.DWR_CCB_CS_CNST_SVGP AS SVGP
INNER JOIN ${DB_BASE}.DWR_CCB_CS_CNST_NTEL AS NTEL
ON    SVGP.CNST_SEQN = NTEL.SEQN
/*
AND   SVGP.CUST_NUMB = NTEL.CUST_NUMB
AND   SVGP.SUBR_NUMB = NTEL.SUBR_NUMB
*/
AND   SVGP.SBSCRPN_ID = NTEL.SBSCRPN_ID
LEFT  JOIN ${DB_ODS}.DIM_CCB_CS_CNSG_MAST AS MAST
ON    SVGP.SVGP_CODE = MAST.SVGP_CODE
AND   MAST.FILE_DATE = '${DATE_DATE}'::DATE
LEFT  JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
/*ON    SVGP.CUST_NUMB = SL.ACCT_ID
AND   SVGP.SUBR_NUMB = SL.MSISDN
AND   SVGP.STRT_DTTM BETWEEN  SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT  
*/
ON    SVGP.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
WHERE (SVGP.BUSINESS_DATE = '${DATE_DATE}'::DATE 
    OR NTEL.BUSINESS_DATE = '${DATE_DATE}'::DATE)
SEGMENTED BY HASH (SEQN,CNST_SEQN,SBSCRPN_ID) ALL NODES;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SEQN
      ,CNST_SEQN
      ,SBSCRPN_ID
      ,SUBR_ID
      ,ACCT_ID
      ,MSISDN
	  ,CNST_VRSN_TYPE	  
      ,CNST_VRSN
      ,CNST_CHNL
      ,CNST_SVGP_CODE
      ,CNST_SVGP_DESC
      ,CNST_STRT_DTTM
      ,CNST_END_DTTM
      ,CRTD_DTTM
      ,CRTD_BY
      ,LAST_CHNG_DTTM
      ,LAST_CHNG_BY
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
       CNST.SEQN
      ,CNST.CNST_SEQN
      ,CNST.SBSCRPN_ID
      ,CNST.SUBR_ID
      ,CNST.CUST_NUMB
      ,CNST.SUBR_NUMB
	  ,CNST.CNST_VRSN_TYPE
      ,CNST.CNST_VRSN	  
      ,CNST.CNST_CHNL
      ,CNST.SVGP_CODE
      ,CNST.SVGP_DESC
      ,CNST.STRT_DTTM
      ,CNST.END_DTTM
      ,CNST.CRTD_DTTM
      ,CNST.CRTD_BY
      ,CNST.LAST_CHNG_DTTM
      ,CNST.LAST_CHNG_BY
      ,COALESCE(TGT.REC_START_DT,'${DATE_DATE} 00:00:00'::TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,COALESCE(TGT.INS_PROC_NAME,'${PROCESS_NAME}') AS INS_PROC_NAME
      ,COALESCE(TGT.INS_TXF_BATCHID,${EXECUTION_ID}) AS INS_TXF_BATCHID
      ,CASE WHEN TGT.SEQN IS NOT NULL THEN '${PROCESS_NAME}' END AS UPD_PROC_NAME
      ,CASE WHEN TGT.SEQN IS NOT NULL THEN ${EXECUTION_ID} END AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  TMP_CNST_NON_TELCO AS CNST
LEFT  JOIN ${DB_AGG}.PROF_CONSENT_NON_TELCO_DTL AS TGT
ON    CNST.SEQN = TGT.SEQN
AND   CNST.CNST_SEQN = TGT.CNST_SEQN
AND   CNST.SBSCRPN_ID = TGT.SBSCRPN_ID
;

---------------------------------------------------------------------------------------------------------
-- DELETE BEFORE INSERT
---------------------------------------------------------------------------------------------------------
DELETE FROM ${DB_AGG}.PROF_CONSENT_NON_TELCO_DTL  
WHERE EXISTS ( SELECT 1 
               FROM  ${DB_STAGE}.${RTG_TABLE_NAME} SRC
               WHERE ${DB_AGG}.PROF_CONSENT_NON_TELCO_DTL.SEQN = SRC.SEQN 
               AND   ${DB_AGG}.PROF_CONSENT_NON_TELCO_DTL.CNST_SEQN = SRC.CNST_SEQN
               AND   COALESCE(${DB_AGG}.PROF_CONSENT_NON_TELCO_DTL.SBSCRPN_ID,-99) = COALESCE(SRC.SBSCRPN_ID,-99)) ;

