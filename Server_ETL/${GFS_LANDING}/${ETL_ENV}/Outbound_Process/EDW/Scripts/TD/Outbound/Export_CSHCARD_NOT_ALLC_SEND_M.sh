#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CSHCARD_NOT_ALLC_SEND_M
# AUTHOR       : Anon Y.
# CREATED DATE : 2020-02-04
# USAGE        : Export_CSHCARD_NOT_ALLC_SEND.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-02-04         Anon Y.                    Initial Version
# 2022-01-04         Watcharin Ko.              SR57127 Organize email 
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


ExpQry=`echo "SELECT TRIM(TO_CHAR(COALESCE(SUM(External),0)))
,TRIM(TO_CHAR(COALESCE(SUM(Internal),0)))
FROM(SELECT CASE WHEN COALESCE(VG_LOCN_STAT,'') IN ('P')THEN 1 ELSE 0 END AS External
,CASE WHEN COALESCE(VG_LOCN_STAT,'') NOT IN ('P')THEN 1 ELSE 0 END AS Internal
FROM ${DB_AGG}.DAIL_CSHCARD_NOT_ALLC
WHERE COALESCE(VG_LOCN_STAT,'')  NOT IN ('U','EXS-UD-WH')
AND(INV_STATUS IS NULL  OR VG_LOCN_STAT IS NULL)
AND RFLL_DT BETWEEN TRUNC('${BUSINESSDATE}'::DATE,'MM')::DATE AND LAST_DAY('${BUSINESSDATE}'::DATE))ZZ;"`

# ======================================================== #
# Call FastExport Mode for Export data from Vertica table #
# ======================================================== #

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?
TOTAL_ROWS=$( echo "${ACTIVITY_COUNT} -1" | bc)


if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

  #:- get period of month
expdate="${OutboundLogPath}/Notify_Check_CSHCARD_NOT_ALLC_SEND_M.tmp"

   . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(TRUNC('${BUSINESSDATE}'::DATE,'MM'),'Mon-YYYY')||'|'||TO_CHAR(DATE'${BUSINESSDATE}','DD-Mon-YYYY') as DATE_ID ;" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"
   
  MONTH_DATE=`awk -F"|" '{print $1}' ${expdate}`


  mailsubj="Monthly Report of Cash card activated in Other channels of ${MONTH_DATE}"
  message_body="Please find the Report of Cash card activated in Other channels of ${MONTH_DATE}"
  htmlfile=/gfs_landing1/dtac/Outbound_Process/EDW/TEMP/TD/Mail_content_CSHCARD_NOT_ALLC_SEND_M.html

  #iecho "INF: generate notify information ..."
  (

    echo "<html>"
    echo "<head> <style> table, tr, td { border: 1px solid black; border-collapse: collapse;}  tr, td { padding: 5px; } </style> </head>"
    echo "<body>"
    echo "<strong>Dear All,</strong>"
    echo "<br/><br/>"
    echo "        ${message_body}"
    echo "<br/><br/>"

      echo "<table>"
      echo "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: center\"><td>External Investigation</td><td>Internal Investigation</td></tr>"

      cat ${EXPORT_FILE_NAME}| awk  -F"|" '($2>=0) {print "<tr><td align=\"center\">"$1"</td><td align=\"center\">"$2"</td></tr>"}'
      echo "</table>"

    echo "<br/><br/>"
    echo "<br/><br/>"
    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}

    #iecho "INF: sending ..."

    TO_EMAIL="Chalermpol@dtac.co.th,Jantawadee@dtac.co.th,navin.saraf@dtac.co.th,Dilip.Pal@dtac.co.th,yupa.kiattaweemunkong@dtac.co.th,pradeepkumar.saraf@dtac.co.th"
    CC_EMAIL="ChatsudS@dtac.co.th"
    BCC_EMAIL="jutharat.manassakorn@dtac.co.th,manthana.thongkam@dtac.co.th,wittaya.settawat@dtac.co.th,anon.y@ppbk-it.com"
    
    #Test
    #TO_EMAIL="watcharin.kn@diserve.co.th"
    #CC_EMAIL="${TO_EMAIL}"
    #BCC_EMAIL="${TO_EMAIL}"

    mutt -e "set content_type=text/html" -s "${mailsubj}" -c "${CC_EMAIL}" -b "${BCC_EMAIL}" -- "${TO_EMAIL}" < ${htmlfile}

    #mailstts=$?

    #:- remove temporary file      
    
	
if [ $? -ne 0 ]
then
	iecho "ERR: Send Mail CSHCARD NOT ALLC SEND, failed" | tee -a ${LOGFILE}
	return 1
fi

  rm -f ${htmlfile}
  