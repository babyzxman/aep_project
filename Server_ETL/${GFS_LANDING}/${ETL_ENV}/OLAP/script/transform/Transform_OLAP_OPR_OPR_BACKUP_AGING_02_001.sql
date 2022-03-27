/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_BACKUP_AGING_02
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CS_CUST_AGING
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#               : ${G_MNTH} Month Of Source Data
#  SOURCE TABLE : ${DB_STAGE}.CAGIV004_AGING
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
-- OPR_BACKUP_AGING_01 Must Already Run
SELECT CASE WHEN COUNT(*) <> 1 THEN THROW_ERROR(' Not Found Data On ${DB_OPR}.BACKUP_AGING (MNTH_ID = ${G_MNTH}) Then Can Not Continue, Please Check Process OPR_BACKUP_AGING_01') END AS VALIDATE_DATA 
FROM (
SELECT DISTINCT MNTH_ID FROM ${DB_OPR}.BACKUP_AGING WHERE MNTH_ID = ${G_MNTH}
) AS VLD ;

CREATE LOCAL TEMPORARY TABLE VOL_BUSINESSDATE ON COMMIT PRESERVE ROWS AS
(
SELECT A.*, EXTRACT(YEAR FROM ADD_MONTHS(BUSINESSDATE,-1))*100 + EXTRACT(MONTH FROM ADD_MONTHS(BUSINESSDATE,-1)) AS PO_CREDIT_SCOR_KEY_MNTH
FROM (
SELECT 1 AS X_ID
,ADD_MONTHS(TO_DATE(MNTH_ID||01,'YYYYMMDD'),+1)-1 AS BUSINESSDATE
,MNTH_ID
FROM ${DB_OPR}.BACKUP_AGING
GROUP BY 1,2,3
) AS A
) SEGMENTED BY HASH(X_ID) ALL NODES;

--Execute on Feb-2017 then validate data on BILL_CYCLE_ID in DEC-2016 (C7)
--WARNING: COMPELTED WITH NO DATA, WAIT FOR THE DATA OF CYCLE 7 HAS COMPLETED FIRST.
SELECT CASE WHEN COUNT(*) <> 28 THEN THROW_ERROR('WARNING: COMPELTED WITH NO DATA, WAIT FOR THE DATA OF CYCLE 7 HAS COMPLETED FIRST') END AS VALIDATE_DATA 
FROM (
SELECT DISTINCT BILL_CYCLE_ID FROM ${DB_BASE}.DWR_CBS_AR_INVOICE
WHERE BILL_CYCLE_ID BETWEEN CAST(TO_CHAR((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM VOL_BUSINESSDATE WHERE X_ID = 1) , 'YYYYMM') || '01' AS INT)
AND CAST(TO_CHAR((SELECT ADD_MONTHS(BUSINESSDATE,-1) FROM VOL_BUSINESSDATE WHERE X_ID = 1) , 'YYYYMM') || '28' AS INT)
AND TRANS_TYPE IN ('BLL')
GROUP BY 1
) AS VLD;

