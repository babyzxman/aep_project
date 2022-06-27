-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMPGN_CONTACT_SMS_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : 
-- Target table   : DTPVTA.CMPGN_CONTACT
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
-- 10-12-2020   Maytavee J.            Create Version 1.0
--======================================================================================================================
 
---------------------------------------------
---------------- SMS ------------------------
---------------------------------------------
CREATE LOCAL TEMPORARY TABLE TMP_SMS 
  ON COMMIT PRESERVE ROWS AS
SELECT
	*
FROM
(  
      SELECT CAMPAIGNCODE 
            ,OFFERCODE 
            ,CONTACTSTATUS AS STATUS 
            ,COALESCE(REASONTEXT,'N/A') AS REASON
            ,MOBILENUMBER 
            ,UPDATEDATETIME 
            ,CONTACTDATE 
            ,'SMS' AS CMPGN_UPTD_BY
      FROM  ${DB_ODS}.DWO_SMSC_SMS_CONTACTSTATUS 
      WHERE FILE_DATE  = '${DATE_DATE}'::DATE 
      GROUP BY 1,2,3,4,5,6,7
      LIMIT 1 OVER(PARTITION BY CAMPAIGNCODE,OFFERCODE,MOBILENUMBER,CONTACTDATE ORDER BY UPDATEDATETIME DESC) 
) T
ORDER BY CAMPAIGNCODE
        ,OFFERCODE
        ,MOBILENUMBER
        ,CONTACTDATE
SEGMENTED BY hash(CAMPAIGNCODE,OFFERCODE,MOBILENUMBER,CONTACTDATE) ALL NODES KSAFE 1;

SELECT ANALYZE_STATISTICS('TMP_SMS');


UPDATE ${DB_TRG}.CMPGN_CONTACT TGT
SET    CMPGN_CONTACT_STAT = STATUS
      ,CMPGN_CONTACT_STAT_RSN = REASON
      ,CMPGN_CONTACT_UPTD_BY = CMPGN_UPTD_BY
      ,CMPGN_CONTACT_UPTD_DTTM = UPDATEDATETIME
      ,LAST_UPTD_DTTM = CURRENT_TIMESTAMP(6) 
      ,REC_START_DT = '${DATE_DATE} 00:00:00'::TIMESTAMP(0)
      ,UPD_PROC_NAME = 'CMPGN_CMPGN_CONTACT_SMS'
FROM  TMP_SMS TMP
WHERE TGT.CAMPAIGNCODE = TMP.CAMPAIGNCODE
AND   TGT.OFFERCODE = TMP.OFFERCODE 
AND   TGT.ACCS_METH_VAL = TMP.MOBILENUMBER
AND   TGT.CMPGN_CONTACT_DT_PPI = TMP.CONTACTDATE 
AND   TGT.CMPGN_CONTACT_UPTD_DTTM <= TMP.UPDATEDATETIME
AND   TGT.CMPGN_CONTACT_DT_PPI BETWEEN '${DATE_DATE}'::DATE - 7 AND '${DATE_DATE}'::DATE;
