#/*------------------------------------------------------------------------------
#-- Script Name    : Export_PP2PO_PROF_CMP_04.sql
#-- Description    : export file to "Pre2Post offer" send to CMP.
#-- Script Author  : Piyanat K.     
#-- Created Date   : 2017-12-13   : Q104512 OMR Pre to Post (Sunshine)  
#-- Change Log     : 2019-02-28   : SR318992 - Add condition MAX(CRTD_DTTM)
#--                  2019-03-04   : Q107755 Tuning Profile for CMP 
#--                                 Remove column PP2PO_SCORE_WO_DVC,PP2PO_SCORE_WO_DVC_ORDER,PP2PO_SCORE_DVC,PP2PO_SCORE_DVC_ORDER,
#--                                 OFFER_PCK_FEE_1,OFFER_PCK_FEE_2,OFFER_PCK_FEE_3,SEGMENT_TYPE,CRTD_BY,CRTD_DTTM
#--                : 2019-03-15   : Convert monthly process to daily process 
#--                : 2019-03-26   : SR321212 - Add column OFFER_CMPN_PCKGRP
#--                : 2021-07-01   : SR29913 - Request new PP2PO score for Pre to Post profile
#------------------------------------------------------------------------------*/
#-- Get Variable Parameter --#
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

# ======================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/CMP/ 	                           #
# Export File Name: PP2PO_PROF_CMP_YYYYMMDD_04.txt                              #
# ======================================================================== #
# :--GET RUN DATE
FileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.tmp"
LogFileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.log"
StrtOfMnth=`echo ${BUSINESSDATE}|awk -F'-' '{print $1"-"$2"-01"}'`

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT NVL(TRIM(CAST(GREG_MTH_ID as varchar))||'|'||CAST(TO_CHAR(GREG_DT_DT , 'YYYYMMDD')as varchar),'') FROM ${DB_AGG}.GEOG_CLDR WHERE GREG_DT_DT =  DATE '${StrtOfMnth}' -1 ;" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
    return 9
fi

G_MNTH=`cat ${FileTemp} | awk -F"|" '{print $1}'`
F_DATE=`cat ${FileTemp} | awk -F"|" '{print $2}'`
EXPORT_PATH_NAME=`dirname ${EXPORT_FILE_NAME}`
EXPORT_FILE_NAME=${EXPORT_PATH_NAME}/PP2PO_PROF_CMP_${F_DATE}_04.txt 
OutFileName=`basename ${EXPORT_FILE_NAME}`
FullFileName=${EXPORT_FILE_NAME}
#iFullLogName=${LOG_FILE_EXPORT}

rm -f ${FileTemp} ${LogFileTemp}

SCRIPT=`echo "

/*---------------------------------------------------------------------------------------------------- 
  PROCESS CHECK DATA 
-------------------------------------------------------------------------------------------------------*/
 
SELECT MNTH_ID 
FROM ${DB_MN}.MN_MODEL_PP2PO_RPA  
WHERE MOD(SUBR_ID , 10) = 4
AND  MNTH_ID = '${G_MNTH}'
GROUP BY 1  LIMIT 1
;

-- -- .IF ACTIVITYCOUNT = 0 THEN .remark 'Failure 9999 : MN_MODEL_PP2PO_RPA on ${G_MNTH}  Data transaction not available.'; .QUIT 8

/*---------------------------------------------------------------------------------------------------- 
  END PROCESS CHECK DATA 
-------------------------------------------------------------------------------------------------------*/
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
fi

 
ExpQry=`echo "

SELECT
    COALESCE(CAST(A.SUBR_ID AS VARCHAR (20)), '') || '|' ||
    COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN) AS VARCHAR (15)), '') || '|' ||
    COALESCE(CAST(A.ACCT_ID AS VARCHAR (20)), '') || '|' ||
    COALESCE(CAST((A.DOM_REV_MNTH_AVG) AS VARCHAR (18)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PACKAGE_GROUP1) AS VARCHAR (10)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PCKCD_1) AS VARCHAR (18)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PACKAGE_GROUP2) AS VARCHAR (10)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PCKCD_2) AS VARCHAR (18)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PACKAGE_GROUP3) AS VARCHAR (10)), '') || '|' ||
    COALESCE(CAST((A.OFFER_PCKCD_3) AS VARCHAR (18)), '') || '|' ||
    COALESCE(CAST((A.CAMPAIGN_FLG) AS VARCHAR (30)), '') || '|' ||
    COALESCE(CAST((A.OFFER_FLG) AS VARCHAR (30)), '') || '|' ||
    COALESCE(CAST((A.COLOR_FLG) AS VARCHAR (20)), '') || '|' ||
    COALESCE(CAST((A.MNTH_ID) AS VARCHAR (6)), '')  || '|' ||
    TO_CHAR(NOW(),'YYYY-MM-DD HH:MI:SS') || '|' ||
    COALESCE(CAST(A.OFFER_SS_PACKAGE_GROUP1 AS VARCHAR(10)),'-99')||';'||COALESCE(CAST(A.OFFER_SS_PACKAGE_GROUP2 AS VARCHAR(10)),'-99')||';'||COALESCE(CAST(A.OFFER_SS_PACKAGE_GROUP3 AS VARCHAR(10)),'-99')|| '|' ||
    COALESCE(CAST((A.MOU_ANYNET_AVG) AS VARCHAR (30)), '') || '|' ||
    COALESCE(CAST((A.MB_AVG) AS VARCHAR (30)), '') || '|' ||
    COALESCE(CAST((A.PP2PO_SCORE_WO_DVC_ORDER) AS VARCHAR (20)), '')
    AS TxT 
FROM ${DB_MN}.MN_MODEL_PP2PO_RPA AS A  
WHERE MOD(A.SUBR_ID , 10) = 4
AND A.MNTH_ID = '${G_MNTH}'
AND CAST(A.CRTD_DTTM AS DATE) = ( SELECT MAX(CAST(CRTD_DTTM AS DATE)) FROM ${DB_MN}.MN_MODEL_PP2PO_RPA )
 ;
 
  
"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}


if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi
#touch ${EXPORT_PATH_NAME}/LOG/PP2PO_PROF_CMP_${F_DATE}_04.log
