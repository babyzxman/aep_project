#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Deliverables: Weekly process (period 7 days and send file in every Monday), 1 zip file (no need to separate in region)
# AUTHOR           : Nattapong P.
# CREATED DATE     : 2016-03-01
##################################################################################################
# CHANGED REVISION
##################################################################################################

#-- Get Varible Parameter --#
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

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# ================================================================================== #
# Export Path Name: /DEV/EDW/OUTPUT/NPS/YYYYMMDD                                     #
# Export File Name: NPSChurnProfile_${YYYYMMDD}.txt.gz                               #
# ================================================================================== #


# ExpQryLOG1="SELECT TO_CHAR('${BUSINESS_DATE_W2}','YYYYMMDD') FROM DBC.TABLES WHERE DATABASENAME='DBC' AND TABLENAME='TABLES';"
ExpQryLOG1="SELECT TO_CHAR('${BUSINESS_DATE_W2}'::date,'YYYYMMDD');"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQryLOG1}" -ef "${LOG_FILE_EXPORT}.date" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

FullPathName=${PathName}`cat ${LOG_FILE_EXPORT}.date`/
FILE_NAME=NPSChurnProfile_`cat ${LOG_FILE_EXPORT}.date`.txt
EXPORT_FILE_NAME=${FullPathName}${FILE_NAME}
FullFileName=${EXPORT_FILE_NAME}

mkdir ${FullPathName}  > /dev/null  2>&1

ExpQry="
 SELECT CAST(COALESCE (DTPVTB.SECUREACCESS('AlphaNumeric',POP.MSISDN), '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (POP.SWOF_LOCN, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (POP.SWOF_LOCN_TYPE, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (POP.SWOF_RSN_NM, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (POP.SWOF_RSN_TYPE_NM, '') AS VARCHAR(255)) ||'|'||
        COALESCE(TO_CHAR(POP.SWOF_DT,'YYYY-MM-DD'),'') ||'|'||
        CAST(COALESCE (ACC_POP.ACCT_CLASS_CD, '') AS VARCHAR(255))
 FROM ${TODSDB}.SNP_SBSCRPN_POP AS POP 
 JOIN ${TODSDB}.SNP_ACCOUNT_POP AS ACC_POP
   ON POP.ACCT_ID = ACC_POP.ACCT_ID
  AND POP.DAY_ID =ACC_POP.DAY_ID
 
 WHERE POP.SWOF_DT BETWEEN DATE '${BUSINESS_DATE_W1}'-1 AND DATE '${BUSINESS_DATE_W2}'-1
   AND POP.DAY_ID = DATE '${BUSINESS_DATE_W2}'-1
   AND POP.SBSCRPN_CLASS_CD = 'N'
   AND POP.SBSCRPN_STAT_CD IN ('O','C');
	 
 SELECT CAST(COALESCE (DTPVTB.SECUREACCESS('AlphaNumeric',PRP.MSISDN), '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (PRP.SWOF_LOCN, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (PRP.SWOF_LOCN_TYPE, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (PRP.SWOF_RSN_NM, '') AS VARCHAR(255)) ||'|'||
        CAST(COALESCE (PRP.SWOF_RSN_TYPE_NM, '') AS VARCHAR(255)) ||'|'||
        COALESCE(TO_CHAR(PRP.SWOF_DT,'YYYY-MM-DD'),'') ||'|'||
        CAST(COALESCE (ACC_PRP.ACCT_CLASS_CD, '') AS VARCHAR(255))
 FROM ${TODSDB}.SNP_SBSCRPN_PRP AS PRP
 JOIN ${TODSDB}.SNP_ACCOUNT_PRP AS ACC_PRP
   ON PRP.ACCT_ID = ACC_PRP.ACCT_ID
  AND PRP.DAY_ID =ACC_PRP.DAY_ID

 WHERE PRP.SWOF_DT BETWEEN DATE '${BUSINESS_DATE_W1}'-1 AND DATE '${BUSINESS_DATE_W2}'-1
   AND PRP.DAY_ID = DATE '${BUSINESS_DATE_W2}'-1
   AND PRP.SBSCRPN_CLASS_CD = 'N'
   AND PRP.SBSCRPN_STAT_CD IN ('O','C');
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  iecho "INF: Duplicate file and compress  (gzip ${FullFileName})"
  gzip -c ${FullFileName} > ${FullFileName}.gz
fi

OutFilePath=${FullPathName}
OutFileName=${FILE_NAME}
