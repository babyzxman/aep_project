#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_ADV_PKG_CHURN_DTN_M
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-12-22
# USAGE        : Export_ADV_PKG_CHURN_DTN.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2021-01-12  : Chompoonut C   Migrateion to Vertica
#----------------------------------------------------------------------------------------------------
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FileTempA=${OutboundLogPath}/Outbound_ADV_PKG_CHURN_DTN.tmp

SCRIPT=`echo "
-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.TMP_ADV_PKG_CHURN_DTN ;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

-- Forced churn subscriber subscribed advance package
CREATE LOCAL TEMP TABLE TEMP_PO_SUBR_CHURN_ADV ON COMMIT PRESERVE ROWS  AS  (
SELECT *
FROM ( 
      SELECT DSP.ACCT_ID
            ,DSP.MSISDN
            ,DSP.SBSCRPN_ID
            ,DSP.SWOF_DT
            ,DSP.SWOF_RSN_ANLS_NM
            ,SAP.ACCT_CLASS_NM
            ,SAP.COMP_CD
            ,DIM.PKG_CD
            ,DIM.PKG_START_DT
            ,DIM.PKG_END_DT
            ,MPP.PACK_NM
            ,MPP.FEE_RATE
            ,MPP.ADV_MNTH
            ,ROW_NUMBER() OVER(PARTITION BY DSP.SBSCRPN_ID ORDER BY DIM.PKG_START_DT DESC) AS ROW_NUMB
      FROM  ${TODSDB}.DIM_SBSCRPN_POP AS DSP
      INNER JOIN ${TODSDB}.SNP_ACCOUNT_POP AS SAP
      ON    DSP.ACCT_ID = SAP.ACCT_ID
      AND   SAP.COMP_CD = '20'          -- DTN
      INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS DIM
      ON    DSP.SBSCRPN_ID = DIM.SBSCRPN_ID
      INNER JOIN ${TGTVDB}.MAPP_PACK_PROD AS MPP
      ON    DIM.PKG_CD = MPP.PACK_CD
      AND   MPP.ADV_MNTH > 0
      WHERE DSP.SWOF_RSN_ANLS_NM = 'Forced Churn'
      AND   DSP.SWOF_DT BETWEEN (to_CHAR(DATE '${BUSINESSDATE}', 'YYYY-MM')||'-26 00:00:00')::TIMESTAMP(0)
                        AND (TO_CHAR(ADD_MONTHS(DATE'${BUSINESSDATE}',1)::DATE,'YYYY-MM')||'-25 23:59:59')::TIMESTAMP(0)
      AND   SAP.DAY_ID = (TO_CHAR(ADD_MONTHS(DATE'${BUSINESSDATE}',1)::DATE,'YYYY-MM')||'-25')::TIMESTAMP(0)
      -- QUALIFY ROW_NUMBER() OVER(PARTITION BY DSP.SBSCRPN_ID ORDER BY DIM.PKG_START_DT DESC) = 1
      ) T
WHERE T.ROW_NUMB=1
)  
; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- First bill period of customers that have outstanding balance after subscribe advance package
CREATE LOCAL TEMP TABLE VOL_FIRST_BILL ON COMMIT PRESERVE ROWS  AS  (
-- SELECT BS.ACCT_ID
SELECT BS.INV_ACCT_ID AS ACCT_ID
      -- ,MIN((BS.BILL_YR_NUM*100)+BS.BILL_MNTH_NUM) AS FIRST_BILL_PERD
      ,MIN(INV_MNTH) AS FIRST_BILL_PERD
      -- ,SUM(BS.BILL_STMT_OUTSTND_BAL_AMT) AS TOTL_OUTSTND_BAL_AMT
      ,SUM(BS.OUTSTND_BAL_AMT) AS TOTL_OUTSTND_BAL_AMT
FROM  TEMP_PO_SUBR_CHURN_ADV AS VOL
--INNER JOIN ${TXVDB}.BILL_STMT AS BS
INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS BS
-- ON    VOL.ACCT_ID = BS.ACCT_ID
ON    VOL.ACCT_ID = BS.INV_ACCT_ID
-- AND   CAST(VOL.PKG_START_DT AS DATE) <= BS.BILL_PRD_END_DT
AND   CAST(VOL.PKG_START_DT AS DATE) <= BS.INV_END_DATE
GROUP BY 1
-- HAVING TOTL_OUTSTND_BAL_AMT > 0
HAVING SUM(BS.OUTSTND_BAL_AMT) > 0
)  
; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 
CREATE TABLE ${STGDB}.TMP_ADV_PKG_CHURN_DTN AS (
SELECT TO_CHAR(CHURN.SWOF_DT,'YYYYMM')||'' AS CHURN_MNTH_ID
      ,CHURN.ACCT_ID
      ,CHURN.MSISDN
      ,CHURN.ACCT_CLASS_NM
      ,CHURN.PKG_CD
      ,CHURN.PACK_NM
      ,CHURN.PKG_START_DT
      ,CHURN.PKG_END_DT
      ,CHURN.FEE_RATE
      ,CHURN.ADV_MNTH
      ,BILL.FIRST_BILL_PERD
      -- ,to_char(cast(to_char(BILL.FIRST_BILL_PERD::DATE,'YYYYMMDD')::date+INTERVAL '1' MONTH as date),'YYYYMM')||'' AS FIRST_INV_MNTH
      ,TO_CHAR(CAST(BILL.FIRST_BILL_PERD || '01' AS DATE)+INTERVAL '1' MONTH ,'YYYYMM') AS FIRST_INV_MNTH
FROM  TEMP_PO_SUBR_CHURN_ADV AS CHURN
INNER JOIN VOL_FIRST_BILL AS BILL
ON    CHURN.ACCT_ID = BILL.ACCT_ID
)  
;

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

SELECT 'CURRPERD' AS '', TO_CHAR('${BUSINESSDATE}'::DATE+1,'YYYYMM')||'' AS '' ;
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

CurrPerd=`grep CURRPERD ${FileTempA} | awk '{print $2}'`
FullFileName=`echo ${FullFileName} | sed "s/CURRPERD/${CurrPerd}/g"`
OutFileName=`basename ${FullFileName}`

#-- Export data --#
ExpQry=`echo "
SELECT COALESCE(CAST(CHURN_MNTH_ID AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(ACCT_ID AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(ACCT_CLASS_NM AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(PKG_CD AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(PACK_NM AS VARCHAR(255)),'') || '|' ||
       COALESCE(TO_CHAR(PKG_START_DT,'DD/MM/YYYY'),'') || '|' ||
       COALESCE(TO_CHAR(PKG_END_DT,'DD/MM/YYYY'),'') || '|' ||
       COALESCE(TO_CHAR(FEE_RATE::DECIMAL(18,2)),'') || '|' ||
       COALESCE(CAST(ADV_MNTH AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(FIRST_BILL_PERD AS VARCHAR(255)),'') || '|' ||
       COALESCE(CAST(FIRST_INV_MNTH AS VARCHAR(255)),'') || '|'
FROM  ${STGDB}.TMP_ADV_PKG_CHURN_DTN
;"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi
