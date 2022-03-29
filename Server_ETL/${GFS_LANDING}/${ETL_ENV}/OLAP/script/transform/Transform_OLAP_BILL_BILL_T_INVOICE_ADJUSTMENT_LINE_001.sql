-- ======================================================================================================================
-- Script Name    : Transform_OLAP_BILL_T_INVOICE_ADJUSTMENT_LINE_001.sql
-- Project        : OLAP - BILLING
-- Area           : BILLING
-- Source table   : ${DB_ODS}.DWO_CBS_AR_LOG_TRX_DETAIL
--                : ${DB_BASE}.DEF_EDW_INVOICE
--                : ${DB_BASE}.DWR_CBS_AR_LOG_TRX
--
-- Target table   : ${DB_COMMON}.BILL_T_INVOICE_ADJUSTMENT_LINE
--
-- Author         : Paradee L.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/10/2020 : Create Version 1.0
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_INVOICE_ADJUSTMENT_LINE
ON COMMIT PRESERVE ROWS
AS
SELECT CASE WHEN EDW_INV.INV_ID IS NOT NULL THEN EDW_INV.INV_ID
            ELSE ARLT.COMP_CD||'_'||TRIM(CAST(CAST(ARLT.TRANS_ID AS INT) AS VARCHAR(30))) END AS INV_ID
      ,ARLT_DTL.INVOICE_DETAIL_ID AS INV_LN_NUM
      ,ARLT_DTL.INVOICE_SERVICE_TYPE AS USG_SRVC_TYPE_CD
      ,ARLT_DTL.TRX_AMT/10000.0000 AS INV_LN_CHRG_AMT
      ,ARLT_DTL.TAX_AMT/10000.0000 AS INV_LN_CHRG_TAX_AMT
      ,ARLT_DTL.COMP_CD
FROM  ${DB_ODS}.DWO_CBS_AR_LOG_TRX_DETAIL AS ARLT_DTL

LEFT  JOIN ${DB_BASE}.DWR_CBS_AR_LOG_TRX AS ARLT
ON    ARLT_DTL.LOG_ID = ARLT.LOG_ID
AND   ARLT_DTL.COMP_CD = ARLT.COMP_CD

LEFT  JOIN ${DB_BASE}.DEF_EDW_INVOICE AS EDW_INV
ON    ARLT.INVOICE_NO = EDW_INV.INV_ID

WHERE ARLT_DTL.FILE_DATE = '${NEXT_DATE_DATE}'::DATE
AND   ARLT_DTL.TRANS_TYPE = 'DIV'    -- Debit note before invoice
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      INV_ID
      ,INV_LN_NUM
      ,USG_SRVC_TYPE_CD
      ,INV_LN_CHRG_AMT
      ,INV_LN_CHRG_TAX_AMT
      ,COMP_CD
      ,BUSINESS_DATE
)
SELECT INV_ID
      ,INV_LN_NUM
      ,USG_SRVC_TYPE_CD
      ,INV_LN_CHRG_AMT
      ,INV_LN_CHRG_TAX_AMT
      ,COMP_CD
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  TMP_INVOICE_ADJUSTMENT_LINE
;
