-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_DAIL_CMPGN_TRNS_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTA.BILL_STMT_HEDR
--                  DTPVTA.SBSCRPN_LOGIC
--                  DTPVTA.CMP_CMPGN_CONTACT
--                  DTPVTA.CMP_CMPGN_RESP
--                  DTPVTA.CMP_CMPGN_OFFER
--                  DTPVTA.CMP_CMPGN_INFO
--                  DTPVTA.PROD_SBSCRPN_HIST
--                  DTPVTA.OFFER_MGRT_HIST
--                  DTPVTB.DWR_CCB_CS_SPKD_PCN
--                  DTPVTB.DWR_CCB_CS_PKGP_PCN
-- Target table   : DTPVTA.DAIL_CMPGN_TRNS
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
-- 10-11-2020   Sunis N.               Create Version 1.0
-- 19-08-2021   Kanokwan R.            Modify Column AVG3_REVN_AMNT,AVG3_TAX_AMNT,REVN_AMNT,TAX_AMNT

--======================================================================================================================


CREATE LOCAL TEMPORARY TABLE TMP_BILL_HEDR ON COMMIT PRESERVE ROWS AS
SELECT (STMT.BILLING_AMNT - STMT.FBB_AMNT - STMT.DFC_AMNT) AS AVG3_REVN_AMNT
	  ,(STMT.SLED_TAX_AMNT - STMT.FBB_TAX_AMNT - STMT.DFC_TAX_AMNT) AS AVG3_TAX_AMNT
	  ,(STMT.BILLING_AMNT - STMT.FBB_AMNT - STMT.DFC_AMNT) AS REVN_AMNT
	  ,(STMT.SLED_TAX_AMNT - STMT.FBB_TAX_AMNT - STMT.DFC_TAX_AMNT) AS TAX_AMNT

FROM  ${DB_AGG}.BILL_STMT_HEDR_TEST AS STMT

WHERE STMT.BILL_MNTH BETWEEN TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE,-4), 'YYYYMM')::INT AND TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')::INT
AND   STMT.BILL_END_DATE < '${DATE_DATE}'::DATE
;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO DTPVTA.DAIL_CMPGN_TRNS_TEST
(
       CONTACT_ID
      ,RESP_ID
      ,ACCT_ID
      ,SUBR_ID
      ,CURR_SBSCRPN_ID
      ,MSISDN
      ,ACCT_TYPE_NM
      ,CONTACT_DTTM
      ,RESP_DTTM
      ,OFFER_CHNL
      ,CMPGN_CD
      ,CMPGN_CELL_NM
      ,CMPGN_OFFER_CD
      ,CMPGN_TYPE
      ,CTRL_FLG
      ,RESP_STTS_CD
      ,RESP_STTS
      ,AGENT_CD
      ,RTR_CD
      ,USERCODE
      ,SALEAGENTCODE
      ,FULFIL_STAT_CD
      ,UPSLL_PACK_STRT_DTTM
      ,UPSLL_PACK_END_DTTM
      ,CURR_OFFER_ID
      ,PACK_GRP_CD
      ,PACK_GRP_NM
      ,CNCL_FLG
      ,REVN_AMNT
      ,TAX_AMNT
      ,AVG3_REVN_AMNT
      ,AVG3_TAX_AMNT
      ,DOM_REVN_AMNT
      ,DOM_AVG3_REVN_AMNT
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
SELECT NULL AS CONTACT_ID
      ,NULL AS RESP_ID
      ,NULL AS ACCT_ID
      ,NULL AS SUBR_ID
      ,NULL AS CURR_SBSCRPN_ID
      ,NULL AS MSISDN
      ,NULL AS ACCT_TYPE_NM
      ,NULL AS CONTACT_DTTM
      ,NULL AS RESP_DTTM
      ,NULL AS OFFER_CHNL
      ,NULL AS CMPGN_CD
      ,NULL AS CMPGN_CELL_NM
      ,NULL AS CMPGN_OFFER_CD
      ,NULL AS CMPGN_TYPE
      ,NULL AS CTRL_FLG
      ,NULL AS RESP_STTS_CD
      ,NULL AS RESP_STTS
      ,NULL AS AGENT_CD
      ,NULL AS RTR_CD
      ,NULL AS USERCODE
      ,NULL AS SALEAGENTCODE
      ,NULL AS FULFIL_STAT_CD
      ,NULL AS UPSLL_PACK_STRT_DTTM
      ,NULL AS UPSLL_PACK_END_DTTM
      ,NULL AS CURR_OFFER_ID
      ,NULL AS PACK_GRP_CD
      ,NULL AS PACK_GRP_NM
      ,NULL AS CNCL_FLG
      ,REVN_AMNT AS REVN_AMNT
      ,TAX_AMNT AS TAX_AMNT
      ,AVG3_REVN_AMNT AS AVG3_REVN_AMNT
      ,AVG3_TAX_AMNT AS AVG3_TAX_AMNT
      ,NULL AS DOM_REVN_AMNT
      ,NULL AS DOM_AVG3_REVN_AMNT
      ,'${DATE_DATE} 00:00:00':: TIMESTAMP(0) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,'${PROCESS_NAME}' AS INS_PROC_NAME
      ,${EXECUTION_ID} AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM  TMP_BILL_HEDR;

