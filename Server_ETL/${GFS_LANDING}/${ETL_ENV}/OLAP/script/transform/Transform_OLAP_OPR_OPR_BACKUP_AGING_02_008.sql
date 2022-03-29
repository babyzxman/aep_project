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
#  SOURCE TABLE : ${DB_BASE}.DWR_CBS_AR_INVOICE_DETAIL_EXTRNL
#  --------------------------------------------------------------------
#  TARGET TABLE : ${DB_OPR}.CBS_AR_INVOICE_DETAIL_EXTRNL_AGING_${G_MNTH}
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
#  1.0       Kosin Y	           2022-01-24      Initial Version
#
########################################################################*/

DELETE FROM ${DB_OPR}.CBS_AR_INVOICE_DETAIL_EXTRNL_AGING_${G_MNTH}
WHERE BACKUP_MNTH_ID = EXTRACT(YEAR FROM DATE'${DATE_DATE}')*100 + EXTRACT(MONTH FROM DATE'${DATE_DATE}')
AND LAST_C7_FLAG='Y';

INSERT INTO ${DB_OPR}.CBS_AR_INVOICE_DETAIL_EXTRNL_AGING_${G_MNTH}
SELECT 
   EXTRACT(YEAR FROM DATE'${DATE_DATE}')*100 + EXTRACT(MONTH FROM DATE'${DATE_DATE}') AS BACKUP_MNTH_ID
  ,'Y' AS LAST_C7_FLAG
  ,A.*
FROM ${DB_BASE}.DWR_CBS_AR_INVOICE_DETAIL_EXTRNL A;

