#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_LINEUSSD.sh
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2018-06-19
##################################################################################################
# CHANGED REVISION
# 2018-07-24 Khachornpop W. : Add CAST(CHARGED_DTTM AS DATE) = DATE'${BUSINESSDATE}'
##################################################################################################
#PDUVREDW --- ${TGTVDB}
#PDUVRCMN --- ${TODSDB}
#PDUVROLP --- ${OLPDB}
#PDUUVRMN --- ${TMPDB}
##################################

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


# ================================================================================== #
# Export Path Name: /DEV/EDW/OUTPUT/ESRVC                                            #
# Export File Name: YYYYMMDD_LINEUSSD_Summary.txt                                     #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

filenpath=$(dirname "${EXPORT_FILE_NAME}")
filename=${YYYYMM}_LINEUSSD_Summary.txt

EXPORT_FILE_NAME=${filenpath}/${filename}
FullFileName=${EXPORT_FILE_NAME}

ExpQry_D="
    SELECT  'D'
        ,CAST(GRP_AMNT AS DECIMAL(18,2)) AS UNIT_PRICE
        ,CAST(Abs(Sum(NO_OF_TRX)) AS INTEGER) AS QTY
        ,CAST(Sum(TTL_AMNT)AS DECIMAL(18,2)) AS CHARGED_AMNT
    FROM (
        SELECT ACTUALCHARGE
            ,ABS(ACTUALCHARGE) GRP_AMNT
            ,Sum(ACTUALCHARGE) TTL_AMNT
            ,Sum(CASE WHEN ACTUALCHARGE < 0 THEN -1 ELSE 1 END) AS NO_OF_TRX
        FROM ${TGTVDB}.OB_LINEUSSD_DETAIL
        WHERE (CAST(REC_START_DT AS DATE) BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
            AND CAST(CHARGED_DTTM AS DATE) <= DATE'${END_OF_MONTH}')
            OR (CAST(CHARGED_DTTM AS DATE) BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}')
        GROUP BY 1,2
    )x
    GROUP BY 1,2
    ORDER BY CAST(GRP_AMNT AS DECIMAL(18,2));

"
#==========================================================#
# Call FastExport Mode for Export data from Teradata table #
#==========================================================#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry_D}" -ef "${EXPORT_FILE_NAME}.01" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
DATAROWS=${ACTIVITY_COUNT}
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi

ExpQry_T="

SELECT  'T'
    ,CAST(Sum(ACTUALCHARGE) AS DECIMAL(18,2))
    ,CAST(Sum(SHARE_AMNT_DTAC)*1.07 AS DECIMAL(18,2))
    ,CAST(Sum(SHARE_AMNT_DTAC) AS DECIMAL(18,2))
    ,CAST(Sum(SHARE_AMNT_DTAC)*0.07 AS DECIMAL(18,2))
    ,CAST(Max(SHARE_RATE_DTAC)*100 AS DECIMAL(18,2))
    ,'7.00'
    ,CAST( Sum(ACTUALCHARGE)-Sum(SHARE_AMNT_DTAC)*1.07 AS DECIMAL(18,2))
    FROM ${TGTVDB}.OB_LINEUSSD_DETAIL
    WHERE (CAST(REC_START_DT AS DATE) BETWEEN  DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
        AND CAST(CHARGED_DTTM AS DATE) <= DATE'${END_OF_MONTH}')
        OR (CAST(CHARGED_DTTM AS DATE) BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}')
    GROUP BY 1,7;

"
#==========================================================#
# Call FastExport Mode for Export data from Teradata table #
#==========================================================#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry_T}" -ef "${EXPORT_FILE_NAME}.02" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
DATAROWS=$( expr ${DATAROWS:-0} + ${ACTIVITY_COUNT:-0} )

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi

cat ${EXPORT_FILE_NAME}.01 > ${EXPORT_FILE_NAME}
cat ${EXPORT_FILE_NAME}.02 >> ${EXPORT_FILE_NAME}
rm ${EXPORT_FILE_NAME}.0?

FILE_NAME=$(basename ${EXPORT_FILE_NAME})

ExpQry="
    SELECT '${FILE_NAME}'
        ,CASE WHEN COUNT(*) =0 then 0 else COUNT(*)+1 end
    FROM (

        SELECT  'D' a
            ,CAST(GRP_AMNT AS DECIMAL(18,2)) AS UNIT_PRICE
            ,CAST(Abs(Sum(NO_OF_TRX)) AS INTEGER) AS QTY
            ,CAST(Sum(TTL_AMNT)AS DECIMAL(18,2)) AS CHARGED_AMNT
        FROM (
            SELECT ACTUALCHARGE
                ,ABS(ACTUALCHARGE) GRP_AMNT
                ,Sum(ACTUALCHARGE) TTL_AMNT
                ,Sum(CASE WHEN ACTUALCHARGE < 0 THEN -1 ELSE 1 END) AS NO_OF_TRX
            FROM ${TGTVDB}.OB_LINEUSSD_DETAIL
            WHERE (CAST(REC_START_DT AS DATE) BETWEEN  DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
            AND CAST(CHARGED_DTTM AS DATE) <= DATE'${END_OF_MONTH}')
                OR (CAST(CHARGED_DTTM AS DATE) BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}')
            GROUP BY 1,2
        )x
        GROUP BY 1,2

    )X;
 "
syncpath=$(dirname "${EXPORT_FILE_NAME}")
syncname=${YYYYMM}_LINEUSSD_Summary.sync

#==========================================================#
# Call FastExport Mode for Export data from Teradata table #
#==========================================================#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${syncpath}/${syncname}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi
ACTIVITY_COUNT=${DATAROWS}
