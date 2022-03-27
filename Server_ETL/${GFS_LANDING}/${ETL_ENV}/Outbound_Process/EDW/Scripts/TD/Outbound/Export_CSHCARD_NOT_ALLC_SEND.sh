#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CSHCARD_NOT_ALLC_SEND_D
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

ExpQry=`echo "SELECT TO_CHAR(AA.DAY_ID::date,'DD-MM-YYYY')
,COALESCE(ZZ.NO_OF_CARD_INTERNAL,AA.NO_OF_CARD_INTERNAL)
,COALESCE(ZZ.NO_OF_CARD_INTRANSIT,AA.NO_OF_CARD_INTRANSIT)
,COALESCE(ZZ.NO_OF_CARD_OTHER,AA.NO_OF_CARD_OTHER) AS NO_OF_CARD_OTHER
FROM (SELECT TRIM(TO_CHAR(GREG_DT_DT,'YYYYMMDD')) AS DAY_ID
,0 AS NO_OF_CARD_INTERNAL
,0 AS NO_OF_CARD_INTRANSIT
,0 NO_OF_CARD_OTHER
FROM ${DB_AGG}.GEOG_CLDR
WHERE CAST(GREG_DT_DT AS DATE) BETWEEN DATE'${BUSINESSDATE}'-6 AND DATE'${BUSINESSDATE}'
) AS AA
LEFT JOIN (SELECT A.DAY_ID
,SUM(A.NO_OF_CARD_INTERNAL) AS NO_OF_CARD_INTERNAL
,SUM(A.NO_OF_CARD_INTRANSIT) AS NO_OF_CARD_INTRANSIT
,SUM(A.NO_OF_CARD_OTHER) AS NO_OF_CARD_OTHER
FROM(SELECT TRIM(TO_CHAR(RFLL_DT,'YYYYMMDD')) AS DAY_ID
,CASE WHEN UPPER(COALESCE(USER_STAT,'')) = 'INTERNAL' THEN 1 ELSE 0 END AS NO_OF_CARD_INTERNAL
,CASE WHEN UPPER(COALESCE(USER_STAT,'')) = 'INTRANSIT' THEN 1 ELSE 0 END AS NO_OF_CARD_INTRANSIT
,CASE WHEN UPPER(COALESCE(USER_STAT,'')) <> 'INTRANSIT' AND UPPER(COALESCE(USER_STAT,'')) <> 'INTERNAL' THEN 1 ELSE 0 END AS NO_OF_CARD_OTHER
FROM ${DB_AGG}.DAIL_CSHCARD_NOT_ALLC
WHERE COALESCE(UPPER(VG_LOCN_STAT),'') NOT IN ('U','EXS-UD-WH')
AND (INV_STATUS IS NULL  OR VG_LOCN_STAT IS NULL)
AND CAST(RFLL_DT AS DATE) BETWEEN DATE'${BUSINESSDATE}'-6 AND DATE'${BUSINESSDATE}') AS A
GROUP BY 1) AS ZZ
ON AA.DAY_ID = ZZ.DAY_ID
ORDER BY 1 ASC;"`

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
expdate="${OutboundLogPath}/Notify_Check_CSHCARD_NOT_ALLC_SEND.tmp"

   . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(DATE'${BUSINESSDATE}'-6,'DD-Mon-YYYY')||'|'||TO_CHAR(DATE'${BUSINESSDATE}','DD-Mon-YYYY')||'|'||DATE'${BUSINESSDATE}' as DATE_ID ;" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"
   
START_DAY=`awk -F"|" '{print $1}' ${expdate}`
END_DAY=`awk -F"|" '{print $2}' ${expdate}`
   
   
  mailsubj="Weekly Report of Cash card activated in Other channels"
  message_body="Please find the Report of Cash card activated in Other channels during  ${START_DAY} to ${END_DAY}"
  htmlfile=/gfs_landing1/dtac/Outbound_Process/EDW/TEMP/TD/Mail_content_CSHCARD_NOT_ALLC_SEND.html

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
    echo "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: center\"><td>DAY_ID</td><td>No. of Old Campaign Card</td><td>No. of Old Fraud Card</td><td>No. of Need Investigated Card</td></tr>"

    cat ${EXPORT_FILE_NAME}| awk  -F"|" '($2>=0) {print "<tr><td align=\"center\">"$1"</td><td align=\"center\">"$2"</td><td align=\"center\">"$3"</td><td align=\"center\">"$4"</td></tr>"}'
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


if [ $? -ne 0 ]
then
	iecho "ERR: Send Mail CSHCARD NOT ALLC SEND, failed" | tee -a ${LOGFILE}
	return 1
fi

    #:- remove temporary file      
    rm -f ${htmlfile}
