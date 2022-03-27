#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_ SUBR_STAT_D
# AUTHOR       : PAWITRA N.
# CREATED DATE : 2013-11-18
# USAGE        : Export_OB_SUBR_STAT.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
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

FullFileName=`echo "${EXPORT_FILE_NAME}"`

ExpQry=`echo "
SELECT F1,F2,F3,F4,F5,F6,F7,F8,F9,F10,F11
FROM (
    SELECT
      COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)),'')  AS F1
      ,COALESCE(CAST( COMP_CD  AS VARCHAR(255)),'') AS F2
      ,TO_CHAR(NVL(PREV_DTAC_SWON_DT,SWON_DT),'DD/MM/YYYY HH:MI:SS') AS F3
      ,COALESCE(TO_CHAR(CAST(COALESCE(SWON_DT) AS CHAR(50))::TIMESTAMP(0),'DD/MM/YYYY HH:MI:SS'),'') AS F4
      ,COALESCE(CAST(SWON_RSN_CD AS VARCHAR(255)),'') AS F5
      ,COALESCE(CAST(SWON_RSN_NM AS VARCHAR(255)),'') AS F6
      ,COALESCE(CAST(FRST_PKG_CD AS VARCHAR(255)),'') AS F7
      ,COALESCE(CAST(CURR_PKG_CD AS VARCHAR(255)),'') AS F8
      ,COALESCE(CAST(SBSCRPN_STAT_CD AS VARCHAR(255)),'') AS F9
      ,COALESCE(CAST(SBSCRPN_STAT_NM AS VARCHAR(255)),'') AS F10
      ,COALESCE(TO_CHAR(CAST(COALESCE(SBSCRPN_STAT_DT) AS CHAR(50))::TIMESTAMP(0),'DD/MM/YYYY HH:MI:SS'),'') AS F11
      ,ROW_NUMBER() OVER (PARTITION BY MSISDN  ORDER BY  
      CASE WHEN   SBSCRPN_STAT_CD IN ('A','S') THEN '1' ELSE '0' END DESC
      ) AS ROW_NUMB
    FROM  ${TODSDB}.SNP_SBSCRPN_PRP 
    WHERE  
    CAST(DAY_ID AS DATE) = DATE'${BUSINESSDATE}'
    AND   CAST((CASE WHEN  PREV_DTAC_SWON_DT IS NULL THEN SWON_DT  
    ELSE PREV_DTAC_SWON_DT END)
    AS DATE ) >= DATE'${BUSINESSDATE}'-62
    AND( CAST(SWON_DT AS DATE)  =  DATE'${BUSINESSDATE}'
    OR 
     CAST(SBSCRPN_STAT_DT AS DATE)  =  DATE'${BUSINESSDATE}' )

    -- QUALIFY ROW_NUMBER() OVER (PARTITION BY MSISDN  ORDER BY  
    -- CASE WHEN   SBSCRPN_STAT_CD IN ('A','S') THEN '1' ELSE '0' END DESC
    --  ) = 1 
    ) T
    WHERE T.ROW_NUMB=1
    ;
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
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
fi
