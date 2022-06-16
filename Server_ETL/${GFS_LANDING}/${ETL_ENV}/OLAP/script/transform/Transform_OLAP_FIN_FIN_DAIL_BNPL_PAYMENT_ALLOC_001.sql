-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_DAIL_BNPL_PAYMENT_ALLOC_001.sql
-- Project        :
-- Area           : Finance
-- Source table   : 
-- Target table   : DTPVTA.DAIL_BNPL_PAYMENT_ALLOC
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
-- 29/08/2020   Sunisa N.              Create Version 1.0
--====================================================================================================================== 

DROP TABLE IF EXISTS TEMP_BNPL_PAYMENT;
CREATE LOCAL TEMPORARY TABLE TEMP_BNPL_PAYMENT ON COMMIT PRESERVE ROWS AS (

SELECT     
       ALLC.ALLC_DTTM 
      ,ALLC.PMT_ID 
      ,ALLC.INV_ID 
      ,ALLC.HOST_INV_NUM 
      ,ALLC.RCPT_HOST_NUM 
      ,ALLC.PMT_REFN_LN_ID 
      ,ALLC.USG_SRVC_TYPE_CD 
      ,ALLC.STAT_TYPE_CD 
      ,ALLC.STAT_TYPE_DESC 
      ,ALLC.ALLC_AMT 
      ,ALLC.ALLC_TAX_AMT 
      ,PMT.PMT_CLASS_DESC
      ,PMT.PMT_REFN_LOG_ID
      ,PMT.PMT_TYPE_CD --AR_LOG_TRX.TRANS_TYPE 
      ,PMT.PMT_DTTM    --AR_LOG_TRX.TRANS_DATE
      ,PMT.PSTNG_DTTM  --AR_LOG_TRX.ENTRY_DATE
FROM  ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DETAIL_DAILY AS ALLC
LEFT  JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS PMT 
ON    ALLC.PMT_ID = PMT.PMT_ID
WHERE ALLC.USG_SRVC_TYPE_CD = 1826
AND   ALLC.ALLC_DTTM::DATE = DATE '${DATE_DATE}'
)SEGMENTED BY hash(PMT_REFN_LOG_ID) ALL NODES;

DROP TABLE IF EXISTS TEMP_BNPL_CNCL;
CREATE LOCAL TEMPORARY TABLE TEMP_BNPL_CNCL ON COMMIT PRESERVE ROWS AS (
SELECT
      CASE WHEN (INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1)) > 0
              THEN SUBSTR(REPLACE(CNCL.EXT_ATTR,'}',','), INSTR(REPLACE(CNCL.EXT_ATTR,'}',','),CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1) + 22,
                              INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), ',', INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),
                              1, 1), 1) - INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1) - 23)
      END PAYMENT_RECEIPT_NO
      ,CNCL.COMP_CD
      ,CNCL.RECEIPT_NO
      ,CNCL.DOCUMENT_TYPE
      ,CNCL.SRC_TRANS_DEPT_ID
      ,CNCL.SRC_TRANS_DATE
FROM  TEMP_BNPL_PAYMENT ALLC 
INNER JOIN ${DB_BASE}.DWR_CBS_AR_CUST_PRINT_SRC CNCL
ON    ALLC.RCPT_HOST_NUM  = CASE WHEN (INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1)) > 0
                                     THEN SUBSTR(REPLACE(CNCL.EXT_ATTR,'}',','), INSTR(REPLACE(CNCL.EXT_ATTR,'}',','),CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1) + 22,
                                          INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), ',', INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),
                                          1, 1), 1) - INSTR(REPLACE(CNCL.EXT_ATTR,'}',','), CHR(34) || 'PAYMENT_RECEIPT_NO' || CHR(34),1, 1) - 23)
                                END
AND   CNCL.TRANS_TYPE IN ('PMR','PBP')
AND   CNCL.PRINT_TYPE_ID = 1
WHERE ALLC.STAT_TYPE_CD = 'R' /*Reversal*/
GROUP BY 1,2,3,4,5,6
)SEGMENTED BY hash(PAYMENT_RECEIPT_NO) ALL NODES;

-----------------------------------------------------------
-- DELETE DATA BEFORE INSERT TO TARGET -
-----------------------------------------------------------
--SELECT DROP_PARTITIONS('${DB_AGG}.DAIL_BNPL_PAYMENT_ALLOC','${DATE_DATE}','${DATE_DATE}','true');
--SELECT PARTITION_TABLE('${DB_AGG}.DAIL_BNPL_PAYMENT_ALLOC');

-----------------------------------------------------------
-- INSERT DATA --
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(   
       ALLC_DTTM
      ,PMT_ID
      ,INV_ID
      ,PMT_DTTM
      ,PMT_TRANS_TYPE
      ,HOST_INV_NUM
      ,RCPT_HOST_NUM
      ,CNCL_DOC_NUM
      ,PMT_REFN_LN_ID
      ,USG_SRVC_TYPE_CD
      ,STAT_TYPE_CD
      ,STAT_TYPE_DESC
      ,ALLC_AMT
      ,ALLC_TAX_AMT
      ,BUSINESS_DATE
)
SELECT     
       ALLC.ALLC_DTTM 
      ,ALLC.PMT_ID 
      ,ALLC.INV_ID 
      ,ALLC.PMT_DTTM  
      ,ALLC.PMT_TYPE_CD
      ,ALLC.HOST_INV_NUM 
      ,ALLC.RCPT_HOST_NUM 
      ,CNCL.RECEIPT_NO AS CNCL_DOC_NUM 
      ,ALLC.PMT_REFN_LN_ID 
      ,ALLC.USG_SRVC_TYPE_CD 
      ,ALLC.STAT_TYPE_CD 
      ,ALLC.STAT_TYPE_DESC 
      ,ALLC.ALLC_AMT 
      ,ALLC.ALLC_TAX_AMT 
      ,DATE '${DATE_DATE}'
	    
FROM  TEMP_BNPL_PAYMENT AS ALLC
LEFT  JOIN TEMP_BNPL_CNCL AS CNCL
ON    ALLC.RCPT_HOST_NUM = CNCL.PAYMENT_RECEIPT_NO
;

