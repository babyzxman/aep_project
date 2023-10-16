#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_OB_DWO_MD_DATA_ROAMING.sh
# AUTHOR                  : Weerasak M.
# CREATED DATE            : 2022-11-15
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

#Validate_file="${OutboundLogPath}/Notify_Check_${PROCESS_NAME}.tmp"
#
#ValidateQry=`echo "
#SELECT GC.GREG_DT_DT
#FROM  ${DB_AGG}.GEOG_CLDR GC
#WHERE GC.GREG_DT_DT  BETWEEN LAST_DAY(ADD_MONTHS('${BUSINESSDATE}'::DATE,-1))+1 AND '${BUSINESSDATE}'::DATE
#AND   GC.GREG_DT_DT NOT IN ( SELECT FILE_DATE_P
#                             FROM ${DB_ODS}.DWO_MD_DATA_ROAMING
#                             WHERE FILE_DATE_P BETWEEN LAST_DAY(ADD_MONTHS('${BUSINESSDATE}'::DATE,-1))+1 AND '${BUSINESSDATE}'::DATE
#                             GROUP BY 1
#                           )
#;
#"`
#
#vsql -qtc "${ValidateQry}" -o "${Validate_file}"
#if [ $? -ne 0 ]
#then
#    iecho "ERR: Validate data Fail" | tee -a ${LOGFILE}
#    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
#    return 9
#fi
#
#ValidateCnt=$(wc -l ${Validate_file} | awk '{print $1}')
#if [ ${ValidateCnt} -gt 0 ]
#then
#    iecho "ERR: Source DWO_MD_DATA_ROAMING not ready. Not found data date : " | tee -a ${LOGFILE}
#    cat ${Validate_file} | tee -a ${LOGFILE}
#    rm -f ${Validate_file}
#    exit 4
#else
#    rm -f ${Validate_file}
#fi

ExpQry=`echo "
SELECT
	'Date'||','||
	'Up link (MB)'||','||
	'Down link (MB)'||','||
	'Total (MB)'
;	

SELECT
	CAST(DT AS VARCHAR(255))||','||
	CAST(UP_VOLUMN_MB AS VARCHAR(255))||','||
	CAST(DOWN_VOLUMN_MB AS VARCHAR(255))||','||
	CAST(TOTAL_MB AS VARCHAR(255))
FROM
(
 (
  SELECT
  		CAST(STRT_CALL_DTTM AS VARCHAR(255)) AS DT,
  		(SUM(UP_VOLUMN)/1048576)::NUMERIC(18,2) AS UP_VOLUMN_MB,
  		(SUM(DOWN_VOLUMN)/1048576)::NUMERIC(18,2) AS DOWN_VOLUMN_MB,
  		(SUM(UP_VOLUMN + DOWN_VOLUMN)/1048576)::NUMERIC(18,2) AS TOTAL_MB
  FROM ${DB_AGG}.DAIL_DTN_ROAM_TUC_SUMM
  WHERE CAST(STRT_CALL_DTTM AS VARCHAR(255))::DATE >= LAST_DAY(ADD_MONTHS('${BUSINESSDATE}',-1))+1
	AND CAST(STRT_CALL_DTTM AS VARCHAR(255))::DATE <= '${BUSINESSDATE}'
  	AND PLMN in ('52099','52019')
  GROUP BY DT
  ORDER BY DT
 )
UNION ALL
 (
  SELECT
  		'Total' AS DT,
  		SUM(UP_VOLUMN_MB) AS UP_VOLUMN_MB,
  		SUM(DOWN_VOLUMN_MB) AS DOWN_VOLUMN_MB,
  		SUM(TOTAL_MB) AS TOTAL_MB
  FROM
  (
	SELECT
			CAST(STRT_CALL_DTTM AS VARCHAR(255)) AS DT,
			(SUM(UP_VOLUMN)/1048576)::NUMERIC(18,2) AS UP_VOLUMN_MB,
			(SUM(DOWN_VOLUMN)/1048576)::NUMERIC(18,2) AS DOWN_VOLUMN_MB,
			(SUM(UP_VOLUMN + DOWN_VOLUMN)/1048576)::NUMERIC(18,2) AS TOTAL_MB
	FROM ${DB_AGG}.DAIL_DTN_ROAM_TUC_SUMM
	WHERE CAST(STRT_CALL_DTTM AS VARCHAR(255))::DATE >= LAST_DAY(ADD_MONTHS('${BUSINESSDATE}',-1))+1
		AND CAST(STRT_CALL_DTTM AS VARCHAR(255))::DATE <= '${BUSINESSDATE}'
		AND PLMN in ('52099','52019')
	GROUP BY DT
	ORDER BY DT
  ) AS TMP
 )
) AS TOTAL
ORDER BY DT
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
# Convert UTF                                              #
# ======================================================== #
#iconv -f iso-8859-11 -sc -t UTF-8 ${Output_file} > ${Output_file}.utf8
#iconv -f utf-8 -sc -t utf-16 ${Output_file}.utf8 > ${Output_file}.utf16
#mv ${Output_file}.utf16 ${Output_file}
#rm -f ${Output_file}.utf8

# ======================================================== #
# Send mail                                                #
# ======================================================== #
FIRSTDAY_BUSINESSDATE=`echo ${BUSINESSDATE} | cut -c1-8`'01'
mail_to="Kamolsiri.Pueksakorn@dtac.co.th; Sumates@dtac.co.th; sp00724980@dtac.co.th"
mail_subj="Domestic Roaming DTN-TUC [${FIRSTDAY_BUSINESSDATE} - ${BUSINESSDATE}]"
messagefile=${OutboundLogPath}/Mail_content_${PROGNAME}.txt
(
	echo "This email is generated by process \"${PROCESS_NAME}\""
) > ${messagefile}

echo ${messagefile}

mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -c "BIOneStopService@dtac.co.th; TechMDTACAEP@TechMahindra.com; FRA-RevenueAssurance@dtac.co.th" < ${messagefile}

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

