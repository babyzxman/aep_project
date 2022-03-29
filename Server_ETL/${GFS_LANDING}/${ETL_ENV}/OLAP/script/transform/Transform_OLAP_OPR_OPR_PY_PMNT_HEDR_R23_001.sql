/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_PY_PMNT_HEDR_R23_001
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table PY_PMNT_HEDR_R23
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTC.FINANCE_A_ADJUSTMENT_DAILY     
#  SOURCE TABLE : DTPVTO.DIM_CBS_ADJUSTMENT_REASONCODE   
#  SOURCE TABLE : DTPVTB.DWR_CCB_CS_CUST
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.PY_PMNT_HEDR_R23
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT     ** TO READ FROM T2 TABLE              **
#      ${DB_BASE}  =  DTPVTB     ** TO READ FROM T2 TABLE              **
#      ${DB_ODS}   =  DTPVTO     ** FROM ODS WORK DB                   **
#      ${DB_TMP}   =  DTPVTT     ** TO CREATE TEMP TABLE               **
#      ${DB_OPR}   =  DTPVTA_OPR ** TO INSERT LOG TABLE                **
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_AGG}   =  DTPVTA     **                                    **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Manthana T.        16-03-2021       Initial Version
#
########################################################################
***********************************************************************/

CREATE LOCAL TEMPORARY TABLE VOL_ADJUSTMENT_DAILY ON COMMIT PRESERVE ROWS AS (
SELECT 
		A.TRNS_ID AS REFN_NUMB
		,Cast(NULL AS VARCHAR(100)) AS REFN_PARM
		,Cast('02' AS VARCHAR(100)) AS BLPD_CODE
		,'PCN' AS BLPD_DESC
		,A.COMP_CD::INT AS COMP_CODE
		,A.ACCT_ID AS CUST_NUMB
		,DTPVTB.secureaccess('AlphaNumeric',A.MSISDN)   AS SUBR_NUMB
		,Cast(NULL AS VARCHAR(100)) AS RCPT_NUMB
		,Cast(NULL AS VARCHAR(100)) AS BANK_CODE
		,Cast(NULL AS VARCHAR(100)) AS BANK_REFN_NUMB
		,Cast(NULL AS VARCHAR(100)) AS DTAC_BANK_ACCT 
		,Cast(NULL AS VARCHAR(255)) AS TRNS_TYPE_CODE
		,ZeroIfNull(A.ADJ_AMT) AS TOTAL_AMNT
		,ZeroIfNull(A.ADJ_AMT) AS PAID_AMNT
		,A.CRTD_BY AS MANL_BY
		,A.ADJ_TMSTMP AS MANL_DTTM
		,A.VLDY_DYS_ADD AS DURN_AMNT 
		,B.DESCRIPTION AS REMK1
		,Cast(NULL AS VARCHAR(255)) AS SECR_LOCN_MANL
		,Cast(NULL AS VARCHAR(255)) AS SECR_BRNC_MANL
		,Cast(NULL AS NUMBER ) AS VCPK_CODE  
		,Cast(NULL AS VARCHAR(100)) AS VCPK_NAME_ENG
		,Cast(NULL AS DECIMAL(18,4)) AS VCPK_VCHR_PRCE
		,C.TITL
		,DTPVTB.secureaccess('Unicode',C.FRST_NAME)   AS FRST_NAME
		,DTPVTB.secureaccess('Unicode',C.LAST_NAME)   AS LAST_NAME 
		-- ,DATE '2021-03-15'  AS BUSINESS_DATE
FROM DTPVTC.FINANCE_A_ADJUSTMENT_DAILY AS A
LEFT JOIN DTPVTO.DIM_CBS_ADJUSTMENT_REASONCODE AS B
ON A.ADJ_RSN_CD = B.REASONCODE 
AND B.FILE_DATE =  DATE '${NEXT_DATE_DATE}' 
LEFT JOIN DTPVTB.DWR_CCB_CS_CUST AS C
ON A.ACCT_ID = C.CUST_NUMB
WHERE A.USG_SRVC_TYPE_CD = 3906
AND A.ADJ_RSN_CD BETWEEN 4000 AND 5999 
AND A.BUSINESS_DATE = DATE '${DATE_DATE}' 
); 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
		REFN_NUMB
		,REFN_PARM
		,BLPD_CODE
		,BLPD_DESC
		,COMP_CODE
		,CUST_NUMB
		,SUBR_NUMB
		,RCPT_NUMB
		,BANK_CODE
		,BANK_REFN_NUMB
		,DTAC_BANK_ACCT 
		,TRNS_TYPE_CODE
		,TOTAL_AMNT
		,PAID_AMNT
		,MANL_BY
		,MANL_DTTM
		,DURN_AMNT 
		,REMK1
		,SECR_LOCN_MANL
		,SECR_BRNC_MANL
		,VCPK_CODE  
		,VCPK_NAME_ENG
		,VCPK_VCHR_PRCE
		,CUST_NAME
		,BUSINESS_DATE
)
SELECT 
		REFN_NUMB
		,REFN_PARM
		,BLPD_CODE
		,BLPD_DESC
		,COMP_CODE
		,CUST_NUMB
		,SUBR_NUMB
		,RCPT_NUMB
		,BANK_CODE
		,BANK_REFN_NUMB
		,DTAC_BANK_ACCT 
		,TRNS_TYPE_CODE
		,TOTAL_AMNT
		,PAID_AMNT
		,MANL_BY
		,MANL_DTTM
		,DURN_AMNT 
		,REMK1
		,SECR_LOCN_MANL
		,SECR_BRNC_MANL
		,VCPK_CODE  
		,VCPK_NAME_ENG
		,VCPK_VCHR_PRCE
		,Coalesce(Trim(TITL),'')||' '||Coalesce(Trim(FRST_NAME),'')||' '||Coalesce(Trim(LAST_NAME),'') AS CUST_NAME
		,'${DATE_DATE}' AS BUSINESS_DATE
FROM VOL_ADJUSTMENT_DAILY
; 
 
