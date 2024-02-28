#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_NBTC_REIDEN_SUCCESS_D
# AUTHOR       : Watcharin Ko.
# CREATED DATE : 2024-01-26
# USAGE        : Export_OB_NBTC_REIDEN_SUCCESS.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2024-01-26         Watcharin Ko.                    Initial Version
# 2024-02-28         watcharin Ko.                    change date 2024-02-22 to 2024-04-05 and 2024-07-22 to 2024-08-05
#=================================================================================================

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
BD_Day=`echo ${BUSINESS_DATE} | cut -c9-10`
FullFileName=""

Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_NBTC="${Output_path}/NBTC_Reiden_Success_D_${BD_Day}${BD_Month}${BD_Year}.txt"

ExpQry=`echo "
SELECT 'เลขหมายที่เข้ามายืนยันตัวตน|วันเวลาที่ยืนยันตัวตน' AS Header;

SELECT CAST(VoltageSecureAccess(MSISDN USING PARAMETERS config_dfs_path='/voltagesecure/conf'::VARCHAR(1024),format='AlphaNumeric') AS VARCHAR(100))
|| '|' ||
TO_CHAR(REGS_DTTM,'DD/MM/YYYY HH24:MI') AS ''
FROM 
(
SELECT MSISDN,REGS_DTTM
FROM DTPVTA.DIM_SUBR_NBTC_REIDEN
WHERE REGS_STAT_CD IN ('S','P')
AND ME_GRP_BAND = CASE WHEN DATE'2024-03-05' = DATE'${BUSINESS_DATE}' THEN 'ME >=101'
                       WHEN DATE'2024-08-05' = DATE'${BUSINESS_DATE}' THEN 'ME 6-100'
                       ELSE ME_GRP_BAND
                  END
GROUP BY 1,2
ORDER BY 2,1 
) A 
;"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_NBTC}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?

 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

  mailsubj="NBTC Reidentification Success as of ${BD_Day}${BD_Month}${BD_Year}"
  #message_body="Please find NBTC ReIdentification Success Report in during 2024-01-16 to ${BUSINESS_DATE} ."
  message_body="Please find NBTC ReIdentification Success."
  htmlfile="${Output_path}Mail_content_NBTC_Reiden_Success_D_${BD_Day}${BD_Month}${BD_Year}.html"

  (
    echo "<html>"
    echo "<body>"
    echo "<b>&nbsp;Dear All,</b>"
    echo "<br/>"
    echo "<br/>"
    echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${message_body}<p></p>"
    echo "<br/>"
    echo "<p></p>"

    echo "<br/>"
    echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact BIOperationSupportTeam@dtac.co.th."
    echo "<br/><br/>"
    echo "<b>Best Regards,</b>"
    echo "<p></p>"
    echo "<b>BI Data Management Team.</b>"
    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}
  
  TO_EMAIL="Test access <b8215e0d.true.th@apac.teams.ms>"
  #TO_EMAIL="b8215e0d.true.th@apac.teams.ms;watcharin.kn@diserve.co.th"
  CC_EMAIL="watcharin.kn@diserve.co.th"
  #BCC_EMAIL=""
rm -f  ${Output_NBTC}.gz
gzip -9 ${Output_NBTC}

#-- Send Email and Attach File --#
mutt -e "set content_type=text/html" -s "${mailsubj}" -c "${CC_EMAIL}" -b "${BCC_EMAIL}" -a "${Output_NBTC}.gz" -- "${TO_EMAIL}" < ${htmlfile}


RETURN_CODE=$?

if [ "${RETURN_CODE}" -ne "0" ]
then
  iecho "ERR: Send Mail Digital_Channel_Performance NOT SEND, failed" | tee -a ${LOGFILE}
  iecho  "ERR: Return code $RETURN_CODE"
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  return 9

else

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: Send Mail OK" | tee -a ${LOGFILE}
  rm -f ${htmlfile}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
fi

FullFileName=${Output_NBTC}.gz
