#!/bin/ksh
##################################################################################################
# DESCRIPTION     : Export_OB_DAIL_PP_REVN_ALLC.sh
# PROCESS NAME    : P_OB_DAIL_PP_REVN_ALLC_D
# AUTHOR          : Watcharin Ko.
# CREATED DATE    : 2022-02-07
# USAGE           : 
# VARIABLE      
#   Business Date : ${BUSINESSDATE}
#   Database Name : ${DB_AGG} : DTPVTA
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#  Date            Changed By                  Descriptions
#  2022-02-07      Watcharin Ko.               Initial Version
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

BD_Year=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_Month=`echo ${BUSINESS_DATE} | cut -c6-7`
Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_file="${EXPORT_FILE_NAME}"
FullFileName="${Output_file}"

rm -f ${Output_file}


########################################
#-- Get Daily Prepaid Revenue Report --#
########################################
ExpQry=`echo "
SELECT 'Day ID,Topping Fee Defer in (Gross),Topping Fee Current (Gross),MTD Topping Fee Defer in  (Gross),MTD Topping Fee Current (Gross),MTD M1 Topping Fee Defer Out (Gross),MTD Topping Fee Defer Out >M1 (Gross),Usage Revenue (after share),Change main fee Revenue (after share),Adjust Revenue (after share),Other Revenue (after share),Sim Revenue,Total Revenue';

SELECT /*TO_CHAR(DAY_ID,'DD Mon')*/
DAY_ID||','||ALLC_IN_REVN_AMNT||','||ALLC_CURR_REVN_AMNT||','||
MTD_ALLC_IN_REVN_AMNT||','||MTD_ALLC_CURR_REVN_AMNT||','||
MTD_ALLC_OUT_M1_REVN_AMNT||','||MTD_ALLC_OUT_M2_REVN_AMNT||','||
USG_REVN_AF_SHAR||','||CHANGE_MAIN_FEE_REVN_AF_SHAR||','||
ADJ_REVN_AF_SHAR||','||OTH_REVN_AF_SHAR||','||SIM_SVC_REVN_AMT||','||TTL_REVN_AMT AS ''
FROM ${DB_COMMON}.OB_DAIL_PP_REVN_ALLC
/*FROM ${DB_AGG}.OB_DAIL_PP_REVN_ALLC*/
WHERE DAY_ID BETWEEN DATE_TRUNC('MONTH',CAST('${BUSINESS_DATE}' AS DATE)) AND CAST('${BUSINESS_DATE}' AS DATE)
ORDER BY DAY_ID ;
"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?
 TOTAL_ROWS=${ACTIVITY_COUNT}


if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

    message_body=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${message_body}

# Create HTML for send e-mail
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please kindly see the attached file.</p>"
#echo "<p style=\"color:red\">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Warning: %DoD lower than threshold (-10%)</p>"
echo ""
echo "<br/>"
echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact BIOperationSupportTeam@dtac.co.th."
echo "<br/>"
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}

echo ${message_body}

SUBJ_EMAIL="Daily Prepaid Revenue Report as of ${BUSINESS_DATE}"
TO_EMAIL="Prepaid Revenue with Topping Allocation <58fea590.telenorgroup.com@emea.teams.ms>"
CC_EMAIL="Pichit Thammawong <pichit.t@g-able.com>"
BCC_EMAIL="Watcharin Komanan <watcharin.kn@diserve.co.th>"
#-- Send Email Olny --#
#mutt -e "set content_type=text/html" -s "${SUBJ_EMAIL}" "${TO_EMAIL}" < ${HTML_EMAIL}

#-- Send Email and Attach File --#
mutt  -e "set content_type=text/html" -s "${SUBJ_EMAIL}" -c "${CC_EMAIL}" -b "${BCC_EMAIL}" -a "${Output_file}" -- "${TO_EMAIL}" < ${message_body}

RETURN_CODE=$?

if [ "${RETURN_CODE}" -ne "0" ]
then
  iecho  "ERR: Send Mail FAIL" | tee -a ${LOGFILE}
  iecho  "ERR: Return code $RETURN_CODE"
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  return 9

else

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: See HTML Email (${message_body})"| tee -a ${LOGFILE}
  iecho "INF: Send Email To ${TO_EMAIL}" | tee -a ${LOGFILE}
  iecho "INF: Send Mail OK" | tee -a ${LOGFILE}
  #rm -f ${message_body}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

fi
