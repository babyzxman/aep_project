/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_BACKUP_AGING_01
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CS_CUST_AGING
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#               : ${MONTH_ID} Month Of Source Data
#  SOURCE TABLE : ${DB_BASE}.DWR_CBS_AR_INVOICE
#  --------------------------------------------------------------------
#  TARGET TABLE : 
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_TMP}      =  DTPVTT
#      ${DB_BASE}     =  DTPVTB
#      ${DB_OPR}      =  DTPVTA_OPR
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_AGG}      =  DTPVTA
#      ${DB_MN}       =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin KO.         15-03-2021      Initial Version
#
########################################################################*/

--------------------------------------------------------
------ Validate Transaction Befor Running --------------
--------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE AGGING_DT ON COMMIT PRESERVE ROWS AS
(
SELECT 1 AS X_ID
     ,DATE'${DATE_DATE}' AS BUSINESSDATE
) SEGMENTED BY HASH(X_ID) ALL NODES;

-- Validate data on BILL_CYCLE_ID (1-6 cycle)
SELECT CASE WHEN COUNT(*) <> 24 THEN THROW_ERROR('Bill Cycle 6 Not Complete') END AS VALIDATE_DATA 
FROM (
SELECT DISTINCT BILL_CYCLE_ID FROM ${DB_BASE}.DWR_CBS_AR_INVOICE
WHERE BILL_CYCLE_ID BETWEEN (TO_CHAR((SELECT ADD_MONTHS(BUSINESSDATE,-1) AS BUSINESSDATE FROM AGGING_DT WHERE X_ID = 1),'YYYYMM')||'01') ::INT
                        AND (TO_CHAR((SELECT ADD_MONTHS(BUSINESSDATE,-1) AS BUSINESSDATE FROM AGGING_DT WHERE X_ID = 1),'YYYYMM')||'24') ::INT
AND TRANS_TYPE IN ('BLL')
GROUP BY 1
) AS THROW ;

--------------------------------------------------------
------ Check data PO Credit Score         --------------
--------------------------------------------------------

    SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('${DB_MN}.PO_CREDIT_SCOR No Data') END AS VALIDATE_DATA 
    FROM ${DB_MN}.PO_CREDIT_SCOR
    WHERE KEY_MNTH = EXTRACT(YEAR FROM ADD_MONTHS(DATE'${DATE_DATE}',-1))*100 + EXTRACT(MONTH FROM ADD_MONTHS(DATE'${DATE_DATE}',-1));

