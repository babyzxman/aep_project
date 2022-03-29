#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_IFRS15_UPD_BLOCK_DT_D
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-08-15
# USAGE        : Export_IFRS15_UPD_BLOCK_DT.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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

ExpQry=`echo "
SELECT COALESCE(CAST(SPKD.CUST_NUMB AS VARCHAR(255)),'')
      ,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SPKD.SUBR_NUMB) AS VARCHAR(255)),'')
      ,COALESCE(CAST(SPKD.SEQN AS VARCHAR(255)),'')
      ,COALESCE(CAST(SPKD.PACK_CODE AS VARCHAR(255)),'')
      ,COALESCE(CAST(MP.PACK_NM AS VARCHAR(255)),'')
      ,COALESCE(CAST(SPKD.PACK_STRT_DTTM AS VARCHAR(255)),'')
      ,COALESCE(CAST(SPKD.PACK_END_DTTM AS VARCHAR(255)),'')
      ,COALESCE(TO_CHAR(MP.FEE_RATE::DECIMAL(18,2)),'')
      ,COALESCE(CAST(CASE WHEN CUST.COMP_CODE = '20' THEN 'DTN' 
                          WHEN CUST.COMP_CODE = '10' THEN 'DTAC' END AS VARCHAR(255)),'')
      ,COALESCE(CAST(SPKD.PACK_TYPE AS VARCHAR(255)),'')
      ,COALESCE(CAST(MP.FINC_PACK_TYPE AS VARCHAR(255)),'')
-- FROM ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
FROM ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
JOIN  ${TGTVDB}.MAPP_PACK AS MP
ON    '02'||TRIM(SPKD.PACK_CODE) = MP.OFFER_ID
JOIN  ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
ON    SPKD.CUST_NUMB = CUST.CUST_NUMB
WHERE SPKD.PACK_END_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
AND   COALESCE(SPKD.SWOF_DTTM,TIMESTAMP'9999-12-31 23:59:59') > '${BUSINESSDATE} 23:59:59'
AND   MP.TEL_TYPE_NM = 'TEL'
AND   MP.FINC_PACK_TYPE = 'BK'   -- Device block package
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
