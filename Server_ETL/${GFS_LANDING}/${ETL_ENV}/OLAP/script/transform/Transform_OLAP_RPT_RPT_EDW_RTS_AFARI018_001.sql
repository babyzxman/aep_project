/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_EDW_RTS_AFARI018_001.sql
# Project               : Qlik Report (T4)
# Area                  : RPT 
# Process Name          : RPT_EDW_RTS_AFARI018
# Team                  : BI
# Developer             : Watcharin Ko.
# SA                    : Kosin Yodped
# Description           : 
# --------------------------------------------------------------------
# Source table          :  ${DB_AGG}.ACCT_CLASS
#                          ${DB_AGG}.BILL_TYPE
#                          ${DB_AGG}.SBSCRPN_CLASS
#                          ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE
#                          ${DB_AGG}.MNTH_BILL_HEDR
#                          ${DB_AGG}.MNTH_BILL_CHRG_DETL
#                          ${DB_AGG}.MNTH_BILL_RLOR
#                          ${DB_AGG}.MNTH_BILL_USAG
#                          ${DB_AGG}.MAPP_POCKET
#                          ${DB_AGG}.MAPP_PROD_RNG
#                          ${DB_AGG}.MAPP_BILL_PROD
#                          ${DB_AGG}.DIM_OFFER
#                          ${DB_AGG}.USAG_SEVE_TYPE
#                          ${DB_AGG}.DIM_CALL_TYPE
#                          ${DB_AGG}.DIM_PROD
# ---------------------------------------------------------------------
# Target Table          :  ${DB_TRG}.EDW_RTS_AFARI018_REVN_SUM_RPT
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          CYCLE_NO      =  ${CYCLE_NO}
#          MONTH_ID      =  ${MONTH_ID}
#          PREV_MONTH_ID =  ${PREV_MONTH_ID}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTR        =  ${DB_TRG}
#          DTPVTR        =  ${DB_RPT}
#          DTPVTC        =  ${DB_COMMON}
#          DTPVTB        =  ${DB_BASE}
#          DTPVTA_OPR    =  ${DB_OPR}
#          DTPVTA_MN     =  ${DB_MN}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Watcharin Ko.           2021-07-03         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

-- # Validate Data Source # --
SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.ODS_DEF_MAST_SRVC_TYPE Data is not ready.') ELSE 'Table DTPVTA.ODS_DEF_MAST_SRVC_TYPE Data is ready.' END
FROM ( SELECT * FROM DTPVTA.ODS_DEF_MAST_SRVC_TYPE LIMIT 1 ) LKP1 ;

SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.MAPP_BILL_PROD Data is not ready.') ELSE 'Table DTPVTA.MAPP_BILL_PROD Data is ready.' END
FROM ( SELECT * FROM DTPVTA.MAPP_BILL_PROD LIMIT 1 ) LKP2 ;

-- # Get Variables # --
SELECT Variables 
FROM (
SELECT 1 AS A,'BUSINESS_DATE = ${DATE_DATE}' AS Variables
UNION 
SELECT 2 AS A,'MNTH_ID = ${MONTH_ID}' AS Variables
UNION 
SELECT 3 AS A,'CYCLE_ID = ${CYCLE_NO}' AS Variables
) A 
ORDER BY 1 DESC;

SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.MNTH_BILL_HEDR Data is not ready.') ELSE 'Table DTPVTA.MNTH_BILL_HEDR Data is ready.' END
FROM ( 
SELECT *
FROM  DTPVTA.MNTH_BILL_HEDR AS A
WHERE A.INV_MNTH    = ${MONTH_ID}
AND   A.CO_TYPE_CD  = '20' --DTN
AND   A.BILL_CYC_ID = ${CYCLE_NO}
LIMIT 1 ) LKP3 ;

SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.MNTH_BILL_CHRG_DETL Data is not ready.') ELSE 'Table DTPVTA.MNTH_BILL_CHRG_DETL Data is ready.' END
FROM ( 
SELECT *
FROM  DTPVTA.MNTH_BILL_CHRG_DETL AS A
WHERE A.INV_MNTH    = ${MONTH_ID}
AND   A.CO_TYPE_CD  = '20' --DTN
AND   A.BILL_CYC_ID = ${CYCLE_NO}
LIMIT 1 ) LKP4 ;

SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.MNTH_BILL_RLOR Data is not ready.') ELSE 'Table DTPVTA.MNTH_BILL_RLOR Data is ready.' END
FROM ( 
SELECT *
FROM  DTPVTA.MNTH_BILL_RLOR AS A
WHERE A.INV_MNTH    = ${MONTH_ID}
AND   A.CO_TYPE_CD  = '20' --DTN
AND   A.BILL_CYC_ID = ${CYCLE_NO}
LIMIT 1 ) LKP5 ;

SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('Failure 9999 : Table DTPVTA.MNTH_BILL_USAG Data is not ready.') ELSE 'Table DTPVTA.MNTH_BILL_USAG Data is ready.' END
FROM ( 
SELECT *
FROM  DTPVTA.MNTH_BILL_USAG AS A
WHERE A.INV_MNTH    = ${MONTH_ID}
AND   A.CO_TYPE_CD  = '20' --DTN
AND   A.BILL_CYC_ID = ${CYCLE_NO}
LIMIT 1 ) LKP6 ;
