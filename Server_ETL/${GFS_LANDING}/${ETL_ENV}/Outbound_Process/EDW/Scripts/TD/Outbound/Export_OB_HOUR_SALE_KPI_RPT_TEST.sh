#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_Export_OB_HOUR_SALE_KPI_RPT.sh.sh
# AUTHOR                  : Sunisa N.
# CREATED DATE            : 2021-08-26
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

##################################################################################################
#-- Check Validity Source
##################################################################################################

Validate_file="${OutboundLogPath}/Notify_Check_${PROCESS_NAME}.tmp"

##################################################################################################
#-- Check hour running is match
##################################################################################################
ValidateQry=`echo "
SELECT DAY_ID||'|'||HOUR_ID||'|'||HOUR_CK
FROM (
SELECT
      TO_CHAR(DAY_ID,'DD/MM/YYYY') AS DAY_ID
     ,HOUR(NOW()) AS HOUR_CK
     ,TRIM(TO_CHAR(MAX(HOUR_ID),'99')) AS HOUR_ID
FROM  ${DB_AGG}.OB_HOUR_SALE_KPI_RPT
WHERE DAY_ID = '${BUSINESSDATE}' ::DATE
GROUP BY 1,2
) A
WHERE (HOUR_CK IN (10,11)  AND HOUR_ID = 10)
OR (HOUR_CK IN (12,13,14)  AND HOUR_ID = 12)
OR (HOUR_CK IN (15,16,17)  AND HOUR_ID = 15)
OR (HOUR_CK IN (18,19,20)  AND HOUR_ID = 18)
OR (HOUR_CK IN (20,21,22,23)  AND HOUR_ID = 20)
;
"`
#echo "${ValidateQry}"
# ======================================================== #
# Call Bteq Mode for Export data from vertica table        #
# ======================================================== #
 . ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidateQry}" -ef "${Validate_file}" -lf "${LOG_FILE_EXPORT}"
if [ $? -ne 0 ]
then
    iecho "ERR: Validate data Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

if [ ! -s ${Validate_file} ]
then
    iecho "INF: Process time out" | tee -a ${LOGFILE}
    rm -f ${Validate_file}
    return 0
fi

if [ -s ${Output_file} ]
then
  MaxHour=`awk -F"|" '{print $2}' ${Validate_file}`
  LastHour=`awk -F"|" '{print substr($2,1,2)}' ${Output_file}|sort -u`
  if [ ${MaxHour} -eq ${LastHour} ]
  then
    iecho "INF: Round ${MaxHour} has already run with success" | tee -a ${LOGFILE}
    return 0;
  fi
fi

rm -f ${Output_file} ${Validate_file}

ExpQry=`echo "
SELECT 
      TO_CHAR(CFG.DAY_ID,'DD/MM/YYYY')||'|'||
      TO_CHAR(CFG.HOUR_ID,'FM09')||'|'||
      CFG.RPT_TYPE||'|'||
      CFG.RPT_CATG||'|'||
      CFG.RPT_ROLE||'|'||
      CFG.RPT_GROUP||'|'||
      COALESCE(CFG.RPT_MAIL,'')||'|'||
      COALESCE(CFG.RPT_MOBILE,'')||'|'||
      '\"'||COALESCE(CASE WHEN GA.KPI_NAME = 'GA' THEN TRIM(TO_CHAR(COALESCE(GA.KPI_FTD_VALUE,0), '999G999G990')) END,'')||'\"'||'|'||
      '\"'||COALESCE(CASE WHEN AP_SUBR.KPI_NAME = 'AP (Sub)' THEN TRIM(TO_CHAR(COALESCE(AP_SUBR.KPI_FTD_VALUE,0), '999G999G990')) END,'')||'\"'||'|'||
      '\"'||COALESCE(CASE WHEN AP_AMNT.KPI_NAME = 'AP (THB)' THEN TRIM(TO_CHAR(COALESCE(AP_AMNT.KPI_FTD_VALUE,0), '999G999G990')) END,'')||'\"'||'|'||
      '\"'||COALESCE(CASE WHEN DAO.KPI_NAME = 'DAO' THEN TRIM(TO_CHAR(COALESCE(DAO.KPI_FTD_VALUE,0), '999G999G990')) END,'')||'\"'
      AS SMS_TEXT
FROM
(
SELECT
       DATE '${BUSINESSDATE}' AS DAY_ID
      ,MAX(GA.HOUR_ID) AS HOUR_ID
      ,CFG.RPT_TYPE
      ,CFG.RPT_ROLE
      ,CFG.RPT_CATG
      ,GA.RPT_GROUP
      ,GA.RPT_MOBILE
      ,GRP.GROUP_MAIL AS RPT_MAIL
FROM  ${OLPDB}.HOUR_SALE_KPI_CFG CFG
LEFT JOIN ${OLPDB}.OB_HOUR_SALE_KPI_RPT GA
ON    CFG.RPT_TYPE = GA.RPT_TYPE
AND   CFG.RPT_ROLE = GA.RPT_ROLE
AND   CFG.RPT_CATG = GA.RPT_CATG
AND   GA.DAY_ID = DATE '${BUSINESSDATE}'
LEFT  JOIN ( SELECT DISTINCT GROUP_NAME,GROUP_MAIL FROM ${OLPDB}.MANAGEMENT_SALE_PROF ) GRP
ON    GA.RPT_GROUP = GRP.GROUP_NAME
GROUP BY 1,3,4,5,6,7,8
) CFG
LEFT  JOIN ${OLPDB}.OB_HOUR_SALE_KPI_RPT GA
ON    CFG.DAY_ID = GA.DAY_ID
AND   CFG.HOUR_ID = GA.HOUR_ID
AND   CFG.RPT_TYPE = GA.RPT_TYPE
AND   CFG.RPT_CATG = GA.RPT_CATG
AND   CFG.RPT_ROLE = GA.RPT_ROLE
AND   CFG.RPT_GROUP = GA.RPT_GROUP
AND   COALESCE(CFG.RPT_MOBILE,'UNDEFINED') = COALESCE(GA.RPT_MOBILE,'UNDEFINED')
AND   GA.KPI_NAME = 'GA'
LEFT  JOIN ${OLPDB}.OB_HOUR_SALE_KPI_RPT AP_SUBR
ON    CFG.DAY_ID = AP_SUBR.DAY_ID
AND   CFG.HOUR_ID = AP_SUBR.HOUR_ID
AND   CFG.RPT_TYPE = AP_SUBR.RPT_TYPE
AND   CFG.RPT_CATG = AP_SUBR.RPT_CATG
AND   CFG.RPT_ROLE = AP_SUBR.RPT_ROLE
AND   CFG.RPT_GROUP = AP_SUBR.RPT_GROUP
AND   COALESCE(CFG.RPT_MOBILE,'UNDEFINED') = COALESCE(AP_SUBR.RPT_MOBILE,'UNDEFINED')
AND   AP_SUBR.KPI_NAME = 'AP (Sub)'
LEFT  JOIN ${OLPDB}.OB_HOUR_SALE_KPI_RPT AP_AMNT
ON    CFG.DAY_ID = AP_AMNT.DAY_ID
AND   CFG.HOUR_ID = AP_AMNT.HOUR_ID
AND   CFG.RPT_TYPE = AP_AMNT.RPT_TYPE
AND   CFG.RPT_CATG = AP_AMNT.RPT_CATG
AND   CFG.RPT_ROLE = AP_AMNT.RPT_ROLE
AND   CFG.RPT_GROUP = AP_AMNT.RPT_GROUP
AND   COALESCE(CFG.RPT_MOBILE,'UNDEFINED') = COALESCE(AP_AMNT.RPT_MOBILE,'UNDEFINED')
AND   AP_AMNT.KPI_NAME = 'AP (THB)'
LEFT  JOIN ${OLPDB}.OB_HOUR_SALE_KPI_RPT DAO
ON    CFG.DAY_ID = DAO.DAY_ID
AND   CFG.HOUR_ID = DAO.HOUR_ID
AND   CFG.RPT_TYPE = DAO.RPT_TYPE
AND   CFG.RPT_CATG = DAO.RPT_CATG
AND   CFG.RPT_ROLE = DAO.RPT_ROLE
AND   CFG.RPT_GROUP = DAO.RPT_GROUP
AND   COALESCE(CFG.RPT_MOBILE,'UNDEFINED') = COALESCE(DAO.RPT_MOBILE,'UNDEFINED')
AND   DAO.KPI_NAME = 'DAO'
WHERE CFG.RPT_GROUP IS NOT NULL
ORDER BY 
      CASE WHEN CFG.RPT_ROLE = 'SGM' THEN 1
           WHEN CFG.RPT_ROLE = 'RBH' THEN 2
           WHEN CFG.RPT_ROLE = 'Management1' THEN 3
           WHEN CFG.RPT_ROLE = 'ZBH' THEN 4
           WHEN CFG.RPT_ROLE = 'CBH' THEN 5
           WHEN CFG.RPT_ROLE = 'RSE' THEN 6
      END 
     ,CFG.RPT_GROUP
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
# Send mail                                                "
# ======================================================== #
#cat ${Output_file}
GroupList=`cat ${Output_file}|awk -F"|" '{print $6}'|uniq|grep .`

echo "${GroupList}"|\
while read grup_name
do
    iecho "INF: Send message to [${grup_name}]"
    atth_flag="N"
    atth_list=`awk -F"|" '($6=="'"${grup_name}"'") {print $0}' ${Output_file}`
    if [ `echo "${atth_list}"|wc -l` -gt 1 ]
    then
       atth_flag="Y"
       atth_hour=$(echo "${atth_list}"|cut -d'|' -f2|sort -u)
       atth_name=$(echo "${grup_name}"|sed 's/ /_/g')_sales_$(echo ${BUSINESSDATE}|sed s'/-//g')_${atth_hour}.csv
       atth_file=${OutboundLogPath}/${atth_name}

       #iecho "INF: Generate attach file ${atth_file} ..."
       echo "Mobile_no,GA,AP (Sub),AP (THB),DAO" > ${atth_file}
       awk -F"|" '($5=="RSE"&&$6=="'"${grup_name}"'") {print $0}' ${Output_file}|cut -d'|' -f8-12|sed 's/|/,/g'  >> ${atth_file}
       if [ $? -ne 0 ]
       then
         iecho "ERR: generate attach file fail"
       fi
       atth_list=$(echo "${atth_list}"|awk -F"|"  '($5!="RSE") {print $0}')
    fi

    mail_to=`echo "${atth_list}"|awk -F"|" '{print $7}'`
    #mail_subj="${grup_name}"
    mail_subj=""
    mail_html=${OutboundLogPath}/Mail_content_${PROCESS_NAME}_$(echo "${grup_name}"|sed 's/ /_/g').html

    cont_hedr=$(echo "${atth_list}"|awk -F"|" '{print $1" "$2":00 &lt;"$3"&gt; &lt;"$4"&gt;"}')
    cont_ga=$(echo "${atth_list}"|awk -F"|" '{print $9}'|sed 's/"//g')
    cont_aps=$(echo "${atth_list}"|awk -F"|" '{print $10}'|sed 's/"//g')
    cont_apa=$(echo "${atth_list}"|awk -F"|" '{print $11}'|sed 's/"//g')
    cont_dao=$(echo "${atth_list}"|awk -F"|" '{print $12}'|sed 's/"//g') 
    ( 
    echo "<html>"
    echo "<head>"
    echo "</head>"
    echo "<body>"
    echo ""
    echo "<strong>"
    echo "${cont_hedr}"
    echo "</strong>"
    echo "<br/><br/>"
    echo ""
    if [ "z${cont_ga}" != "z" ]; then; echo "GA = ${cont_ga}<br/>";fi;
    if [ "z${cont_aps}" != "z" ];then; echo "AP (Sub) = ${cont_aps}<br/>";fi;
    if [ "z${cont_apa}" != "z" ];then; echo "AP (THB) = ${cont_apa}<br/>";fi;
    if [ "z${cont_dao}" != "z" ];then; echo "DAO = ${cont_dao}<br/>";fi;
    echo ""
    echo "</body>"
    echo "</html>"
    echo ""
    ) > ${mail_html}

    #mail_to="sunisa@intelligence.co.th"
    atth_flag="N"
    send_retry=2
    send_time=1 
    mail_to="sunisa@intelligence.co.th"
    if [ ${atth_flag:-"N"} == "Y" ] 
    then
      while [ ${send_time} -le ${send_retry} ]
      do
        mutt -e "set content_type=text/html"  -s "${mail_subj}" "${mail_to}" -a ${atth_file} < ${mail_html}
        if [ $? -ne 0 ]
        then
          let send_time=send_time+1
          iecho "INF: retry [${sendtime}] ..."
        else 
          break
        fi
      done
    else
      while [ ${send_time} -le ${send_retry} ]
      do
        mutt -e "set content_type=text/html"  -s "${mail_subj}" "${mail_to}" < ${mail_html}
        if [ $? -ne 0 ]
        then
          let send_time=send_time+1
          iecho "INF: retry [${sendtime}] ..."
        else
          break
        fi
      done
    fi
    rm -f ${mail_html} ${atth_file}
    sleep 0.5
done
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
