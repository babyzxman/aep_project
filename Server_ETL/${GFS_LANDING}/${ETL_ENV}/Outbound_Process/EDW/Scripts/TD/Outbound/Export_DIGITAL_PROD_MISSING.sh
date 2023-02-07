#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_DIGITAL_PROD_MISSING.sh
# AUTHOR                  : Sunisa N.
# CREATED DATE            : 2022-07-25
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
DATADATE=$(echo "${BUSINESSDATE}"|sed 's/-//g')

ExpQry=`echo "
SELECT	
       'MISSING_VALUE'||','||
       'MISSING_TYPE'||','||
       'SRC_NAME'
;	

SELECT COALESCE(CAST(MISSING_VALUE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(MISSING_TYPE AS VARCHAR(255)),'')||','||
       COALESCE(CAST(SRC_NM AS VARCHAR(255)),'')
FROM 
(
SELECT DISTINCT 
       DIGITAL_SRVC_ID  AS MISSING_VALUE
      ,'SERVICE_ID' AS MISSING_TYPE 
      ,'GAMING NATION' AS SRC_NM
FROM  ${DB_COMMON}.FINANCE_T_GAMING_DIGITAL_PROD_DAILY
WHERE DAY_ID BETWEEN DATE '${BUSINESSDATE}'-10 and DATE '${BUSINESSDATE}'
AND   DIGITAL_MWB_GRP IS NULL
AND   DIGITAL_SRVC_ID IS NOT NULL
AND   COALESCE(REC_DELETED_FLAG,0) = 0

UNION ALL
SELECT DISTINCT 
       DIGITAL_PROD_ID AS MISSING_VALUE
      ,'PRODUCT_ID' AS MISSING_TYPE
      ,'DPDP-SDP' AS SRC_NM
FROM  ${DB_COMMON}.FINANCE_T_SDP_DIGITAL_PROD_DAILY
WHERE DAY_ID BETWEEN DATE '${BUSINESSDATE}'-10 and DATE '${BUSINESSDATE}'
AND   DIGITAL_PROD IS NULL
AND   COALESCE(REC_DELETED_FLAG,0) = 0

UNION ALL
SELECT DISTINCT 
       BILLING_TARIFF_CD AS MISSING_VALUE
      ,'TARIFF_CODE' AS MISSING_TYPE
      ,'CDR 'AS SRC_NM
FROM  ${DB_COMMON}.FINANCE_T_USAGE_DIGITAL_PROD_DAILY
WHERE DAY_ID BETWEEN DATE '${BUSINESSDATE}'-10 and DATE '${BUSINESSDATE}'
AND   DIGITAL_PROD IS NULL
AND   SRVC_GRUP = 'USAGE'
AND   USG_SRVC_TYPE_CD NOT IN (1805,1828,1815,1816) /*RBT,VRBT*/
AND   BILLING_TARIFF_CD NOT IN ('-1')
AND   COALESCE(REC_DELETED_FLAG,0) = 0
) SRC ;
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

if [ ${TOTAL_ROWS} -gt 1 ]
then 
  #iecho "INF: Sending mail ..."
  # ======================================================== #
  # Send mail                                                #
  # ======================================================== #
  #mail_to="paradee.leelasettakul@dtac.co.th"
  #mail_cc="sunisa@intelligence.co.th"
  #mail_to="Ekapol@dtac.co.th; partomchai.tangnoi@dtac.co.th"
  mail_to="DPsupport@dtac.co.th"
  mail_cc="BIOperationSupportTeam@dtac.co.th; TechMDTACAEP@techmahindra.com"
  mail_subj="Master file Digital Product - Missing list as of ${DATADATE}"
  mutt -s "${mail_subj}" "${mail_to}" -a ${Output_file} -c "${mail_cc}" -b "vdsunisa@dtac.co.th" <  /dev/null
fi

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
