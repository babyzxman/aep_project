/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_BACKUP_AGING_01
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CS_CUST_AGING
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#               : ${G_MNTH} Month Of Source Data
#  SOURCE TABLE : ${DB_BASE}.DWR_CBS_ACCOUNT
#  --------------------------------------------------------------------
#  TARGET TABLE : ${DB_OPR}.CBS_ACCOUNT_AGING_${G_MNTH}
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
#  1.0       Nathawoot K.         09-02-2022      Initial Version
#
########################################################################*/

--## Drop table backup more than 2 months. ##--
DROP TABLE IF EXISTS ${DB_OPR}.CBS_AR_INVOICE_AGING_${PREV2_G_MNTH};
DROP TABLE IF EXISTS ${DB_OPR}.CBS_AR_INVOICE_DETAIL_EXTRNL_AGING_${PREV2_G_MNTH};
DROP TABLE IF EXISTS ${DB_OPR}.CBS_AR_CREDIT_BALANCE_AGING_${PREV2_G_MNTH};
DROP TABLE IF EXISTS ${DB_OPR}.CBS_ACCOUNT_AGING_${PREV2_G_MNTH};
DROP TABLE IF EXISTS ${DB_OPR}.CCB_CS_CUST_AGING_${PREV2_G_MNTH};
DROP TABLE IF EXISTS ${DB_OPR}.CCB_CS_DUAL_MAST_AGING_${PREV2_G_MNTH};




