#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_UOB_REPAYMENT.sh
# AUTHOR                  : Sunisa N.
# CREATED DATE            : 2022-05-17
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
       'Month & Year'||','||
       'Reference Number'||','||
       '100% UOB SELL AMOUNT'||','||
       'Current Outstanding Amount Due to UOB (THB)'||','||
       'Remaining Contract Tenor'||','||
       'Monthly Amount Due to UOB (THB)'||','||
       'Current Month Collection Amount'||','||
       'Surplus / Deficit'||','||
       'Remaining Outstanding Amount due to UOB (THB)'||','||
       'Remaining number of active subscribers'
;	


/*
SELECT
       '\"=\"\"'||COALESCE(TO_CHAR(CAST(CAST(MNTH_ID AS VARCHAR(10))||'01' AS DATE),'Mon-YY'),'')||'\"\"\"'||','||
       COALESCE(ELIGIBLE_BATCH_NUM,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(DTAC_OUTSTANGING_CONTRACT_SELL_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_OUTSTANGING_CONTRACT_SELL_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_CONTRACT_TENOR, '999G999G990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_CURR_CONTRACT_CHRG_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(DTAC_CURR_COLLECTION_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(SURPLUS_DEFICIT_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_CONTRACT_SELL_AMT, '999G999G990D9990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_ACTIVE_SUBR, '999G999G990')),'')||'\"'
FROM  DTPVTA.MNTH_BNPL_REPAYMENT_SUMM
WHERE MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
ORDER BY ELIGIBLE_BATCH_NUM,UOB_REMAINING_CONTRACT_TENOR
;
*/
SELECT
       '\"=\"\"'||COALESCE(TO_CHAR(CAST(CAST(MNTH_ID AS VARCHAR(10))||'01' AS DATE),'Mon-YY'),'')||'\"\"\"'||','||
       COALESCE(ELIGIBLE_BATCH_NUM,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(DTAC_OUTSTANGING_CONTRACT_SELL_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_OUTSTANGING_CONTRACT_SELL_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_CONTRACT_TENOR, '999G999G990')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_CURR_CONTRACT_CHRG_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(DTAC_CURR_COLLECTION_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(SURPLUS_DEFICIT_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_CONTRACT_SELL_AMT, '999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(UOB_REMAINING_ACTIVE_SUBR, '999G999G990')),'')||'\"'
FROM  DTPVTA.MNTH_BNPL_REPAYMENT_SUMM
WHERE MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
ORDER BY ELIGIBLE_BATCH_NUM,UOB_REMAINING_CONTRACT_TENOR
;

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
mail_to="wiruhn.kupruchiwong@dtac.co.th; nittcha@dtac.co.th; worachatr.Chavalitporn@dtac.co.th; phuttact@dtac.co.th"
mail_subj="UOB – Monthly Repayment Report as of ${BUSINESSDATE}"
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
