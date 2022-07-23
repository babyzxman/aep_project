#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_UOB_ELIGIBLE_LIST.sh
# AUTHOR                  : Sunisa N.
# CREATED DATE            : 2022-05-06
# USAGE                   : 
# @WAIT_PROCESS_NAME      : 
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#          
##################################################################################################

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Group Mail --#
. ${TDENV}/EDW/CONF/TD/Group_User.cfg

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

ACTIVITY_COUNT=0

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_file="${EXPORT_FILE_NAME}"
FullFileName="${EXPORT_FILE_NAME}"

ExpQry=`echo "
SELECT	
       'ITEM'||','||
       'Subscriber Name'||','||
       'ID Number'||','||
       'Internal Credit Rating'||','||
       'Contract Number'||','||
       'Contract Start Date'||','||
       'Contract End Date'||','||
       'Contract Tenor'||','||
       'Contract Value'||','||
       'Residual Contract Value'||','||
       'Monthly Scheduled Repayment Amount'        	
;	

SELECT COALESCE(CAST(NULL AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DTPVTB.SECUREACCESS('Unicode', SUBSCRIBER_NAME) AS VARCHAR(500)),'')||','||
       '\"=\"\"'||COALESCE(CAST(DTPVTB.SECUREACCESS('Alphanumeric', ID_NUMBER) AS VARCHAR(255)),'')||'\"\"\"'||','||
       COALESCE(UPPER(INTERNAL_CREDIT_RETING),'')||','||
       COALESCE(CONTRACT_NUMBER,'')||','||
       '\"=\"\"'||COALESCE(TO_CHAR(CONTRACT_STRT_DATE,'DD-MM-YY'),'')||'\"\"\"'||','||
       '\"=\"\"'||COALESCE(TO_CHAR(CONTRACT_END_DATE,'DD-MM-YY'),'')||'\"\"\"'||','||
       COALESCE(TRIM(TO_CHAR(CONTRACT_TENOR,'99')),'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CONTRACT_VALUE,'999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(RESIDENT_CONTRACT_VALUE, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(MONTHLY_REPAYMENT_AMOUNT, '999G999G990D90')),'')||'\"'
FROM  DTPVTA.MNTH_UOB_ELIGIBLE_LIST
WHERE SELL_OUT_MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}'+1,'YYYYMM')::INT
ORDER BY CONTRACT_STRT_DATE,CONTRACT_NUMBER;

/*
SELECT COALESCE(CAST(NULL AS VARCHAR(255)),'')||','||
       COALESCE(CAST(DTPVTB.SECUREACCESS('Unicode', SUBSCRIBER_NAME) AS VARCHAR(500)),'')||','||
       COALESCE(CAST(DTPVTB.SECUREACCESS('Alphanumeric', ID_NUMBER) AS VARCHAR(255)),'')||','||
       COALESCE(UPPER(INTERNAL_CREDIT_RETING),'')||','||
       COALESCE(CONTRACT_NUMBER,'')||','||
       COALESCE(TO_CHAR(CONTRACT_STRT_DATE,'DD-MM-YY'),'')||','||
       COALESCE(TO_CHAR(CONTRACT_END_DATE,'DD-MM-YY'),'')||','||
       COALESCE(TRIM(TO_CHAR(CONTRACT_TENOR,'99')),'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CONTRACT_VALUE,'999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(RESIDENT_CONTRACT_VALUE, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(MONTHLY_REPAYMENT_AMOUNT, '999G999G990D90')),'')||'\"'
FROM  DTPVTA.MNTH_UOB_ELIGIBLE_LIST
WHERE SELL_OUT_MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}'+1,'YYYYMM')::INT
ORDER BY CONTRACT_STRT_DATE,CONTRACT_NUMBER;
*/
"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9;
fi

# ======================================================== #
# Convert UTF                                              #
# ======================================================== #
#iconv -f iso-8859-11 -sc -t UTF-8 ${Output_file} > ${Output_file}.utf8
#iconv -f utf-8 -sc -t utf-16 ${Output_file}.utf8 > ${Output_file}.utf16
#mv ${Output_file}.utf16 ${Output_file}
#rm -f ${Output_file}.utf8

# ======================================================== #
# Send mail                                                #
# ======================================================== #
mail_to="wiruhn.kupruchiwong@dtac.co.th; nittcha@dtac.co.th; worachatr.Chavalitporn@dtac.co.th; phuttact@dtac.co.th"
mail_subj="UOB – Eligible List Report as of ${BUSINESSDATE}"
mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -b "wison.thongmun@dtac.co.th; vdsunisa@dtac.co.th" <  /dev/null

RETURN_CODE=$?
iecho  "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
if [ "${RETURN_CODE}" -ne "0" ]
then
  iecho  "ERR: Send Mail FAIL" | tee -a ${LOGFILE}
  return 9
else
  iecho  "INF: Send Mail OK" | tee -a ${LOGFILE}
  rm -f ${MSG_MAIL}
fi
iecho  "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
