#!/bin/ksh
##################################################################################################
# DESCRIPTION     : Export_OB_HOUR_KPI_RPT.sh
# PROCESS NAME    : P_OB_HOUR_KPI_RPT_D
# AUTHOR          : Watcharin Ko.
# CREATED DATE    : 2021-08-25
# USAGE           : 
# VARIABLE      
#   Business Date : ${BUSINESSDATE}
#   Database Name : ${DB_AGG} : DTPVTA
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#  Date            Changed By                  Descriptions
#  2021-08-25      Watcharin Ko.               Initial Version
#  2021-09-05      Watcharin Ko.               Add Attach File
#  2021-09-09      Watcharin Ko.               Add Check Validity Source
#  2021-09-15      Watcharin Ko.               Add Reprot GA
#  2021-10-14      Watcharin Ko.               Add Topping and split raw data 3 file (Revenue,GA,Topping)
#  2021-11-03      Watcharin Ko.               Add step update LOADSTATUS = 0 for support process sftp 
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
HOURLY_REVENUE="${Output_path}/HOURLY_REVENUE.csv"
HOURLY_GA="${Output_path}/HOURLY_GA.csv"
HOURLY_TOPPING="${Output_path}/HOURLY_TOPPING.csv"
FullFileName="${HOURLY_REVENUE} ${HOURLY_GA} ${HOURLY_TOPPING}"
expdate="${OutboundLogPath}/Notify_Check_${PROCESS_NAME}.tmp"

rm -f ${Output_file}

##################################################################################################
#-- Get houry id
##################################################################################################
rm -f ${expdate}

ExpQry=`echo "
SELECT 
CASE WHEN HOUR_CK IN (8,9,10)   THEN 8
     WHEN HOUR_CK IN (11,12,13) THEN 11
     WHEN HOUR_CK IN (14,15,16) THEN 14
     WHEN HOUR_CK IN (17,18,19) THEN 17
     WHEN HOUR_CK IN (20,21,22) THEN 20
     WHEN HOUR_CK IN (23,0,1,2,3,4,5,6,7) THEN 23
END ||'|'||
CASE WHEN HOUR_CK IN (8,9,10)   THEN 5
     WHEN HOUR_CK IN (11,12,13) THEN 8
     WHEN HOUR_CK IN (14,15,16) THEN 11
     WHEN HOUR_CK IN (17,18,19) THEN 14
     WHEN HOUR_CK IN (20,21,22) THEN 17
     WHEN HOUR_CK IN (23,0,1,2,3,4,5,6,7) THEN 20
END AS ''
FROM (SELECT HOUR(NOW()) AS HOUR_CK FROM DUAL ) A;
"`

# ======================================================== #
# Call Bteq Mode for Export data from vertica table        #
# ======================================================== #
 . ${MasterBteq} -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

HOUR=`awk -F"|" '{print $1}' ${expdate}`
HOUR_ID=`awk -F"|" '{print $2}' ${expdate}`
echo "HOUR=${HOUR}"
echo "HOUR_ID=${HOUR_ID}"


##################################################################################################
#-- Check Validity Source 
##################################################################################################
#-- Check hour running is match --#
rm -f ${expdate}

ExpQry=`echo "
SELECT DAY_ID||'|'||HOUR_ID||'|'||HOUR_CK
FROM (
SELECT DAY_ID,HOUR_CK,HOUR_ID,COUNT(DISTINCT KPI_GROUP) AS CN_KPI_GROUP
FROM (
SELECT
TO_CHAR(DAY_ID,'DD/MM/YYYY') AS DAY_ID,
KPI_GROUP,
HOUR(NOW()) AS HOUR_CK,
TRIM(TO_CHAR(MAX(HOUR_ID),'99D00')) AS HOUR_ID
FROM  ${DB_AGG}.OB_HOUR_KPI_RPT
WHERE DAY_ID = '${BUSINESSDATE}' ::DATE
AND KPI_GROUP NOT ilike '%Topping%'
GROUP BY 1,2,3
) A 
GROUP BY 1,2,3
) B
WHERE CN_KPI_GROUP = 3 
AND ((HOUR_CK IN (8,9,10)  AND HOUR_ID = 5)
OR (HOUR_CK IN (11,12,13)  AND HOUR_ID = 8)
OR (HOUR_CK IN (14,15,16)  AND HOUR_ID = 11)
OR (HOUR_CK IN (17,18,19)  AND HOUR_ID = 14)
OR (HOUR_CK IN (20,21,22)  AND HOUR_ID = 17)
OR (HOUR_CK IN (23,0,1,2,3,4,5,6,7) AND HOUR_ID = 20));
"`

# ======================================================== #
# Call Bteq Mode for Export data from vertica table        #
# ======================================================== #
 . ${MasterBteq} -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

##################################################################################################
#-- Get Variable Day id & Hour id & Hour Check Validity 
##################################################################################################
DAY_ID=`awk -F"|" '{print $1}' ${expdate}`
HOUR_ID=`awk -F"|" '{print $2}' ${expdate}`
HOUR_CHK=`awk -F"|" '{print $3}' ${expdate}`

##################################################################################################
#-- Check %DoD < -10
##################################################################################################
ExpQry=`echo "
SELECT 
DAY_ID||'|'||HOUR_ID||'|'||DOD||'|'||CASE WHEN DOD < -10 THEN 'Y' ELSE 'N' END AS ''
FROM (
SELECT
    DAY_ID,MAX(HOUR_ID) AS HOUR_ID,SUM(DOD_PERCENT_VALUE) ::DECIMAL(10,2) AS DOD
FROM ${DB_AGG}.OB_HOUR_KPI_RPT
WHERE DAY_ID = '${BUSINESSDATE}' ::DATE
AND KPI_GROUP = 'Revenue'
AND REGION = 'Nationwide'
GROUP BY 1
) A;
"`

# ======================================================== #
# Call Bteq Mode for Export data from vertica table        #
# ======================================================== #
 . ${MasterBteq} -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

##################################################################################################
#-- Get Variable Hour %DoD & Value %DoD & Flag %DoD (Y:Data incomplete;N:Data complete)
##################################################################################################
DATE_DOD=`awk -F"|" '{print $1}' ${expdate}`
HOUR_DOD=`awk -F"|" '{print $2}' ${expdate}`
P_DOD=`awk -F"|" '{print $3}' ${expdate}`
FLAG_DOD=`awk -F"|" '{print $4}' ${expdate}`

##################################################################################################
#-- Checking Variable Flag %DoD = Y or Variable Hour Check Validity data is missing
##################################################################################################

#HOUR_CHK=""
#FLAG_DOD="Y"
if [ "${FLAG_DOD}" = "Y" ] || [ "z${HOUR_CHK}" = "z" ]
then 

#RED='\033[0;31m'
#NC='\033[0m' # No Color
#echo -e "`date +[%Y-%m-%d][%H:%M:%S]`: ${RED}WRN: Process \"${PROCESS_NAME}\" data as of ${HOUR}:00 incomplete !!${NC}" | tee -a ${LOGFILE}

iecho "WRN: Process \"${PROCESS_NAME}\" data as of ${HOUR}:00 incomplete !!" | tee -a ${LOGFILE}

#-- Send Email to Operations Team & BI Team --#
 mailsubj="Warning Process \"${PROCESS_NAME}\" - data as of ${HOUR}:00 incomplete !!"
#mailsubj="Warning Process \"P_OB_HOUR_KPI_RPT_D\" - data as of ${HOUR}:00 incomplete !!"
 message_body="${OutboundLogPath}/Warning_Message.html"
 #TO_EMAIL="SGM Group <58fea590.telenorgroup.com@emea.teams.ms>"
 BB_EMAIL="watcharin.kn@diserve.co.th"
 #GROUP_OPER="Thanid Thampaisarn <thanid.thampaisarn@dtac.co.th>,TechM DTAC AEP <TechMDTACAEP@TechMahindra.com>,BI Operation Support Team <BIOperationSupportTeam@dtac.co.th>,anon.y <anon.y@ppbk-it.com>"
 #GROUP_BI="Manthana Thongkam <manthana.thongkam@dtac.co.th>,Porntip Soponchai <PorntipS@dtac.co.th>,Kosin Yodped <kosin.yodped@dtac.co.th>"
 GROUP_OPER="watcharin.kn@diserve.co.th"

#-- Warning Message --#
if [ "${FLAG_DOD}" = "Y" ] 
then 
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please check the warning below.</p>"
echo "<p style=\"color:red\">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Warning: %DoD lower than threshold (-10%)</p>"
echo ""
echo "<table style=\"margin-left: 25pt; border: 1px solid black; border-collapse: collapse; width: 20%;\">"
echo "  <tr style=\"border: 1px solid black; border-collapse: collapse; background-color: #D8D8D8; text-align: center; height:5px;\">"
echo "    <th style=\"border: 1px solid black; border-collapse: collapse;\">Date</th>"
echo "    <th style=\"border: 1px solid black; border-collapse: collapse;\">Hour Id</th>"
echo "    <th style=\"border: 1px solid black; border-collapse: collapse;\">%DoD</th>"
echo "  </tr>"
echo "  <tr style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">${DATE_DOD}</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">${HOUR_DOD}&nbsp;</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">${P_DOD}&nbsp;%&nbsp;</td>"
echo "  </tr>"
echo "</table>"
echo ""
echo "<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b style=\"color:red\">Action</b><br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;1. Check CDR ODS Process on Talend run complete every round or not.<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;2. Check status of dependency process dependency process<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;a. FIN_OB_HOUR_KPI_RPT_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;b. FIN_HOURLY_REVN_SUMMARY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;c. IFIN_CHRG_A_PRE_REVENUE_HOURLY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;d. IFIN_USG_A_PRE_REVENUE_HOURLY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;e. IFIN_BONS_A_PRE_REVENUE_HOURLY_[HH<br/>"
echo "<br/>"
echo ""
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}
fi

if [ "z${HOUR_CHK}" = "z" ]
then 
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please check the warning below.</p>"
echo "<p style=\"color:red\">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Warning: Period time mismatch or No Data</p>"
echo ""
echo "<table style=\"margin-left: 25pt; border: 1px solid black; border-collapse: collapse; width: 30%;\">"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <th style=\"border: 1px solid black; border-collapse: collapse; background-color: #D8D8D8; text-align: center; height:5px;\">Period Time</th>"
echo "    <th style=\"border: 1px solid black; border-collapse: collapse; background-color: #D8D8D8; text-align: center; height:5px;\">Hour Id</th>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">8-10</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">5</td>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">11-13</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">8</td>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">14-16</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">11</td>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">17-19</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">14</td>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">20-22</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">17</td>"
echo "  </tr>"
echo "  <tr   style=\"border: 1px solid black; border-collapse: collapse;\">"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">23-7</td>"
echo "    <td style=\"border: 1px solid black; border-collapse: collapse; text-align: center;\">20</td>"
echo "  </tr>"
echo "</table>"
echo ""
echo "<br/>"
#echo "<b>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SQL:</b> SELECT HOUR(NOW()) AS 'Period Time',MAX(HOUR_ID) AS 'Hour Id' FROM ${DB_AGG}.OB_HOUR_KPI_RPT WHERE DAY_ID = '${BUSINESSDATE}' ::DATE;"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b style=\"color:red\">Action</b><br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;1. Check CDR ODS Process on Talend run complete every round or not.<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;2. Check status of dependency process dependency process<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;a. FIN_OB_HOUR_KPI_RPT_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;b. FIN_HOURLY_REVN_SUMMARY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;c. IFIN_CHRG_A_PRE_REVENUE_HOURLY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;d. IFIN_USG_A_PRE_REVENUE_HOURLY_[HH]<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;e. IFIN_BONS_A_PRE_REVENUE_HOURLY_[HH<br/>"
echo "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;f. SUB_HOUR_NET_ADD_[HH]<br/>"
echo "<br/>"
echo ""
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
) > ${message_body}  
fi
 #Test
 #TO_EMAIL="${BB_EMAIL}"
 #mutt -e "set content_type=text/html" -s "${mailsubj}" "${TO_EMAIL}" -b "${BB_EMAIL}" < ${message_body}
 mutt -e "set content_type=text/html" -s "${mailsubj}" "${GROUP_OPER}" -c "${GROUP_BI}" -b "${BB_EMAIL}" < ${message_body}

# Update Loadstatus = 0 for support sftp error #

   ExpQry="SELECT COUNT(*) AS CNT FROM ${CTLMCDB}.CTLFW_SYSTEM_FILE_EXTRACT
   WHERE CTL_ID = 52 AND FILE_ID = 786
   AND BUSINESSDATE = '${BUSINESSDATE}'
   AND LOADSTATUS IN (2);
   "
 . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

   if [ $? -ne 0 ]
   then
      iecho "ERR: Get Data CTLFW_SYSTEM_FILE_EXTRACT fail! Please check log (${LogTemp})" | tee -a ${LOGFILE}
      exit 1
   fi
   
   InputFile=`awk '{print $1}' ${expdate}`

if [ "${InputFile}" = "0" ] 
then 

ExpQry="insert into ${CTLMCDB}.CTLFW_SYSTEM_FILE_EXTRACT (
 CTL_ID
,FILE_ID
,BUSINESSDATE
,DATA_FILENAME
,ROUND
,CTL_FILENAME
,EXTRACTIONDATE
,DSSTARTTIME
,DSENDTIME
,LOADSTATUS
,COUNTSOURCE
,COUNTTARGET
,DATECREATED
,UPDATE_DATE
,UPDATE_USER
,UPDATE_TIME
) SELECT
 CTL_ID
,FILE_ID
,DATE'${BUSINESSDATE}' AS BUSINESSDATE
,DATA_FILENAME
,ROUND
,CTL_FILENAME
,EXTRACTIONDATE
,DSSTARTTIME
,DSENDTIME
,0 AS LOADSTATUS
,COUNTSOURCE
,COUNTTARGET
,DATECREATED
,CURRENT_DATE AS UPDATE_DATE
,CURRENT_USER AS UPDATE_USER
,CURRENT_TIME AS UPDATE_TIME
FROM ${CTLMCDB}.CTLFW_SYSTEM_FILE_EXTRACT
WHERE CTL_ID = 52 AND FILE_ID = 786
AND BUSINESSDATE = DATE'${BUSINESSDATE}'-1
AND LOADSTATUS IN (2);

commit;
"
 . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

   if [ $? -ne 0 ]
   then
      iecho "ERR: Register Data CTLFW_SYSTEM_FILE_EXTRACT fail! Please check log (${LogTemp})" | tee -a ${LOGFILE}
      exit 1
   fi
      iecho "INF: Register Data CTLFW_SYSTEM_FILE_EXTRACT finish. Please check log (${LogTemp})" | tee -a ${LOGFILE}


else

ExpQry="UPDATE ${CTLMCDB}.CTLFW_SYSTEM_FILE_EXTRACT
    SET LOADSTATUS  = 0    , /* CONSUMED */
        UPDATE_DATE = CURRENT_DATE ,
        UPDATE_TIME = CURRENT_TIME ,
        UPDATE_USER = CURRENT_USER
    WHERE CTL_ID       = 52
      AND FILE_ID      = 786
      AND BUSINESSDATE = DATE'${BUSINESSDATE}'
      AND LOADSTATUS IN (2);

commit;
"
 . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${ExpQry}" -ef "${expdate}" -lf "${LOG_FILE_EXPORT}"

   if [ $? -ne 0 ]
   then
      iecho "ERR: Update Data CTLFW_SYSTEM_FILE_EXTRACT fail! Please check log (${LogTemp})" | tee -a ${LOGFILE}
      exit 1
   fi
      iecho "INF: Update Data CTLFW_SYSTEM_FILE_EXTRACT finish. Please check log (${LogTemp})" | tee -a ${LOGFILE}

fi


 exit 0

fi

rm -f ${expdate}
