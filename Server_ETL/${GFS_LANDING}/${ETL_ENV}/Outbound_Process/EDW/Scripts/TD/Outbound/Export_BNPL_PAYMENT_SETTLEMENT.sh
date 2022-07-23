#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_BNPL_PAYMENT_SETTLEMENT.sh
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
       'Transaction Date'||','||
       'BNPL Profile'||','||
       'Trans Type'||','||
       'GL Group Code'||','||
       'Amount'
;	

SELECT
       '\"=\"\"'||COALESCE(TO_CHAR(TRANS_DATE,'DD-MM-YYYY'),'')||'\"\"\"'||','||
       COALESCE(BNPL_PROFILE,'')||','||
       COALESCE(TRANS_TYPE,'')||','||
       COALESCE(GL_GROUP_CD,'')||','||
       '\"'||COALESCE(TRIM(TO_CHAR(TRANS_AMOUNT, '999G999G990D90')),'')||'\"'
FROM
(
SELECT
      TRANS_DATE
     ,BNPL_PROFILE
     --,CASE WHEN BNPL_PROFILE = 'UOB-Green' THEN'BNPL-Green' ELSE BNPL_PROFILE END AS BNPL_PROFILE
     ,TRANS_TYPE
     ,GL_GROUP_CD
     ,SUM(TRANS_AMOUNT) AS TRANS_AMOUNT
FROM  DTPVTA.MNTH_BNPL_PAYMENT_SETTLEMENT
WHERE TRANS_DATE BETWEEN LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-2))+1 AND DATE '${BUSINESSDATE}'
GROUP BY 1,2,3,4
) AS STTL
ORDER BY TRANS_DATE,TRANS_TYPE;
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
mail_to="vdsunisa@dtac.co.th"
mail_subj="BNPL – Payment Settlement Summary Report as of ${BUSINESSDATE}"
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
