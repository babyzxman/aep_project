#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Loan Credit Limit for CBS R24
# AUTHOR           : Nantana S.
# CREATED DATE     : 2025-02-24
##################################################################################################
# CHANGED REVISION
# - This Process run as of Business Date e.g. 
##################################################################################################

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

# echo "INPUT DATE = ${BUSINESSDATE}"

BD_MNTH=`echo ${BUSINESSDATE} | cut -c1-6`

#EDIT BY G-ABLE TEAM CHANGE PATH
# PathName=${TDENV}/EDW/OUTPUT/CBS_NEW/DAA/
# PathName=/gfs_landing1/OUTPUT/CBS_NEW/DAA/
# PathName=/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/
PathName=${OutFilePath}
FullFileName=""
# ======================================================================== #
# Query for get data from database                                                                           #
# ======================================================================== #
SCRIPT="
/*
CREATE LOCAL TEMP TABLE VOL_MNTH_CURR ON COMMIT PRESERVE ROWS  AS  (
SELECT SUBR_NUMB, SOS_MAX * 10000 AS SOS_MAX,A.OPERATION_MNTH,CUST_NUMB, A.PERIOD_STRT_DT, PERIOD_END_DT
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
WHERE OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',2) AS DATE ), 'YYYYMMDD') AS CHAR(6))
)
;

CREATE LOCAL TEMP TABLE VOL_MNTH_PREV ON COMMIT PRESERVE ROWS  AS  (
SELECT SUBR_NUMB, SOS_MAX * 10000 AS SOS_MAX, OPERATION_MNTH,CUST_NUMB,A.PERIOD_STRT_DT, PERIOD_END_DT
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
WHERE OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',1) AS DATE ), 'YYYYMMDD') AS CHAR(6))
)  
;

CREATE LOCAL TEMP TABLE MAX_PRERIOD
ON COMMIT PRESERVE ROWS AS (
SELECT PERIOD_STRT_DT,
OPERATION_MNTH,
COALESCE(CRTD_DTTM, PERIOD_STRT_DT) AS CRTD_DTTM
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
WHERE OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',2) AS DATE ), 'YYYYMMDD') AS CHAR(6))
LIMIT 1 OVER(PARTITION BY OPERATION_MNTH ORDER BY COALESCE(CRTD_DTTM, PERIOD_STRT_DT) DESC,PERIOD_STRT_DT DESC)
);*/

CREATE LOCAL TEMP TABLE VOL_MNTH_CURR ON COMMIT PRESERVE ROWS  AS  (
SELECT SUBR_ID, CURR_SBSCRPN_ID, CUST_NUMB, SUBR_NUMB, SOS_MAX * 10000 AS SOS_MAX,A.OPERATION_MNTH, A.PERIOD_STRT_DT, PERIOD_END_DT, COALESCE(A.CRTD_DTTM, '9999-12-31 23:59:59') AS CRTD_DTTM
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
--,MAX_PRERIOD AS B
WHERE A.OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',2) AS DATE ), 'YYYYMMDD') AS CHAR(6))
--  AND A.PERIOD_STRT_DT = B.PERIOD_STRT_DT
--  AND COALESCE(A.CRTD_DTTM, A.PERIOD_STRT_DT) = B.CRTD_DTTM
  AND ADD_MONTHS(DATE'${BUSINESSDATE}',2) BETWEEN A.PERIOD_STRT_DT AND A.PERIOD_END_DT
)
;

CREATE LOCAL TEMP TABLE VOL_MNTH_PREV ON COMMIT PRESERVE ROWS  AS  (
SELECT *
FROM (
--- Find last record in same operation month case 
SELECT  A.CURR_SBSCRPN_ID,
        A.SUBR_NUMB, 
        A.SOS_MAX * 10000 AS SOS_MAX, 
        A.OPERATION_MNTH,
        A.CUST_NUMB,
        A.PERIOD_STRT_DT, 
        A.PERIOD_END_DT,
		A.CRTD_DTTM
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
JOIN VOL_MNTH_CURR AS B
  ON A.CUST_NUMB = B.CUST_NUMB
 AND A.SUBR_NUMB = B.SUBR_NUMB
 AND A.CURR_SBSCRPN_ID = B.CURR_SBSCRPN_ID
WHERE A.OPERATION_MNTH = B.OPERATION_MNTH 
--  AND COALESCE(A.CRTD_DTTM, A.PERIOD_STRT_DT) < B.CRTD_DTTM
-- Cheeck current month
  and a.PERIOD_END_DT < b.PERIOD_END_DT					   
UNION 
--- Find last record from previous operation month case
SELECT  A.CURR_SBSCRPN_ID,
        A.SUBR_NUMB, 
        A.SOS_MAX * 10000 AS SOS_MAX,
        A.OPERATION_MNTH,
        A.CUST_NUMB,
        A.PERIOD_STRT_DT, 
        A.PERIOD_END_DT,
		A.CRTD_DTTM
FROM ${TMPDB}.MN_DAA_SPECIAL_OFFER AS A
JOIN VOL_MNTH_CURR AS B
  ON A.CUST_NUMB = B.CUST_NUMB
 AND A.SUBR_NUMB = B.SUBR_NUMB
 AND A.CURR_SBSCRPN_ID = B.CURR_SBSCRPN_ID
WHERE A.OPERATION_MNTH = TO_CHAR(ADD_MONTHS(TO_DATE(B.OPERATION_MNTH || '01','YYYYMMDDD'),-1),'YYYYMM')::INT
  AND COALESCE(A.CRTD_DTTM, A.PERIOD_STRT_DT) < B.CRTD_DTTM  
) A
LIMIT 1 OVER(PARTITION BY CURR_SBSCRPN_ID,CUST_NUMB, CUST_NUMB ORDER BY CRTD_DTTM DESC)
);

CREATE LOCAL TEMP TABLE VOL_LN_LM ON COMMIT PRESERVE ROWS  AS  (
SELECT ROW_NUMBER() OVER (ORDER BY CURR.SUBR_NUMB) ROW_NUM ,CURR.SUBR_NUMB, CURR.SOS_MAX,CURR.OPERATION_MNTH, COMP.COMP_CD
FROM VOL_MNTH_CURR AS CURR
--INNER JOIN ${TODSDB}.CURR_ACCOUNT_PRP AS COMP
INNER JOIN ${TODSDB}.CURR_SBSCRPN_PRP AS COMP
ON CURR.CUST_NUMB = COMP.ACCT_ID
AND CURR.CURR_SBSCRPN_ID = COMP.SBSCRPN_ID
AND CURR.SUBR_NUMB = COMP.MSISDN
LEFT JOIN VOL_MNTH_PREV AS PREV
ON CURR.SUBR_NUMB = PREV.SUBR_NUMB
AND CURR.CURR_SBSCRPN_ID = PREV.CURR_SBSCRPN_ID
WHERE CURR.SOS_MAX <> ZEROIFNULL(PREV.SOS_MAX)
AND COMP.COMP_CD = '20' --DTN
AND COMP.SBSCRPN_STAT_CD IN ('A','S')
)  
;
 
DROP TABLE IF EXISTS  ${STGDB}.VOL_MAX_LN_LM_TAB;

CREATE TABLE ${STGDB}.VOL_MAX_LN_LM_TAB AS SELECT *  FROM VOL_LN_LM;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/CBS_NEW/DAA/                                        #
# Export File Name: [DTAC|LoanLimit_YYYYMMDDHHMMSS_SerialNo.msg           #
# ================================================================================== #


# Delete all file of folder DAA before run data #

YYYYMMDD=`date +'%Y%m%d'`
YYYYMMDDHHMMSS=`date +'%Y%m%d%H%M%S'`

rm -f ${PathName}/*.*

MAX_REC=${PathName}MAX_ROW.txt

# =========================== #
#    MAX RECORDS OF COMPANY CODE #
# =========================== #

# FIXLINE for maximum number of record per file

let FIXLINE=50000

 MAX_REC_Q="
       SELECT CAST(COMP_CD AS VARCHAR(255))
             ,CAST(CAST(CEIL(MAX(row_num)/(${FIXLINE}*1.00)) AS INTEGER) AS VARCHAR(255)) MAX_ROW
         FROM  ${STGDB}.VOL_MAX_LN_LM_TAB
       WHERE OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',2) AS DATE ), 'YYYYMMDD') AS CHAR(6))
         GROUP BY COMP_CD
         ORDER BY COMP_CD
        ;
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${MAX_REC_Q}" -ef "${MAX_REC}" -lf "${LOG_FILE_EXPORT}"

    RETURN_CODE=$?
    TOTAL_ROWS=${ACTIVITY_COUNT}

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi
    
  if [ `cat ${MAX_REC} | wc -l` -eq "0" ]
  then iecho "ERR: NO DATA FOUND" | tee -a ${LOGFILE}
      return 1
  fi

    # ===================================== #
    # START LOOP FOR COMPANY_NAME = DTN     #
    # ===================================== #

MAX_ROWS_DTN=`tail -1 ${PathName}MAX_ROW.txt | awk -F'|' '{print $2}'`

let LOOPCNT=${MAX_ROWS_DTN}
let STARTLOOP=1
while [ ${STARTLOOP} -le ${LOOPCNT} ]
do

if [ ${STARTLOOP} -lt 10 ]; then
FILELOOP="0000"${STARTLOOP}
fi

if [ ${STARTLOOP} -ge 10 ] && [ ${STARTLOOP} -le 99 ]; then
FILELOOP="000"${STARTLOOP}
fi

if [ ${STARTLOOP} -ge 100 ] && [ ${STARTLOOP} -le 999 ]; then
FILELOOP="00"${STARTLOOP}
fi

if [ ${STARTLOOP} -ge 1000 ] && [ ${STARTLOOP} -le 9999 ]; then
FILELOOP="0"${STARTLOOP}
fi

if [ ${STARTLOOP} -ge 10000 ] && [ ${STARTLOOP} -le 99999 ]; then
FILELOOP=${STARTLOOP}
fi

    EXPORT_FILE_NAME=${PathName}LoanLimit_${YYYYMMDDHHMMSS}_${FILELOOP}.msg
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    
    ExpQry="
     SELECT TO_CHAR(TO_TIMESTAMP(OPERATION_MNTH, 'YYYYMM'), 'DDMMYYYYHH24MISS') AS StartTime
              ,CAST(NULL AS VARCHAR(255)) AS EndTime
			 ,CAST(DTDVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)) AS MSISDN
             ,CAST(SOS_MAX AS VARCHAR(255)) AS MAXLOANLIMIT             
             ,CAST(NULL AS VARCHAR(255)) AS Percentage
			 ,CAST(0 AS VARCHAR(255)) AS OpType
			 ,'' AS EndPipe
        FROM ${STGDB}.VOL_MAX_LN_LM_TAB
    
        WHERE ROW_NUM between (${STARTLOOP}-1)*${FIXLINE}+1 and ${STARTLOOP}*${FIXLINE}
    
        AND COMP_CD = 20
        AND OPERATION_MNTH = CAST(TO_CHAR(CAST(ADD_MONTHS(DATE'${BUSINESSDATE}',2) AS DATE ), 'YYYYMMDD') AS CHAR(6))
        ;
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"

    RETURN_CODE=$?
    TOTAL_ROWS=${ACTIVITY_COUNT}

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Write file as format                                     #
    # ======================================================== #

    echo ${ACTIVITY_COUNT}"|" > ${EXPORT_FILE_NAME}
    #echo "[BEGIN]" >> ${EXPORT_FILE_NAME}
    cat ${EXPORT_FILE_NAME}.tmp >> ${EXPORT_FILE_NAME}
    #echo "[END]" >> ${EXPORT_FILE_NAME}

    rm ${EXPORT_FILE_NAME}.tmp

    rm -f ${MAX_REC}

    let STARTLOOP=${STARTLOOP}+1

done

EXPORT_SYNCFILE_NAME_DTN=${PathName}LoanLimit_${YYYYMMDDHHMMSS}.log

FullFileName="${FullFileName} ${EXPORT_SYNCFILE_NAME_DTN}"

echo ${MAX_ROWS_DTN}"|" > ${EXPORT_SYNCFILE_NAME_DTN}
echo "[BEGIN]" >> ${EXPORT_SYNCFILE_NAME_DTN}

cd ${PathName}
ls -1 *DTN*${YYYYMMDD}*txt | sed 's/$/|/g' >> ${EXPORT_SYNCFILE_NAME_DTN}
echo "[END]" >> ${EXPORT_SYNCFILE_NAME_DTN}
cd -
