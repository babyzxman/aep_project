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
#  2022-07-06      Watcharin Ko.               Change database and add function for setp sftp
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
 TO_EMAIL="SGM Group <58fea590.telenorgroup.com@emea.teams.ms>"
 BB_EMAIL="watcharin.kn@diserve.co.th"
 GROUP_OPER="Thanid Thampaisarn <thanid.thampaisarn@dtac.co.th>,TechM DTAC AEP <TechMDTACAEP@TechMahindra.com>,BI Operation Support Team <BIOperationSupportTeam@dtac.co.th>,anon.y <anon.y@ppbk-it.com>"
 GROUP_BI="Manthana Thongkam <manthana.thongkam@dtac.co.th>,Porntip Soponchai <PorntipS@dtac.co.th>,Kosin Yodped <kosin.yodped@dtac.co.th>"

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

##################################################################################################
#-- Main Get Data hourly kpi Management --#
##################################################################################################
ExpQry=`echo "
SELECT DAY_ID,HOUR_ID,SUBR_TYPE,
KPI_GROUP ||' '||
CASE WHEN KPI_GROUP IN ('GA','GA (Excl. Post to Pre)') THEN '(Thousand subscribers)' 
     WHEN KPI_GROUP IN ('Revenue','Topping Revenue') THEN '(million bath)' END KPI_GROUP,
CASE KPI_TYPE WHEN 'FTD' THEN'Today' WHEN 'DOD' THEN'%DoD' WHEN 'AVG' THEN 'AVG' END AS KPI_TYPE,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(NATIONWIDE,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(NATIONWIDE,'99G999G990D0'))||'%'
END AS NATIONWIDE,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(BMA_EAST,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(BMA_EAST,'99G999G990D0'))||'%'
END AS BMA_EAST,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(BMA_WEST,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(BMA_WEST,'99G999G990D0'))||'%'
END AS BMA_WEST,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(CW,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(CW,'99G999G990D0'))||'%'
END AS CW,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(E,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(E,'99G999G990D0'))||'%'
END AS E,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(N,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(N,'99G999G990D0'))||'%'
END AS N,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(NE_1,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(NE_1,'99G999G990D0'))||'%'
END AS NE_1,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(NE_2,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(NE_2,'99G999G990D0'))||'%'
END AS NE_2,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(S,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(S,'99G999G990D0'))||'%'
END AS S,
CASE WHEN KPI_TYPE IN ('FTD','AVG') THEN TRIM(TO_CHAR(UNKNOWN,'99G999G990D90'))
     WHEN KPI_TYPE IN ('DOD') THEN TRIM(TO_CHAR(UNKNOWN,'99G999G990D0'))||'%'
END AS UNKNOWN
FROM (
SELECT 
 TO_CHAR(DAY_ID,'DD/MM/YYYY') AS DAY_ID
,TRIM(TO_CHAR((HOUR_ID),'99D00')) AS HOUR_ID
,CASE KPI_TYPE WHEN 'FTD' THEN 1 WHEN 'DOD' THEN 2 WHEN 'AVG' THEN 3 END AS SEQ_KPI_TYPE
,CASE KPI_GROUP 
	WHEN 'Revenue' THEN 1 
	WHEN 'Topping Revenue' THEN 2 
	WHEN 'GA (Excl. Post to Pre)' THEN 3 
	WHEN 'GA' THEN 4 
 END AS SEQ_KPI_GROUP
,SUBR_TYPE
,KPI_GROUP
,KPI_TYPE
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'Nationwide' THEN REVN_VALUE END)) ::DECIMAL(10,2) AS NATIONWIDE
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'BMA-East'   THEN REVN_VALUE END)) ::DECIMAL(10,2) AS BMA_EAST
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'BMA-West'   THEN REVN_VALUE END)) ::DECIMAL(10,2) AS BMA_WEST
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'CW'         THEN REVN_VALUE END)) ::DECIMAL(10,2) AS CW
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'E'          THEN REVN_VALUE END)) ::DECIMAL(10,2) AS E
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'N'          THEN REVN_VALUE END)) ::DECIMAL(10,2) AS N
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'NE-1'       THEN REVN_VALUE END)) ::DECIMAL(10,2) AS NE_1
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'NE-2'       THEN REVN_VALUE END)) ::DECIMAL(10,2) AS NE_2
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'S'          THEN REVN_VALUE END)) ::DECIMAL(10,2) AS S
,ZEROIFNULL(SUM(CASE WHEN REGION /*ZONE_EN*/ = 'unknown'    THEN REVN_VALUE END)) ::DECIMAL(10,2) AS UNKNOWN
FROM (
SELECT
DAY_ID,HOUR_ID,SUBR_TYPE,KPI_GROUP,REGION,
F_UNPIVOT(FTD,DOD,AVG) OVER(PARTITION BY DAY_ID,HOUR_ID,SUBR_TYPE,KPI_GROUP,REGION) AS (KPI_TYPE,REVN_VALUE)
FROM (
SELECT  
    DAY_ID,MAX(HOUR_ID) AS HOUR_ID,SUBR_TYPE,KPI_GROUP,REGION,
    SUM(CASE WHEN KPI_GROUP IN ('Revenue','Topping Revenue') THEN FTD_VALUE/1000000.0000 -- million bath
             WHEN KPI_GROUP IN ('GA','GA (Excl. Post to Pre)') THEN FTD_VALUE/1000.0000 -- Thousand subscribers
             ELSE FTD_VALUE end) ::DECIMAL(10,2) AS FTD,
    SUM(DOD_PERCENT_VALUE)     ::DECIMAL(10,2) AS DOD,
    SUM(CASE WHEN KPI_GROUP IN ('Revenue','Topping Revenue') THEN AVG_VALUE/1000000.0000 -- million bath
             WHEN KPI_GROUP IN ('GA','GA (Excl. Post to Pre)') THEN FTD_VALUE/1000.0000 -- Thousand subscribers
             ELSE AVG_VALUE end) ::DECIMAL(10,2) AS AVG 
FROM ${DB_AGG}.OB_HOUR_KPI_RPT
WHERE DAY_ID = '${BUSINESSDATE}' ::DATE
AND KPI_GROUP NOT IN ('Total Gross add','Total Revenue','Individual Topping Revenue','Total Topping Revenue','Individual Revenue')
GROUP BY 1,3,4,5
) AS TRNF
) AS PIVOT
GROUP BY 1,2,3,4,5,6,7
) EXPORT_TXT
ORDER BY SEQ_KPI_GROUP,SEQ_KPI_TYPE;
"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9;
fi

    HTML_EMAIL=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${HTML_EMAIL}

    PRE_KPI_GROUP=""
    DAY_ID=$(echo `awk -F'|' '{print $1}' ${Output_file} | sort -u`)
    HOUR_ID=$(echo `awk -F'|' '{print $2}' ${Output_file} | sort -u`)

# Create HTML for send e-mail
(
    echo "<html>"
    echo "<head>"
    echo "</head>"
    echo "<body>"
    echo ""
    echo "<strong>Data as of ${DAY_ID} ${HOUR_ID}</strong>"
    echo "<br/><br/>"
    echo ""
    echo "<table style=\"border: 1px solid black; border-collapse: collapse; width: 100%;\">"
    echo "<tr style=\"border: 1px solid black; border-collapse: collapse;\">"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">KPI</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">Nationwide</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">BMA-EAST</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">BMA-WEST</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">CW</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">E</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">N</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">NE-1</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">NE-2</th>"
    echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; width: 10%; height:5px;\">S</th>"
#   echo "<th style=\"border: 1px solid black; border-collapse: collapse; text-align: center; background-color: #D8D8D8; height:5px;\">Unknown</th>"
    echo "</tr>"

    while read xLine 
    do
    SUBR_TYPE=$(echo "${xLine}" | awk -F"|" '{print $3}')
    KPI_GROUP=$(echo "${xLine}" | awk -F"|" '{print $4}')

    if [ "${PRE_KPI_GROUP}" != "${KPI_GROUP}" ]
    then 
    echo "<tr style=\"border: 1px solid black; border-collapse: collapse;\">"
    echo "<td style=\"border: 1px solid black; border-collapse: collapse;\" colspan=\"10\">&nbsp;&nbsp;<b>${SUBR_TYPE} ${KPI_GROUP}</b></td>"
    echo "</tr>"
    fi

    echo ""
    echo "<tr style=\"border: 1px solid black; border-collapse: collapse;\">"
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: left;\">&nbsp;&nbsp;&nbsp;&nbsp;"$5"</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$6"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$7"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$8"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$9"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$10"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$11"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$12"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$13"&nbsp;</td>"}'
    echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$14"&nbsp;</td>"}'
#   echo "${xLine}" | awk -F"|" '{print "<td style=\"border: 1px solid black; border-collapse: collapse; text-align: right;\">"$15"&nbsp;</td>"}'
    echo "</tr>"

    PRE_KPI_GROUP=$(echo "${xLine}" | awk -F"|" '{print $4}')
    done < ${Output_file}

    echo "</table>"
    
#   echo "<br/>"
#   echo "<b>Formula</b>"
#   echo "<br/>"
#   echo "Today = Accumulated value of today from midnight to reporting time."
#   echo "<br/>"
#   echo "%DoD = %change of today vs yesterday from midnight to reporting time."
#   echo "<br/>"
#   echo "AVG = 30-day rolling average from midnight to reporting time."
#   echo "<br/><br/>"

    echo "</body>"
    echo "</html>"
	
) > ${HTML_EMAIL}

SUBJ_EMAIL=""
TO_EMAIL="Management Group <760fa9cb.telenorgroup.com@emea.teams.ms>"
#TO_EMAIL="HOURLY TEST <58fea590.telenorgroup.com@emea.teams.ms>"
BB_EMAIL=""

#-- Send Email Olny --#
mutt -e "set content_type=text/html" -s "${SUBJ_EMAIL}" "${TO_EMAIL}" < ${HTML_EMAIL}

#-- Send Email and Attach File --#
#mutt  -e "set content_type=text/html" -s "${SUBJ_EMAIL}" -a "${hourly_kpi}" -- "${TO_EMAIL}" < ${HTML_EMAIL}

RETURN_CODE=$?

if [ "${RETURN_CODE}" -ne "0" ]
then
  iecho  "ERR: Send Mail FAIL" | tee -a ${LOGFILE}
  iecho  "ERR: Return code $RETURN_CODE"
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  return 9

else

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: See Variables Email (${OutboundLogPath}/Variables_${PROCESS_NAME}.txt)" | tee -a ${LOGFILE}
  iecho "INF: See HTML Email (${HTML_EMAIL})"| tee -a ${LOGFILE}
  iecho "INF: Send Mail OK" | tee -a ${LOGFILE}
  #rm -f ${HTML_EMAIL}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

fi

#-- Eport Data HOURLY_REVENUE.csv --#
ExpQry=`echo "
SELECT 'DAY_ID,HOUR_ID,ACCT_TYPE,ACCT_CLASS,SIM_TYPE,REGION,VALUE';

SELECT
TO_CHAR(DAY_ID,'DD/MM/YYYY')||','||HOUR_ID||','||ACCT_TYPE||','||ACCT_CLASS||','||SIM_TYPE||','||REGION||','||VALUE AS ''
FROM (
SELECT 
DAY_ID,
TRIM(TO_CHAR((HOUR_ID),'00D00')) AS HOUR_ID,
SUBR_TYPE AS ACCT_TYPE,
CASE WHEN  ACCT_CLASS_CD  = 'I' THEN 'Individual'
     WHEN  ACCT_CLASS_CD  = 'C' THEN 'Corporate'
     WHEN  ACCT_CLASS_CD  = 'S' THEN 'SME'
END AS ACCT_CLASS,
SIM_TYPE,
IFNULL(B.ZONE_EN, 'unknown') AS REGION,
SUM(AF_SHRE_REVN_AMNT) AS VALUE
FROM ${DB_AGG}.HOURLY_REVN_SUMMARY AS A
LEFT JOIN ( 
SELECT 
    ZONE_EN ,CLSTR_CD ,PROVINCE_CD AS PROVNC_CD ,AMPHUR_CD AS AMPHUR_CD ,TUMBON_CD AS TMBN_CD 
FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
AND ACCT_TYPE_CD = 0
) AS B
ON  A.PROVNC_CD = B.PROVNC_CD
AND A.AMPHUR_CD = B.AMPHUR_CD
AND A.TMBN_CD   = B.TMBN_CD
WHERE A.SRVC_TYPE_GRUP IN ('PayGo' , 'Charge', 'Other')
AND ((A.DAY_ID BETWEEN DATE'${BUSINESSDATE}' -60 AND DATE'${BUSINESSDATE}' -1)
OR (A.DAY_ID = DATE'${BUSINESSDATE}' AND A.HOUR_ID <= ${HOUR_ID}))
GROUP BY 1,2,3,4,5,6
) AS HOURLY_REVENUE
ORDER BY DAY_ID DESC,HOUR_ID DESC,ACCT_TYPE,ACCT_CLASS,REGION,SIM_TYPE;
"`
# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${HOURLY_REVENUE}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?
 TOTAL_ROWS=${ACTIVITY_COUNT}
 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#-- Eport Data HOURLY_GA.csv --#
ExpQry=`echo "
SELECT 'DAY_ID,HOUR_ID,ACCT_TYPE,ACCT_CLASS,SIM_TYPE,REGION,VALUE';

SELECT
TO_CHAR(DAY_ID,'DD/MM/YYYY')||','||HOUR_ID||','||ACCT_TYPE||','||ACCT_CLASS||','||SIM_TYPE||','||REGION||','||VALUE AS ''
FROM (
SELECT
 DAY_ID
,TRIM(TO_CHAR((HOUR_ID),'00D00')) AS HOUR_ID
,CASE WHEN A.ACCT_TYPE_CD = 0 THEN 'Prepaid'
      WHEN A.ACCT_TYPE_CD = 1 THEN 'Postpaid'
 END AS ACCT_TYPE
,CASE WHEN  ACCT_CLASS_CD  = 'I' THEN 'Individual'
     WHEN  ACCT_CLASS_CD  = 'C' THEN 'Corporate'
     WHEN  ACCT_CLASS_CD  = 'S' THEN 'SME'
END AS ACCT_CLASS
,CASE WHEN (UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%TOUR%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE ' %HOLIDAY%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%TOURGUIDE%'
           ) THEN 'Tourist SIM'
      WHEN (UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%MM%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%MYANMAR%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%'
           ) THEN 'Migrant SIM'
      WHEN UPPER(A.SIM_SPCL_TYPE_CD) IN ('D21', 'D22', 'D23') THEN 'Migrant SIM' /* -- myanmar */
      WHEN UPPER(B.SIM_SPCL_TYPE_NM) LIKE ('%LAO%') THEN  'Migrant SIM'
      WHEN (UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%CM%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%CAMBODIA%'
        OR  UPPER(B.SIM_SPCL_TYPE_NM) LIKE '%KHMER%'
           ) THEN 'Migrant SIM'
      ELSE 'Mass SIM'
 END AS SIM_TYPE
,IFNULL(C.ZONE_EN, 'unknown') AS REGION
,SUM(CASE WHEN A.ACCT_TYPE_CD = 0 THEN ZEROIFNULL(A.ACTVN)+ZEROIFNULL(A.PORT_IN) 
          WHEN A.ACCT_TYPE_CD = 1 THEN ZEROIFNULL(A.ACTVN)+ZEROIFNULL(A.PORT_IN)+ZEROIFNULL(A.PP2PO)
     END) AS VALUE
FROM  ${DB_AGG}.HOUR_NET_ADD AS A
LEFT  JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE AS B
ON    A.SIM_SPCL_TYPE_CD = B.SIM_SPCL_TYPE_CD
LEFT  JOIN ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP AS C
ON    A.PROVNC_CD = C.PROVINCE_CD
AND   A.AMPHUR_CD = C.AMPHUR_CD
AND   A.TMBN_CD   = C.TUMBON_CD
AND   A.ACCT_TYPE_CD  = C.ACCT_TYPE_CD
AND   CAST(C.REC_END_DT AS DATE) = DATE'9999-12-31'
WHERE (ZEROIFNULL(A.ACTVN) = 1 OR ZEROIFNULL(A.PORT_IN)  = 1 OR ( A.ACCT_TYPE_CD = 1  AND ZEROIFNULL(PP2PO) = 1))
AND ((A.DAY_ID BETWEEN DATE'${BUSINESSDATE}' -60 AND DATE'${BUSINESSDATE}' -1)
OR (A.DAY_ID = DATE'${BUSINESSDATE}' AND A.HOUR_ID <= ${HOUR_ID}))
GROUP BY 1,2,3,4,5,6
) AS HOURLY_GA
ORDER BY DAY_ID DESC,HOUR_ID DESC,ACCT_TYPE,ACCT_CLASS,REGION,SIM_TYPE;
"`
# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${HOURLY_GA}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?
 TOTAL_ROWS=${ACTIVITY_COUNT}
 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#-- Eport Data HOURLY_TOPPING.csv --#
ExpQry=`echo "
SELECT 'DAY_ID,HOUR_ID,ACCT_TYPE,ACCT_CLASS,SIM_TYPE,REGION,VALUE';

SELECT
TO_CHAR(DAY_ID,'DD/MM/YYYY')||','||HOUR_ID||','||ACCT_TYPE||','||ACCT_CLASS||','||SIM_TYPE||','||REGION||','||VALUE AS ''
FROM (
SELECT 
DAY_ID,
TRIM(TO_CHAR((HOUR_ID),'00D00')) AS HOUR_ID,
SUBR_TYPE AS ACCT_TYPE,
CASE WHEN  ACCT_CLASS_CD  = 'I' THEN 'Individual'
     WHEN  ACCT_CLASS_CD  = 'C' THEN 'Corporate'
     WHEN  ACCT_CLASS_CD  = 'S' THEN 'SME'
END AS ACCT_CLASS,
SIM_TYPE,
IFNULL(B.ZONE_EN, 'unknown') AS REGION, 
SUM(A.REVN_AMNT) AS VALUE 
FROM ${DB_AGG}.HOURLY_TOPPING_SUMMARY AS A
LEFT JOIN ( 
SELECT 
    ZONE_EN ,CLSTR_CD ,PROVINCE_CD AS PROVNC_CD ,AMPHUR_CD AS AMPHUR_CD ,TUMBON_CD AS TMBN_CD 
FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
AND ACCT_TYPE_CD = 0
) AS B
ON  A.PROVNC_CD = B.PROVNC_CD
AND A.AMPHUR_CD = B.AMPHUR_CD
AND A.TMBN_CD   = B.TMBN_CD
WHERE ((A.DAY_ID BETWEEN DATE'${BUSINESSDATE}' -60 AND DATE'${BUSINESSDATE}' -1)
OR (A.DAY_ID = DATE'${BUSINESSDATE}' AND A.HOUR_ID <= ${HOUR_ID}))
GROUP BY 1,2,3,4,5,6
) AS HOURLY_TOPPING
ORDER BY DAY_ID DESC,HOUR_ID DESC,ACCT_TYPE,ACCT_CLASS,REGION,SIM_TYPE;
"`
# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${HOURLY_TOPPING}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?
 TOTAL_ROWS=${ACTIVITY_COUNT}
 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi
