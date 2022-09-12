#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_CANCEL_PAYMENT.sh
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
       'Subscriber Name'||','||
       'UOB Sell BATCH'||','||
       'Sale Order No'||','||
       'Receipt No.'||','||
       'Receipt Date'||','||
       'Receipt Amount Only BNPL'||','||
       'Cancel Document No'||','||
       'Cancel Date'||','||
       'Cancel Amount Only BNPL'
;	

SELECT 
       COALESCE(CAST(DTPVTB.SECUREACCESS('Unicode', SUBSCRIBER_NAME) AS VARCHAR(500)),'')||','||
       COALESCE(UOB_SELL_BATCH,'')||','||
       COALESCE(SALE_ORDER_NO,'')||','||
       COALESCE(RECEIPT_NO,'')||','||
       '\"=\"\"'||COALESCE(TO_CHAR(RECEIPT_DATE,'DD-MM-YYYY'),'')||'\"\"\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(RECEIPT_AMOUNT,'999G999G990D90')),'')||'\"'||','||
       COALESCE(CANCEL_DOCUMENT_NO,'')||','||
       '\"=\"\"'||COALESCE(TO_CHAR(CANCEL_DATE,'DD-MM-YYYY'),'')||'\"\"\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CANCEL_AMOUNT,'999G999G990D90')),'')||'\"'
FROM  DTPVTA.MNTH_BNPL_CANCEL_PAYMENT
WHERE (CANCEL_DATE BETWEEN LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-1))+1 AND DATE '${BUSINESSDATE}')
OR    (CANCEL_DATE BETWEEN LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-2))+1 AND LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-1)) 
   AND UOB_SELL_MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT)
ORDER BY CANCEL_DATE,RECEIPT_DATE;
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
#new_file=${Output_file}.new
#iconv -f iso-8859-11 -t UTF-8 ${Output_file} > ${new_file}  
#mv ${new_file} ${Output_file}

# ======================================================== #
# Send mail                                                #
# ======================================================== #
mail_to="wiruhn.kupruchiwong@dtac.co.th; nittcha@dtac.co.th; worachatr.Chavalitporn@dtac.co.th"
mail_subj="BNPL – Cancel Payment Report as of ${BUSINESSDATE}"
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
