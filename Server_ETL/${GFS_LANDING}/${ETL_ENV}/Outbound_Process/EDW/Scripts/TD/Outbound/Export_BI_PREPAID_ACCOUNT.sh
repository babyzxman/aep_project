#!/bin/ksh 
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_DAIL_OB_PRP_REV_SUM.sh
#-- PROCESS_name : P_OB_DAIL_OB_PRP_REV_SUM_D
#-- DESCRIPTION : 
#-- AUTHOR        :  Kosin Y.
#-- CREATED DATE: 2020-06-15
#-- TARGET FILE PATH : /PROD/EDW/OUTPUT/GFA/RA/
#-- USAGE    
#--           DEOVREDW = ${TXVDB}
#--           DEIVRCCB = ${IMGVRDB}
#--           DEUVREDW = ${TGTVDB}
#--
#--OUTPUT 
#--           YYYYMMDDHHMMSS_BI_PREPAID_ACCOUNT.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2020-06-15  : Anon Y.   First creation
#----------------------------------------------------------------------------------------------------
#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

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
 
# ======================================================================== #
# Query for get data from database							      		   #
# ======================================================================== #
CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
ExpQry=`echo "  
SELECT
     COALESCE(TRIM(CAST(DAY_ID AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CATE_GRP AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CATE_TYPE AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(REPLACE(SUB_CATE_TYPE,CHR(65533),CHR(160)) AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CDR_TYPE AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(USG_SRVC_CD AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(REASON_CD AS VARCHAR(255))),'') 
    ,COALESCE(TRIM(CAST(CAST(NO_OF_TRNS AS INTEGER) AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CAST(EXCLD_VAT_AMNT AS DEC(18,2) ) AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CAST(VAT_AMNT AS DEC(18,2) ) AS VARCHAR(255))),'')
    ,COALESCE(TRIM(CAST(CAST(INCLD_VAT_AMNT AS DEC(18,2)) AS VARCHAR(255))),'')
FROM ${DB_AGG}.DAIL_OB_PRP_REV_SUM
WHERE DAY_ID =  DATE'${BUSINESSDATE}'
ORDER BY DAY_ID,CATE_GRP,CATE_TYPE,SUB_CATE_TYPE,CDR_TYPE
;"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  exit 8
fi

      #===========================================================#
      #   EXPORT_FILE_SYNC                                        #
      #===========================================================#
  YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
  MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
  DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
  YYYYMM="${YYYY}${MM}"
  YYYYMMDD="${YYYY}${MM}${DD}"
  
  FileSize=`ls -l ${EXPORT_FILE_NAME}|awk '{print $5}'`
  FILE_NAME_2=`ls -l ${EXPORT_FILE_NAME}|awk '{print $9}'|awk -F'/' '{print $7}'|awk -F'.txt' '{print $1}'`
  
  FullFileName2=${FullFileName} ${FILE_NAME_2}
  FullFileNameSync=$(echo "${FullFileName2}" | sed -e 's/\..*/.sync/g')
  
  #echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${FullFileName3}.sync
  echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${FullFileNameSync}

  RETURN_CODE2=$? 

if [ ${RETURN_CODE2} -ne 0 ]
  then
    iecho "ERR: Generate control file ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

   FullFileName="${FullFileName} ${FullFileNameSync}"