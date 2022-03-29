#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Nil USage
# AUTHOR           : Sunisa N.
# CREATED DATE     : 2015-11-18
#################################################################################################


#-- Get Variable Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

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

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/SETTLE_ADVANCE/                                  #
# Export File Name: NilUsage_<YYYYMM>_<XXX>.txt                                      #
# ================================================================================== #

FileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.tmp"
LogFileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.log"

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(DATE'${BUSINESSDATE}'+1,'YYYYMM')AS '' ;" -ef "${FileTemp}" -lf "${LogFileTemp}"

G_MNTH=`echo ${BUSINESSDATE}|awk -F'-' '{print $1$2}'`
CURR_MNTH=`cat ${FileTemp} | awk '{print $1}'`

rm -f ${FileTemp} ${LogFileTemp}

PATHNAME=`dirname ${EXPORT_FILE_NAME}`
EXPORT_FILE_NAME=${PATHNAME}/NilUsage_${CURR_MNTH}.txt
FullFileName=""

ExpQry="
SELECT COALESCE(TO_CHAR(ACCT_ID),'')  AS ACCT_CODE
      ,COALESCE(TO_CHAR(NULL),'')     AS SUBSCRIBER_NO
      ,COALESCE(TRIM(REPLACE(TO_CHAR(SRVC_AMT::DECIMAL(18,2),'FM9999999999999999990.90'),'.','')),'') AS SERVICE_AMOUNT
      ,COALESCE(TRIM(CAST('2' AS VARCHAR(255))),'')      AS ADJUSTMENT_TYPE
      ,COALESCE(TRIM(CAST('40011' AS VARCHAR(255))),'')  AS REASON_CATEGORY
      ,COALESCE(TRIM(CAST('010083' AS VARCHAR(255))),'') AS REASON_CODE
      ,COALESCE(TO_CHAR(INV_NUM),'')  AS INVOICE_NO
      ,COALESCE(TO_CHAR(NULL),'')     AS INVOICE_ITEM_ID
      ,COALESCE(TO_CHAR(NULL),'')     AS RECEIPT_NO
      ,COALESCE(TO_CHAR(NULL),'')     AS REMARKS
      ,COALESCE(TO_CHAR(NULL),'')     AS BANK_CODE
      ,COALESCE(TO_CHAR(SRVC_TYPE),'') AS SERVICE_TYPE
FROM ${TGTVDB}.NIL_USG_DETL
WHERE MNTH_ID = ${G_MNTH};
"
# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ======================================================== #
#####  Split file 5000 line per file #####
# ======================================================== #
typeset -Z3 FILE_SUFFIX=1
NUMBER_OF_LINES=5000

cd ${PATHNAME}
FILE_NAME=`basename ${EXPORT_FILE_NAME}.tmp`
FILE_PREFIX=$(echo ${FILE_NAME}|cut -d . -f1)
EXPORT_LOG_NAME=${PATHNAME}/${FILE_PREFIX}.log

rm -f ${EXPORT_LOG_NAME}
rm -f ${FILE_PREFIX}_*

  #---------------------------------
  # IF EXPORT 0 ROW ,SKIP STEP SPLIT
  #---------------------------------

if [ ${TOTAL_ROWS:-0} -eq 0 ]
then
  newfile=${PATHNAME}/${FILE_PREFIX}_${FILE_SUFFIX}.txt
  FullFileName="${PATHNAME}/${FILE_PREFIX}_${FILE_SUFFIX}.txt"

  mv ${EXPORT_FILE_NAME}.tmp ${FullFileName}

  fsize=`ls -l ${newfile}|awk '{print $5}'`
  echo "${FILE_PREFIX}_${FILE_SUFFIX}.txt ==> ${fsize:-0} bytes Unloaded 0 Records" > ${EXPORT_LOG_NAME}
  FullFileName="${FullFileName} ${EXPORT_LOG_NAME}"
  echo $FullFileName
  return 0
fi

  #---------------------------------
  # SPLIT FILE
  #---------------------------------
split -l ${NUMBER_OF_LINES} ${EXPORT_FILE_NAME}.tmp ${FILE_PREFIX}_

ls ${PATHNAME}/${FILE_PREFIX}_*|while read filename
do
  newfile=${PATHNAME}/${FILE_PREFIX}_${FILE_SUFFIX}.txt
  FullFileName="${FullFileName} ${newfile}"

  # Convert character set to UTF-8 # 
  iconv -f TIS-620 -t UTF-8 ${filename} > ${newfile}

  if [ $? -ne 0 ]
  then
    iecho "ERR: Convert file ${filename} to ${newfile} failed" | tee -a ${LOGFILE}
  else
    fsize=`ls -l ${newfile}|awk '{print $5}'`
    nrows=`wc -l ${newfile}|awk '{print $1}'`
    echo "${FILE_PREFIX}_${FILE_SUFFIX}.txt ==> ${fsize:-0} bytes Unloaded ${nrows:-0} Records" >> ${EXPORT_LOG_NAME}
     rm -f ${filename}
  fi

  let FILE_SUFFIX=FILE_SUFFIX+1

done

FullFileName="${FullFileName} ${EXPORT_LOG_NAME}"

rm -f ${EXPORT_FILE_NAME}.tmp 
