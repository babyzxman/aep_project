#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_IFRS15_SUBR_SWOF_D
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-08-15
# USAGE        : Export_IFRS15_SUBR_SWOF.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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

#-- Export data --#
ExpQry=`echo "
SELECT COALESCE(CAST(SUBR.CUST_NUMB AS VARCHAR(255)),'')
      ,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR.SUBR_NUMB) AS VARCHAR(255)),'')
      ,COALESCE(CAST(SUBR.SWOF_RESN_CODE AS VARCHAR(255)),'')
      ,COALESCE(TO_CHAR(SUBR.SWOF_DTTM,'YYYY-MM-DD'),'')
FROM  ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS SUBR
-- JOIN ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
JOIN ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
ON    SUBR.CUST_NUMB = SPKD.CUST_NUMB
AND   SUBR.SUBR_NUMB = SPKD.SUBR_NUMB
JOIN  ${TGTVDB}.MAPP_PACK AS MP
ON    '02'||TRIM(SPKD.PACK_CODE) = MP.OFFER_ID
WHERE SUBR.SWOF_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
AND   CAST(SUBR.SWOF_DTTM AS DATE) < COALESCE(CAST(SPKD.PACK_END_DTTM AS DATE), DATE'9999-12-31')
AND   SUBR.SWOF_DTTM > SPKD.PACK_STRT_DTTM
AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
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
