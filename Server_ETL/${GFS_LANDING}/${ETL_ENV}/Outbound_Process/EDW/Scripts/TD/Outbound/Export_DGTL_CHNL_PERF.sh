#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DGTL_CHNL_PERF_D
# AUTHOR       : Krailas S.
# CREATED DATE : 2022-02-03
# USAGE        : Export_Digital_Channel_Performance.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-02-03         Krailas S.                    Initial Version
# 2022-02-17         Watcharin Ko.                 Add mail "ChatsudS@dtac.co.th,Werawan@dtac.co.th,kanuengha.poputtaprasit@dtac.co.th,wittaya.settawat@dtac.co.th"
#                                                  Add Prepaid exclude VAT 
#                                                  Add Attach file
# 2022-04-18         Watcharin Ko.                 Remove mail "sunloo@dtac.co.th,tiparpa.suksathit@dtac.co.th,orraphan.saengsawat@dtac.co.th,
#                                                               pattaravadee.Leekulpitak@dtac.co.th,SivapornR@dtac.co.th,lada-on.lertsuwanakul@dtac.co.th,ChatsudS@dtac.co.th,
#                                                               Werawan@dtac.co.th,kanuengha.poputtaprasit@dtac.co.th,wittaya.settawat@dtac.co.th"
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
Output_DGTL_PERF="${Output_path}/DigitalPerformance.csv"

ExpQry=`echo "
SELECT 'Account Type,Date,Hour,Transaction,Revenue Amount';

SELECT TYPE_PROCESS||','||DAY_ID||','||HOUR_ID||','||NO_OF_TRANS||','||REVN_AMT AS ''
FROM (
SELECT 
       'Postpaid' as TYPE_PROCESS
       ,A.DAY_ID 
       ,CASE 
                      WHEN A.DAY_ID = A.CALL_DATE THEN A.HOUR_ID 
                      WHEN A.DAY_ID <> A.CALL_DATE AND A.HOUR_ID < A.BUSINESS_HOUR::INT THEN A.HOUR_ID  
                      ELSE A.BUSINESS_HOUR::INT
        END AS HOUR_ID
       ,SUM(NO_OF_TRANS) AS NO_OF_TRANS
       ,SUM(CHARGE_IN_MAIN_AMNT)::decimal(10,2) AS REVN_AMT 
FROM DTPVTC.FINANCE_A_POS_REVENUE_HOURLY AS A
INNER JOIN DTPVTB.DWR_CCB_SC_USER AS B
       ON A.CRTD_BY = B.USER_CODE
INNER JOIN DTPVTO.DIM_CCB_SC_USER_CHNL AS C
       ON B.USER_CHNL = C.USER_CHNL 
       AND C.FILE_DATE = DATE '${BUSINESSDATE}'-1 
 
WHERE 1=1 
AND A.DAY_ID BETWEEN DATE'2022-02-01' AND DATE'${BUSINESSDATE}'
and TRIM(C.USER_CHNL_DESC) = 'E-Service Web'
AND A.CHARGE_IN_MAIN_AMNT <> 0 
AND A.SRVC_GRUP = 'CHARGE' 
AND USG_SRVC_TYPE_CD <> '2004' 
GROUP BY 1,2,3

UNION ALL

SELECT 'Prepaid' as TYPE_PROCESS
       ,A.DAY_ID 
       ,CASE 
                      WHEN A.DAY_ID = A.CALL_DATE THEN A.HOUR_ID 
                      WHEN A.DAY_ID <> A.CALL_DATE AND A.HOUR_ID < A.BUSINESS_HOUR::INT THEN A.HOUR_ID  
                      ELSE A.BUSINESS_HOUR::INT
        END AS HOUR_ID
       ,SUM(NO_OF_TRANS) AS NO_OF_TRANS
--     ,SUM(CHARGE_IN_MAIN_AMNT)::decimal(10,2) AS REVN_AMT 
       ,SUM(CAST(CHARGE_IN_MAIN_AMNT/1.07 AS decimal(18,4))) AS REVN_AMT
FROM DTPVTC.FINANCE_A_PRE_REVENUE_HOURLY AS A
INNER JOIN DTPVTB.DWR_CCB_SC_USER AS B
       ON A.CRTD_BY = B.USER_CODE
INNER JOIN DTPVTO.DIM_CCB_SC_USER_CHNL AS C
       ON B.USER_CHNL = C.USER_CHNL 
       AND C.FILE_DATE = DATE '${BUSINESSDATE}'-1 
 
WHERE 1=1 
AND A.DAY_ID BETWEEN DATE'2022-02-01' AND DATE'${BUSINESSDATE}'
and TRIM(C.USER_CHNL_DESC) = 'E-Service Web'
AND A.CHARGE_IN_MAIN_AMNT <> 0 
AND A.SRVC_GRUP = 'CHARGE'
GROUP BY 1,2,3 
) A
ORDER BY TYPE_PROCESS ASC,DAY_ID,HOUR_ID
;"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_DGTL_PERF}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?

 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#-- Generate Data to html 
ExpQry=`echo "
SELECT 'Postpaid' as Type_process
       ,A.DAY_ID 
       ,MAX(CASE 
                      WHEN A.DAY_ID = A.CALL_DATE THEN A.HOUR_ID 
                      WHEN A.DAY_ID <> A.CALL_DATE AND A.HOUR_ID < A.BUSINESS_HOUR::INT THEN A.HOUR_ID  
                      ELSE A.BUSINESS_HOUR::INT
       END) AS MAX_HOUR_ID
       ,to_char(SUM(NO_OF_TRANS), '9,999,999,999') AS NO_OF_TRANS
       ,to_char(SUM(CHARGE_IN_MAIN_AMNT)::decimal(10,2), '9,999,999,999.99') AS REVN_AMT 
FROM DTPVTC.FINANCE_A_POS_REVENUE_HOURLY AS A
INNER JOIN DTPVTB.DWR_CCB_SC_USER AS B
       ON A.CRTD_BY = B.USER_CODE
INNER JOIN DTPVTO.DIM_CCB_SC_USER_CHNL AS C
       ON B.USER_CHNL = C.USER_CHNL 
       AND C.FILE_DATE = DATE '${BUSINESSDATE}'-1 
 
WHERE 1=1 
and A.DAY_ID  = DATE '${BUSINESSDATE}' 
and TRIM(C.USER_CHNL_DESC) = 'E-Service Web'
AND A.CHARGE_IN_MAIN_AMNT <> 0 
AND A.SRVC_GRUP = 'CHARGE' 
AND USG_SRVC_TYPE_CD <> '2004' 
GROUP BY 1,2

union

SELECT 'Prepaid' as Type_process
       ,A.DAY_ID 
       ,MAX(CASE 
                      WHEN A.DAY_ID = A.CALL_DATE THEN A.HOUR_ID 
                      WHEN A.DAY_ID <> A.CALL_DATE AND A.HOUR_ID < A.BUSINESS_HOUR::INT THEN A.HOUR_ID  
                      ELSE A.BUSINESS_HOUR::INT
       END) AS MAX_HOUR_ID
       ,to_char(SUM(NO_OF_TRANS), '9,999,999,999') AS NO_OF_TRANS
--     ,to_char(SUM(CHARGE_IN_MAIN_AMNT)::decimal(10,2), '9,999,999,999.99') AS REVN_AMT 
       ,to_char(SUM(CAST(CHARGE_IN_MAIN_AMNT/1.07 AS decimal(18,2))) , '9,999,999,999.99') AS REVN_AMT
FROM DTPVTC.FINANCE_A_PRE_REVENUE_HOURLY AS A
INNER JOIN DTPVTB.DWR_CCB_SC_USER AS B
       ON A.CRTD_BY = B.USER_CODE
INNER JOIN DTPVTO.DIM_CCB_SC_USER_CHNL AS C
       ON B.USER_CHNL = C.USER_CHNL 
       AND C.FILE_DATE = DATE '${BUSINESSDATE}'-1 
 
WHERE 1=1 
and A.DAY_ID  = DATE '${BUSINESSDATE}' 
and TRIM(C.USER_CHNL_DESC) = 'E-Service Web'
AND A.CHARGE_IN_MAIN_AMNT <> 0 
AND A.SRVC_GRUP = 'CHARGE' 
GROUP BY 1,2 ;"`

# ======================================================== #
# Call FastExport Mode for Export data from Vertica table #
# ======================================================== #

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?


if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


START_DAY=`head -1 ${EXPORT_FILE_NAME}| awk  -F"|" '{print $2}'`
Max_Hourly_PO=`cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Postpaid") {print $3}'`
Max_Hourly_PP=`cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Prepaid") {print $3}'`

  mailsubj="Digital Channel Performance as of ${START_DAY} "
  message_body="Please find Digital Channel Performance report."
  htmlfile=/gfs_landing1/dtac/Outbound_Process/EDW/TEMP/TD/Mail_content_Digital_Channel_Performance.html
  Prepaid_Hourly="Prepaid as of ${Max_Hourly_PP}"
  Postpaid_Hourly="Postpaid as of ${Max_Hourly_PO}"

# #iecho "INF: generate notify information ..."
# (
#   echo "<html>"
#   echo "<head> <style> table, tr, td { border: 1px solid black; border-collapse: collapse;}  tr, td { padding: 5px; } </style> </head>"
#   echo "<body>"
#   echo "<strong>Dear All,</strong>"
#   echo "<br/><br/>"
#   echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${message_body}"
#
#   echo "<br/><br/>"
#   echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${Prepaid_Hourly}:00"
#   echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<table style=\"border: 1px solid black; border-collapse: collapse\">"
#   ##--echo "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: center\"><td>DAY_ID</td><td>No. of Old Campaign Card</td><td>No. of Old Fraud Card</td><td>No. of Need Investigated Card</td></tr>"
#   cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Prepaid") {print "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: left\"><td>No. of transaction</td><td style=\"background-color: #ffffff; color: #000000; text-align:right\">"$4"</td></tr>"}'
#   cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Prepaid") {print "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: left\"><td>Revenue (Baht)</td><td style=\"background-color: #ffffff; color: #000000; text-align:right\">"$5"</td></tr>"}'
#   echo "</table>"
#
#   echo "<br/><br/>"
#   echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${Postpaid_Hourly}:00"
#   echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<table style=\"border: 1px solid black; border-collapse: collapse\">"
#   cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Postpaid") {print "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: left\"><td>No. of transaction</td><td style=\"background-color: #ffffff; color: #000000; text-align:right\">"$4"</td></tr>"}'
#   cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Postpaid") {print "<tr style=\"background-color: #5dade2; color: #ffffff; text-align: left\"><td>Revenue (Baht)</td><td style=\"background-color: #ffffff; color: #000000; text-align:right\">"$5"</td></tr>"}'
#   
#
#   echo "</table>"
#
#   echo "<br/>"
#   echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact BIOperationSupportTeam@dtac.co.th. "
#   echo "<br/><br/>"
#   echo "<strong>Best Regards,</strong>"
#   echo "<br/>"
#   echo "<strong>BI Data Management Team.</strong>"
#
#   echo "</body>"
#   echo "</html>"
# ) > ${htmlfile}


  (
    echo "<html>"
    echo "<body>"
    echo "<b>&nbsp;Dear All,</b>"
    echo "<br/>"
    echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${message_body}<p></p>"
    echo "<br/>"
    echo "<p></p>"
    echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${Prepaid_Hourly}:00 <p></p>"
    echo "<table style=\"border: 1px solid black;border-collapse: collapse; margin-left: 30px\">"
    echo "<tr style=\"border: 1px solid black;border-collapse: collapse;\">"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #5dade2; color: #ffffff; text-align: left;width: 150;\">No. of transaction</td>"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #ffffff; color: #000000; text-align:right;width: 100;\">$(cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Prepaid") {print $4}')</td>"
    echo "</tr>"
    echo "<tr>"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #5dade2; color: #ffffff; text-align: left;width: 150;\">Revenue (Baht)</td>"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #ffffff; color: #000000; text-align:right;width: 100;\">$(cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Prepaid") {print $5}')</td>"
    echo "</tr>"
    echo "</table>"
#   echo "<br/><br/>"
    echo "<br/>"
    echo "<p></p>"
    echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;${Postpaid_Hourly}:00<p></p>"
    echo "<table style=\"border: 1px solid black;border-collapse: collapse; margin-left: 30px\">"
    echo "<tr style=\"border: 1px solid black;border-collapse: collapse;\">"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #5dade2; color: #ffffff; text-align: left;width: 150;\">No. of transaction</td>"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #ffffff; color: #000000; text-align:right;width: 100;\">$(cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Postpaid") {print $4}')</td>"
    echo "</tr>"
    echo "<tr style=\"border: 1px solid black;border-collapse: collapse;\">"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #5dade2; color: #ffffff; text-align: left;width: 150;\">Revenue (Baht)</td>"
    echo "<td style=\"border: 1px solid black;border-collapse: collapse; background-color: #ffffff; color: #000000; text-align:right;width: 100;\">$(cat ${EXPORT_FILE_NAME}| awk  -F"|" '($1=="Postpaid") {print $5}')</td>"
    echo "</tr>"
    echo "</table>"
    echo ""
    echo "<br/>"
    echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact BIOperationSupportTeam@dtac.co.th."
    echo "<br/><br/>"
    echo "<b>Best Regards,</b>"
    echo "<p></p>"
    echo "<b>BI Data Management Team.</b>"
    echo "</body>"
    echo "</html>"
  ) > ${htmlfile}

    #iecho "INF: sending ..."

    ##TO_EMAIL="krailas.s@ppbk-it.com"
    #TO_EMAIL="e1572fe2.telenorgroup.com@emea.teams.ms,sunloo@dtac.co.th,tiparpa.suksathit@dtac.co.th,orraphan.saengsawat@dtac.co.th,pattaravadee.Leekulpitak@dtac.co.th,SivapornR@dtac.co.th,lada-on.lertsuwanakul@dtac.co.th,ChatsudS@dtac.co.th,Werawan@dtac.co.th,kanuengha.poputtaprasit@dtac.co.th,wittaya.settawat@dtac.co.th"
    #CC_EMAIL="BIOperationSupportTeam@dtac.co.th"
    #BCC_EMAIL=""

    #TO_EMAIL="e1572fe2.telenorgroup.com@emea.teams.ms,sunloo@dtac.co.th,tiparpa.suksathit@dtac.co.th,orraphan.saengsawat@dtac.co.th,pattaravadee.Leekulpitak@dtac.co.th,SivapornR@dtac.co.th,lada-on.lertsuwanakul@dtac.co.th,ChatsudS@dtac.co.th,Werawan@dtac.co.th,kanuengha.poputtaprasit@dtac.co.th,wittaya.settawat@dtac.co.th"
    TO_EMAIL="e1572fe2.telenorgroup.com@emea.teams.ms, kanuengha.poputtaprasit@dtac.co.th, Werawan@dtac.co.th, KomsonS@dtac.co.th, trinnakorn.sinnthateeyakorn@dtac.co.th, Akkaranee@dtac.co.th, sunloo@dtac.co.th, tiparpa.suksathit@dtac.co.th, pattaravadee.Leekulpitak@dtac.co.th"
    CC_EMAIL="BIOperationSupportTeam@dtac.co.th"

    #Test 
    #TO_EMAIL="Digital Channel Performance <58fea590.telenorgroup.com@emea.teams.ms>"
    #CC_EMAIL=""
    #BCC_EMAIL="Watcharin Komanan <watcharin.kn@diserve.co.th>"


#-- Send Email Olny --#
#mutt -e "set content_type=text/html" -s "${SUBJ_EMAIL}" "${TO_EMAIL}" < ${HTML_EMAIL}

#-- Send Email and Attach File --#
mutt -e "set content_type=text/html" -s "${mailsubj}" -c "${CC_EMAIL}" -b "${BCC_EMAIL}" -a "${Output_DGTL_PERF}" -- "${TO_EMAIL}" < ${htmlfile}

#-- Send Email and Multiple Attach File --#
#attach_file="${Output_path}/DownSell_*_BI_Report_Performance_${BD_Day}${BD_Month}${BD_Year}.csv"
#multiple_file=$(printf -- '-a %q ' ${attach_file})
#mutt -s "${SUBJ_EMAIL}" -c "${CC_EMAIL}" ${multiple_file} -- "${TO_EMAIL}" < ${MAIL_FILE}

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
      iecho "INF: ${htmlfile}" | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    
    fi
