#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_OB_HOURLY_SALE_KPI_MAIL.sh
# AUTHOR                  : Watcharin Ko.
# CREATED DATE            : 2021-08-20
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

BD_Year=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_Month=`echo ${BUSINESS_DATE} | cut -c6-7`
Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_file="${EXPORT_FILE_NAME}"
FullFileName="${EXPORT_FILE_NAME}"

rm -f ${Output_file}

ExpQry=`echo "
SELECT 
     TO_CHAR(DAY_ID,'DD/MM/YYYY') AS DAY_ID
    ,TRIM(TO_CHAR(MAX(HOURLY_ID),'99D00')) AS HOUR_ID
    ,TRIM(TO_CHAR(SUM(AF_SHRE_REVN_AMNT),'9G999G999G999G999G999D9999')) AS REV_AMT
FROM ${DB_AGG}.HOURLY_REVN_SUMMARY
WHERE DAY_ID = '${BUSINESSDATE}'
GROUP BY 1;
"`

ExpQry2=`echo "
SELECT 
     TO_CHAR(RPT.RPT_DT,'DD/MM/YYYY')||' '||TO_CHAR(RPT.RPT_HR,'FM09')||'.00'||'<'||RPT.RPT_TYPE||'> <'||RPT.RPT_CATG||'>'||
     COALESCE(CASE WHEN GA.RPT_KPI = 'GA' THEN '\nGA = '||TRIM(TO_CHAR(GA.RPT_KPI_VAL, '999,999,999')) END,'')||
     COALESCE(CASE WHEN AP_SUBR.RPT_KPI = 'AP (Sub)' THEN '\nAP (Sub) = '||TRIM(TO_CHAR(AP_SUBR.RPT_KPI_VAL, '999,999,999')) END,'')||
     COALESCE(CASE WHEN AP_AMNT.RPT_KPI = 'AP (THB)' THEN '\nAP (THB) = '||TRIM(TO_CHAR(AP_AMNT.RPT_KPI_VAL, '999,999,999')) END,'')||
     COALESCE(CASE WHEN DAO.RPT_KPI = 'DAO' THEN '\nDAO = '||TRIM(TO_CHAR(DAO.RPT_KPI_VAL, '999,999,999')) END,'')
FROM 
(
SELECT 
       DATE '2021-08-19' AS RPT_DT
      ,MAX(GA.RPT_HR) AS RPT_HR
      ,RPT.RPT_TYPE
      ,RPT.RPT_ROLE
      ,RPT.RPT_CATG
      ,GA.RPT_MOBILE_NUM 
FROM  ${DB_AGG}.HOUR_KPI_RPT_CFG RPT
FULL  JOIN ${DB_AGG}.OB_HOUR_SALE_KPI_RPT GA
ON    RPT.RPT_TYPE = GA.RPT_TYPE
AND   RPT.RPT_ROLE = GA.RPT_ROLE
AND   RPT.RPT_CATG = GA.RPT_CATG
AND   GA.RPT_DT = DATE '2021-08-19'
GROUP BY 1,3,4,5,6
) RPT
LEFT  JOIN ${DB_AGG}.OB_HOUR_SALE_KPI_RPT GA
ON    RPT.RPT_DT = GA.RPT_DT
AND   RPT.RPT_HR = GA.RPT_HR
AND   RPT.RPT_TYPE = GA.RPT_TYPE
AND   RPT.RPT_ROLE = GA.RPT_ROLE
AND   RPT.RPT_CATG = GA.RPT_CATG
AND   RPT.RPT_MOBILE_NUM = GA.RPT_MOBILE_NUM
AND   GA.RPT_KPI = 'GA'
LEFT  JOIN ${DB_AGG}.OB_HOUR_SALE_KPI_RPT AP_SUBR
ON    RPT.RPT_DT = AP_SUBR.RPT_DT
AND   RPT.RPT_HR = AP_SUBR.RPT_HR
AND   RPT.RPT_TYPE = AP_SUBR.RPT_TYPE
AND   RPT.RPT_ROLE = AP_SUBR.RPT_ROLE
AND   RPT.RPT_CATG = AP_SUBR.RPT_CATG
AND   RPT.RPT_MOBILE_NUM = AP_SUBR.RPT_MOBILE_NUM
AND   AP_SUBR.RPT_KPI = 'AP (Sub)'
LEFT  JOIN ${DB_AGG}.OB_HOUR_SALE_KPI_RPT AP_AMNT
ON    RPT.RPT_DT = AP_AMNT.RPT_DT
AND   RPT.RPT_HR = AP_AMNT.RPT_HR
AND   RPT.RPT_TYPE = AP_AMNT.RPT_TYPE
AND   RPT.RPT_ROLE = AP_AMNT.RPT_ROLE
AND   RPT.RPT_CATG = AP_AMNT.RPT_CATG
AND   RPT.RPT_MOBILE_NUM = AP_AMNT.RPT_MOBILE_NUM
AND   AP_AMNT.RPT_KPI = 'AP (THB)'
LEFT  JOIN ${DB_AGG}.OB_HOUR_SALE_KPI_RPT DAO
ON    RPT.RPT_DT = DAO.RPT_DT
AND   RPT.RPT_HR = DAO.RPT_HR
AND   RPT.RPT_TYPE = DAO.RPT_TYPE
AND   RPT.RPT_ROLE = DAO.RPT_ROLE
AND   RPT.RPT_CATG = DAO.RPT_CATG
AND   RPT.RPT_MOBILE_NUM = DAO.RPT_MOBILE_NUM
AND   DAO.RPT_KPI = 'DAO'
WHERE RPT.RPT_MOBILE_NUM IS NOT NULL
AND   RPT.RPT_ROLE = 'SGM'
LIMIT 1 OVER(PARTITION BY RPT.RPT_ROLE,RPT.RPT_CATG ORDER BY RPT.RPT_MOBILE_NUM);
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
  
#================ Email =====================
Output_file=/usr/home/aepuser/amp_mail.txt
DAY_ID=`awk -F'|' '{print $1}' ${Output_file}`
HOUR_ID=`awk -F'|' '{print $2}' ${Output_file}`
REV_AMT=`awk -F'|' '{print $3}' ${Output_file}`

HOUR_MAIL=`cat ${Output_file}`
echo ${HOUR_MAIL}
SUBJECT_MAIL="Total Prepaid Revenue : ${DAY_ID} As of ${HOUR_ID}"
SUBJECT_MAIL=""
#TO_MAIL="34b33768.telenorgroup.com@emea.teams.ms"
TO_MAIL="58fea590.telenorgroup.com@emea.teams.ms,02716855.telenorgroup.com@emea.teams.ms"
TO_MAIL1="58fea590.telenorgroup.com@emea.teams.ms"
TO_MAIL2="02716855.telenorgroup.com@emea.teams.ms"
#CC_MAIL="manthana.thongkam@dtac.co.th,porntips@dtac.co.th"
CC_MAIL="watcharin.kn@diserve.co.th"
MSG_MAIL=${OutboundLogPath}/SENDMAIL_${PROCESS_NAME}.temp

rm -f ${MSG_MAIL}
#echo "Total Prepaid Revenue : ${DAY_ID} As of ${HOUR_ID}" >> ${MSG_MAIL}
#echo "Revenue (THB) = ${REV_AMT}" >> ${MSG_MAIL}

printf "${HOUR_MAIL}" > ${MSG_MAIL}

mailx -s "${SUBJECT_MAIL}" "${TO_MAIL1}"  < "${MSG_MAIL}"
mailx -s "${SUBJECT_MAIL}" -b "${CC_MAIL}" "${TO_MAIL2}"  < "${MSG_MAIL}"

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
