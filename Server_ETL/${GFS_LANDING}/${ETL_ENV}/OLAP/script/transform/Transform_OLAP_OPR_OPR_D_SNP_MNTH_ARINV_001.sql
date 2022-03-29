/***************************************************************************************
########################################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_D_SNP_MNTH_ARINV
#  Team            :  BI
#  -------------------------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SNP_MNTH_ARINV
#  -------------------------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DWO_CBS_AR_INVOICE   43,844,337	|  DTPVTB.DWR_CBS_AR_INVOICE  340,097,674
#  -------------------------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SNP_MNTH_ARINV
#  -------------------------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE           **
#      ${DB_BASE}  =  DTPVTB        ** TO READ FROM T2 TABLE           **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB                **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE            **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3          **
#      ${DB_OPR}   =  DTPVTA    	** TO DELETE/INSERT/UPDATE T3      **
#  -------------------------------------------------------------------------------------
#  -- USAGE        	 -- ${TGTVDB}    :     ${UTLDB}
#                    -- ${UTLDB}     :     PDIVRCBS
#					 -- ${TXVDB}     :     PDTVREDW
#					 -- ${STGDB}	 :     PDWRKEDW
#					 -- ${TGTVWDB}   :     PDUVMEDW
#                    -- ${TGTVDB}    :     PDUVROPS
#                    -- ${ODSVWDB}   :     PDOVRCBS
#					 -- ${TODSDB}    :     PDUVREDW
-----------------------------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  -------------------------------------------------------------------------------------
#  1.0       Ploykwan N.          23-09-2020       Initial Version
# 
########################################################################################
****************************************************************************************/

-- CREATE LOCAL TEMPORARY TABLE AGGING_DT ON COMMIT PRESERVE ROWS AS (
-- SELECT 1 AS X_ID
-- 	 ,DATE'${DATE_DATE}' AS BUSINESSDATE
-- );

-- SELECT TO_CHAR(INVOICE_DATE::DATE ,'YYYYMMDD') , COUNT(*)    FROM ${DB_ODS}.DWO_CBS_AR_INVOICE
-- WHERE BILL_CYCLE_ID = to_char((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM AGGING_DT WHERE X_ID = 1),'YYYYMM') || '21'
-- AND TRANS_TYPE = 'BLL'
-- GROUP BY 1;

-- SELECT TO_CHAR(INVOICE_DATE::DATE ,'YYYYMMDD') , COUNT(*)    FROM ${DB_ODS}.DWO_CBS_AR_INVOICE
-- WHERE BILL_CYCLE_ID = to_char((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM AGGING_DT WHERE X_ID = 1),'YYYYMM') || '22'
-- AND TRANS_TYPE = 'BLL'
-- GROUP BY 1;

-- SELECT TO_CHAR(INVOICE_DATE::DATE ,'YYYYMMDD') , COUNT(*)    FROM ${DB_ODS}.DWO_CBS_AR_INVOICE
-- WHERE BILL_CYCLE_ID = to_char((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM AGGING_DT WHERE X_ID = 1),'YYYYMM') || '23'
-- AND TRANS_TYPE = 'BLL'
-- GROUP BY 1;

-- SELECT TO_CHAR(INVOICE_DATE::DATE ,'YYYYMMDD') , COUNT(*)    FROM ${DB_ODS}.DWO_CBS_AR_INVOICE
-- WHERE BILL_CYCLE_ID = to_char((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM AGGING_DT WHERE X_ID = 1),'YYYYMM') || '24'
-- AND TRANS_TYPE = 'BLL'
-- GROUP BY 1;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
    CAST(TRIM(TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')) AS INT) AS MNTH_ID    ,
    AR_INV.COMP_CD                                            AS COMP_CD    ,
    AR_INV.TRANS_TYPE                                         AS TRANS_TYPE ,
    AR_INV.ACCT_ID                                            AS ACCT_ID    ,
    AR_INV.TAX_AMT                                            AS TAX_AMT    ,
    AR_INV.DUE_DATE                                           AS DUE_DATE   ,
    SUM(AR_INV.OPEN_AMT)                                      AS OPEN_AMT   ,
    '${DATE_DATE}'::DATE                                      AS BUSINESS_DATE
FROM
    ${DB_ODS}.DWO_CBS_AR_INVOICE AS AR_INV
WHERE
    TO_CHAR(AR_INV.INVOICE_DATE::DATE,'YYYYMM') || '' <= TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') || ''
    AND BILL_CYCLE_ID                                 <= CAST((TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') || '24') AS INT)
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6
;

-- SELECT CAST(TRIM(to_char((SELECT BUSINESSDATE FROM AGGING_DT WHERE X_ID = 1)::DATE ,'YYYYMM') || '') AS INT) AS MNTH_ID
-- 	,AR_INV.COMP_CD AS COMP_CD
-- 	,AR_INV.TRANS_TYPE AS TRANS_TYPE
-- 	,AR_INV.ACCT_ID AS ACCT_ID
-- 	,AR_INV.TAX_AMT AS TAX_AMT
--         ,AR_INV.DUE_DATE AS DUE_DATE
--         ,SUM(AR_INV.OPEN_AMT) AS OPEN_AMT
-- FROM ${DB_ODS}.DWO_CBS_AR_INVOICE AS AR_INV
-- WHERE to_char(AR_INV.INVOICE_DATE::DATE,'yyyymm') || '' <= to_char((SELECT BUSINESSDATE FROM AGGING_DT WHERE X_ID = 1)::DATE,'YYYYMM') || ''  
-- AND BILL_CYCLE_ID <= CAST((to_char((SELECT BUSINESSDATE FROM AGGING_DT WHERE X_ID = 1)::DATE,'YYYYMM') || '24') AS INT)
-- GROUP BY 1,2,3,4,5,6 ;
