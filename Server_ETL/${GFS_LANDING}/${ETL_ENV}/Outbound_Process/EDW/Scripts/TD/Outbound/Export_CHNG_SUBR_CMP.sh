#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CHNG_SUBR_CMP_D
# AUTHOR       : PARADEE L.
# CREATED DATE : 2015-02-23
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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

# ==================================================================== #
# Replace CURRDATE with current date                                   #
# Export File Name: EDWSiftChangeSubr_YYYYMMDD.csv                     #
# ==================================================================== #

CurrDate=`date +%Y%m%d`
FullFileName=`echo "${EXPORT_FILE_NAME}" | sed 's/CURRDATE/'${CurrDate}'/g'`


# Change SQL ###
#SELECT COALESCE(CAST(MSISDN AS VARCHAR(255)),'')||','||
#       COALESCE(CAST(SBSCRPN_START_DT AS VARCHAR(19)),'')
#FROM  ${OLPDB}.SBSCRPN_LOGIC AS SL
#JOIN  (SELECT DISTINCT SBSCRPN_STAT_RSN_NM
#       FROM   ${TXVDB}.SBSCRPN_STAT_RSN
#       WHERE  SBSCRPN_STAT_RSN_TYPE_CD NOT IN  ('234', '236', '237', '238', '239', '240', '241', '284')
#      ) AS SSR
#ON    SL.SWON_RSN = SSR.SBSCRPN_STAT_RSN_NM
#WHERE SL.SBSCRPN_START_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59' ;
ExpQry=`echo "
SELECT COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)),'')||','||
       COALESCE(CAST(SWOF_DT AS VARCHAR(19)),'')
FROM ${TODSDB}.SNP_SBSCRPN_PRP
WHERE SWOF_RSN_TYPE_CD NOT IN  ('12', '14','20') AND CAST(SWOF_DT AS DATE) = DATE'${BUSINESSDATE}' AND DAY_ID = DATE'${BUSINESSDATE}';
SELECT COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)),'')||','||
       COALESCE(CAST(SWOF_DT AS VARCHAR(19)),'')
FROM ${TODSDB}.SNP_SBSCRPN_POP
WHERE SWOF_RSN_TYPE_CD NOT IN  ('12', '14','20') AND CAST(SWOF_DT AS DATE) = DATE'${BUSINESSDATE}' AND DAY_ID = DATE'${BUSINESSDATE}';

"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

OutFileName=`basename "${FullFileName}"`

return 0

