#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_IFRS15_CHNG_SBSCRPN_D
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-08-15
# USAGE        : Export_IFRS15_CHNG_SBSCRPN.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#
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

FileTempA=${OutboundLogPath}/Outbound_IFRS15_CHNG_SBSCRPN.tmp

SCRIPT=`echo "
-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.TMP_IFRS15_CHNG_SBSCRPN ;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

-- Main package plan
CREATE LOCAL TEMP TABLE VOL_MAIN_PKG ON COMMIT PRESERVE ROWS  AS  (
SELECT SPKD.SEQN
      ,SPKD.CUST_NUMB
      ,SPKD.SUBR_NUMB
      ,SPKD.PACK_CODE
      ,SPKD.PACK_STRT_DTTM
      ,SPKD.PACK_END_DTTM
      ,SPKD.PACK_TYPE
      ,CASE WHEN CUST.COMP_CODE = '20' THEN 'DTN'
            WHEN CUST.COMP_CODE = '10' THEN 'DTAC' END AS LEGAL_ENTITY
      ,MP.PACK_NM
      ,MP.FEE_RATE
      ,MP.FINC_PACK_TYPE
-- FROM ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
FROM ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
JOIN  ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
ON    SPKD.CUST_NUMB = CUST.CUST_NUMB
JOIN  ${TGTVDB}.MAPP_PACK AS MP
ON    '02'||TRIM(SPKD.PACK_CODE) = MP.OFFER_ID
WHERE SPKD.PACK_STRT_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
AND   COALESCE(SPKD.SWOF_DTTM,TIMESTAMP'9999-12-31 23:59:59') > SPKD.PACK_STRT_DTTM
AND   SPKD.PACK_TYPE = '10'      -- Main package
)  
; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- Block package
CREATE LOCAL TEMP TABLE VOL_BLOCK_PKG ON COMMIT PRESERVE ROWS  AS  (
SELECT SPKD.SEQN
      ,SPKD.CUST_NUMB
      ,SPKD.SUBR_NUMB
      ,SPKD.PACK_CODE
      ,SPKD.PACK_STRT_DTTM
      ,SPKD.PACK_END_DTTM
      ,SPKD.PACK_TYPE
      ,M.LEGAL_ENTITY
      ,MP.PACK_NM
      ,MP.FEE_RATE
      ,MP.FINC_PACK_TYPE
FROM  VOL_MAIN_PKG AS M
-- JOIN ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
JOIN ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
ON    M.CUST_NUMB = SPKD.CUST_NUMB
AND   M.SUBR_NUMB = SPKD.SUBR_NUMB
JOIN  ${TGTVDB}.MAPP_PACK AS MP
ON    '02'||TRIM(SPKD.PACK_CODE) = MP.OFFER_ID
WHERE SPKD.PACK_STRT_DTTM < '${BUSINESSDATE} 00:00:00'
AND   COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59') > '${BUSINESSDATE} 23:59:59'
AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
AND   MP.TEL_TYPE_NM = 'TEL'
AND   MP.FINC_PACK_TYPE = 'BK'   -- Device block package
)  
; 

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

CREATE TABLE ${STGDB}.TMP_IFRS15_CHNG_SBSCRPN AS (
SELECT M.* 
FROM  VOL_MAIN_PKG AS M
JOIN  VOL_BLOCK_PKG AS BK
ON    BK.CUST_NUMB = M.CUST_NUMB
AND   BK.SUBR_NUMB = M.SUBR_NUMB
UNION ALL
SELECT * FROM VOL_BLOCK_PKG
)  
;

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

#-- Export data --#
ExpQry=`echo "
SELECT COALESCE(CAST(TMP.CUST_NUMB AS VARCHAR(255)),'')
      ,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',TMP.SUBR_NUMB) AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.SEQN AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_CODE AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_NM AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_STRT_DTTM AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_END_DTTM AS VARCHAR(255)),'')
      ,COALESCE(TO_CHAR(TMP.FEE_RATE::DECIMAL(18,2)),'')
      ,COALESCE(CAST(TMP.LEGAL_ENTITY AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_TYPE AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.FINC_PACK_TYPE AS VARCHAR(255)),'')
FROM  ${STGDB}.TMP_IFRS15_CHNG_SBSCRPN AS TMP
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

##-- Generate SYNC file --##
SyncFileName=`echo ${FullFileName} | sed "s/TXT/SYNC/g"`

echo "${TOTAL_ROWS}|0" > ${SyncFileName}
if [ $? -ne 0 ]
then
  iecho "ERR: Generate SYNC file Fail" | tee -a ${LOGFILE}
  return 9
fi

FullFileName="${FullFileName} ${SyncFileName}"
