/* #######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_ODS_RECN_GW_RC_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_ODS_RECN_GW_RC
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Transaction Payment
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for load semantic table
#  Target Table  :  DTPVTC.ODS_RECN_GW_RC
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.       2021-02-08         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

CREATE LOCAL TEMPORARY TABLE TMP_RC_00_ORGR ON COMMIT PRESERVE ROWS AS
(
SELECT 
	DATE '${DATE_DATE}' AS  AS_OF_DT 
   --,ROW_NUMBER() OVER (PARTITION BY RECN_RC ORDER BY ACT.START_DATE) AS SEQ
   ,CAST(NULL AS  VARCHAR(50)) AS BANK_CODE
   ,CAST(NULL AS  VARCHAR(50))||'-'||TO_CHAR((DATE '${DATE_DATE}'), 'YYYYMMDD')||'-'||TRIM(FNAD.MSISDN)||'#'||CAST(NULL AS CHAR(5))||'#'||TRIM(TO_CHAR((((IFNULL(FNAD.ADJ_AMT, 0)*100)::INT)),'000000')) AS RECN_RC
   ,CAST(NULL AS CHAR(5)) AS PMNT_CANL 
   ,CAST(NULL AS VARCHAR(12)) AS BANK_REFN_NUMB    
   ,CAST(NULL AS TIMESTAMP(0)) AS APRV_DTTM
   ,RSN.description AS REMK1 
   ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS CRTD_DTTM
   ,IFNULL(FNAD.ADJ_AMT, 0) AS PAID_AMNT   
   ,FNAD.ADJ_TMSTMP AS PMPT_DTTM
   ,FNAD.MSISDN AS SUBR_NUMB
   ,FNAD.TRNS_ID AS REFN_NUMB
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY FNAD 
-- LEFT JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP DPML
-- 	ON FNAD.MSISDN = DPML.MSISDN_ENCR
-- 	AND FNAD.PRMRY_ACCT_ID = DPML.SUB_ID  
-- 	AND DATE '${DATE_DATE}' BETWEEN DPML.START_DATE AND IFNULL(DPML.END_DATE , Cast('9999-12-31 23:59:59' AS TIMESTAMP))
LEFT JOIN ${DB_ODS}.DIM_CBS_ADJUSTMENT_REASONCODE RSN
    ON FNAD.ADJ_RSN_CD = RSN.REASONCODE 
	AND RSN.FILE_DATE = DATE '${NEXT_DATE_DATE}'
WHERE FNAD.BUSINESS_DATE  = DATE '${DATE_DATE}'
AND FNAD.USG_SRVC_TYPE_CD ='3906'
)
SEGMENTED BY hash(SUBR_NUMB) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TMP_RC_ORGR ON COMMIT PRESERVE ROWS AS
(
SELECT 
	AS_OF_DT 
   ,ROW_NUMBER() OVER (PARTITION BY RECN_RC ORDER BY CRTD_DTTM) AS SEQ
   ,BANK_CODE
   ,RECN_RC
   ,PMNT_CANL 
   ,BANK_REFN_NUMB    
   ,APRV_DTTM
   ,REMK1 
   ,CRTD_DTTM
   ,PAID_AMNT   
   ,PMPT_DTTM
   ,SUBR_NUMB
   ,REFN_NUMB
FROM TMP_RC_00_ORGR 
)
SEGMENTED BY hash(SUBR_NUMB) ALL NODES;

--INSERT INTO DTPVTC.ODS_RECN_GW_RC
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	AS_OF_DT
	,SEQ
	,RECN_RC
	,PMNT_CANL
	,SUBR_NUMB
	,REFN_NUMB
	,BANK_CODE
	,BANK_REFN_NUMB
	,APRV_DTTM
	,CRTD_DTTM
	,PAID_AMNT
	,PMPT_DTTM
	,REMK1
    ,BUSINESS_DATE
)
SELECT  
    AS_OF_DT
    ,SEQ
    ,RECN_RC
    ,PMNT_CANL
    ,SUBR_NUMB
    ,REFN_NUMB
    ,BANK_CODE
    ,BANK_REFN_NUMB
    ,APRV_DTTM
    ,CRTD_DTTM
    ,PAID_AMNT
    ,PMPT_DTTM
    ,REMK1
    ,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM TMP_RC_ORGR;
