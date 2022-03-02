#!/bin/ksh 
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_BI_DIM_PKG_D.sh
#-- PROCESS_name : P_OB_BI_DIM_PKG_D
#-- DESCRIPTION : 
#-- AUTHOR        :  Kosin Y.
#-- CREATED DATE: 2020-04-17
#-- TARGET FILE PATH : /PROD/EDW/OUTPUT/GFA
#-- USAGE    
#--           DEOVREDW = ${TXVDB}
#--           DEIVRCCB = ${IMGVRDB}
#--           DEUVREDW = ${TGTVDB}
#--
#--OUTPUT 
#--           DIMPKG_YYYYMMDD.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#-- 2020-04-17  : Anon Y.   First creation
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
# Query for get data from database					   #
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
 COALESCE(TO_CHAR(A.PKG_CD),'')
 ,COALESCE(TRIM(CAST(B.OFFR_ID  AS VARCHAR(255))),'')
 ,COALESCE(TO_CHAR(A.PKG_SRVC_BNDL_FLG),'')
 ,COALESCE(TO_CHAR(A.SRVC_TYPE),'')
 ,COALESCE(TO_CHAR(A.PKG_CAT),'')
 ,COALESCE(TRIM(CAST(CASE WHEN A.PACK_TYPE = 'M' THEN 'Main' ELSE 'Additional' END AS VARCHAR(255))),'')
FROM
(
SELECT 
 PKG_CD
 ,PKG_SRVC_BNDL_FLG
 ,SRVC_TYPE
 ,PKG_CAT
 ,'M' AS PACK_TYPE
FROM ${TGTVDB}.ODS_DEF_DIM_MAIN_PKG

-- Table ODS_DEF_DIM_PROD Obsolete
-- UNION ALL 

-- SELECT 
--  PKG_CD
--  ,PKG_SRVC_BNDL_FLG
--  ,SRVC_TYPE
--  ,PROD_CAT
--  ,'A' AS PACK_TYPE
-- FROM ${TGTVDB}.ODS_DEF_DIM_PROD
) AS A
-- LEFT JOIN  ${ODSVWDB}.CCB_CS_PKPL_PCN  AS B
LEFT JOIN  ${DB_BASE}.DWR_CCB_CS_PKPL_PCN  AS B
 ON A.PKG_CD = B.PACK_CODE ;
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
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

  FullFileNameSync=$(echo "${FullFileName}" | sed -e 's/\.txt/.sync/g')

# echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" >  ${TDENV}/EDW/OUTPUT/GFA/RA/DIM_PKG_${YYYYMMDD}.sync
  echo "$(date +'%Y%m%d%H%M%S') ${EXPORT_FILE_NAME} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" >  ${FullFileNameSync}
  
RETURN_CODE2=$? 

if [ ${RETURN_CODE2} -ne 0 ]
  then
    iecho "ERR: Generate control file ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

FullFileName="${FullFileName} ${FullFileNameSync}"
