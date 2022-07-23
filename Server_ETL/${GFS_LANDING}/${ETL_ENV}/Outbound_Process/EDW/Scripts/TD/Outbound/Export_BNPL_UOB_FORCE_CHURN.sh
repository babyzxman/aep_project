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
       'Report Date'||','||
       'Contract No (DTAC Contract)'||','||
       'Program Name'||','||
       'Name_T'||','||
       'Contract Signed Date'||','||
       'Total Due Amount (THB)'||','||
       'Remaining Unbilled Amount (THB)'||','||
       'Monthly Installment (THB)'||','||
       'DPD'||','||
       'Last Payment Date'||','||
       'Last Paid Amount (THB)'||','||
       'National ID No.'||','||
       'Billing Addr_1'||','||
       'Invoice Date'||','||
       'Remark'||','||
       'Reference No.'||','||
       'Payment in Force Churn Month'

;	

SELECT
       '\"=\"\"'||COALESCE(TO_CHAR(BUSINESS_DATE,'DD-Mon-YY'),'')||'\"\"\"'||','||
       COALESCE(SALE_ORDER_ID,'')||','||
       COALESCE(MODEL,'')||','||
       COALESCE(TRIM(IFNULL(DTPVTB.SECUREACCESS('Unicode', CUST_FIRST_NM),'')||' '||IFNULL(DTPVTB.SECUREACCESS('Unicode', CUST_FIRST_NM),'')),'')||','||
       '\"=\"\"'||COALESCE(TO_CHAR(SALE_ORDER_DATE,'DD-Mon-YY'),'')||'\"\"\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(OUTSD_BILL_AMT,'999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(REMAIN_UNBILL_AMT,'999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(CONTRACT_CHRG_AMT,'999G999G990D90')),'')||'\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR((CONTRACT_INACTIVE_DATE-FIRST_OUTSD_INV_DUE_DATE)+1,'990')),'')||'\"'||','||
       '\"=\"\"'||COALESCE(TO_CHAR(LAST_PMT_DATE,'DD-Mon-YY'),'')||'\"\"\"'||','||
       '\"'||COALESCE(TRIM(TO_CHAR(LAST_PMT_AMT,'999G999G990D90')),'')||'\"'||','||
       '\"=\"\"'||COALESCE(TRIM(DTPVTB.SECUREACCESS('Alphanumeric',CUST_IDFCN_NUM)),'')||'\"\"\"'||','||
       '\"'||COALESCE(TRIM(DTPVTB.SECUREACCESS('Unicode',BILL_ADDR)),'')||'\"'||','||
       '\"'||COALESCE(TRIM(OUTSD_INV_GNRTD_DATE),'')||'\"'||','||
       ''||','||
       COALESCE(ELIGIBLE_BATCH_NUM,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(PMT_AMT_IN_CURR_MNTH, '999G999G990D90')),'')||'\"'
FROM  DTPVTA.MNTH_BNPL_FORCE_CHURN
WHERE MNTH_ID = TO_CHAR(DATE '${BUSINESSDATE}','YYYYMM')::INT
ORDER BY SALE_ORDER_DATE,SALE_ORDER_ID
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
#mail_to="wiruhn.kupruchiwong@dtac.co.th; nittcha@dtac.co.th; worachatr.Chavalitporn@dtac.co.th; phuttact@dtac.co.th"
mail_to="vdsunisa@dtac.co.th"
mail_subj="UOB – Force Churn Report as of ${BUSINESSDATE}"
#mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -b "wison.thongmun@dtac.co.th" <  /dev/null
mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} <  /dev/null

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
