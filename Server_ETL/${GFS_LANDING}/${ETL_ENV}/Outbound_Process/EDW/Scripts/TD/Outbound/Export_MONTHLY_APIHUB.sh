#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_MONTHLY_APIHUB.sh
# DESCRIPTION      : Run Outbound for API Hub
# AUTHOR           : Sunisa N.
# CREATED DATE     : 2020-01-14
##################################################################################################
# CHANGED REVISION
##################################################################################################

#-- Get Variable Parameter --#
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


#:-- Validate data --#
FileTemp="${OutboundLogPath}/Outbound_Validate_${PROCESS_NAME}.tmp"
LogFileTemp="${OutboundLogPath}/Outbound_Validate_${PROCESS_NAME}.log"

ValidQry="
SELECT SUBR_ID,COUNT(*)
FROM ${MN_TGTVDB}.MN_FIN_SCOR 
WHERE CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${MN_TGTVDB}.MN_FIN_SCOR )
GROUP BY 1
HAVING COUNT(*) > 1;

-- .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidQry}" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
   iecho "ERR: Validate fail : MN_FIN_SCOR data is duplicate"                | tee -a ${LOGFILE}
   iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
   return 9
fi
rm -f ${FileTemp} ${LogFileTemp}


    # ================================================================================== #
    # Export Path Name: /PROD/EDW/OUTPUT/APIHUB                                          #
    # Export File Name: <YYYYMMDDD>_DAILY_APIHUB_SEQ.txt                                 #
    # ================================================================================== #
EXPORT_PATH_NAME=`dirname ${EXPORT_FILE_NAME}`
FullFileName=""
FilePrefix=`echo $(basename ${EXPORT_FILE_NAME})|cut -d . -f1`

 SCRIPT="

 DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAILY_APIHUB CASCADE;

  CREATE TABLE ${DB_STAGE}.VOL_DAILY_APIHUB AS (
    SELECT 
        CAST(SUBR.CUST_NUMB AS VARCHAR(100)) AS CUST_NUMB
      , CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR.SUBR_NUMB) AS VARCHAR(100)) AS SUBR_NUMB
      , COALESCE(CAST(RETN.RETN_GRDE AS VARCHAR(100)),'') AS RETN_GRDE
      , COALESCE(CAST(RETN.BEHV_SEG_NM AS VARCHAR(100)),'') AS BEHV_SEG_NM
      , COALESCE(TO_CHAR(RETN.CALL_DURN_PREV_1M::DECIMAL(18,2) ),'0.00') AS CALL_DURN_PREV_1M
      , COALESCE(TO_CHAR(RETN.CALL_DURN_PREV_2M::DECIMAL(18,2) ),'0.00') AS CALL_DURN_PREV_2M
      , COALESCE(TO_CHAR(RETN.CALL_DURN_AVG_3M::DECIMAL(18,2) ),'0.00') AS CALL_DURN_AVG_3M
      , COALESCE(TO_CHAR(RETN.ARPU_PREV_1M::DECIMAL(18,2) ),'0.00') AS ARPU_PREV_1M
      , COALESCE(TO_CHAR(RETN.ARPU_PREV_2M::DECIMAL(18,2) ),'0.00') AS ARPU_PREV_2M
      , COALESCE(TO_CHAR(RETN.ARPU_AVG_3M::DECIMAL(18,2) ),'0.00') AS ARPU_AVG_3M
      , COALESCE(TO_CHAR(RETN.DOM_VC_MOU_PREV_1M::DECIMAL(18,2) ),'0.00') AS DOM_VC_MOU_PREV_1M
      , COALESCE(TO_CHAR(RETN.DOM_VC_MOU_PREV_2M::DECIMAL(18,2) ),'0.00') AS DOM_VC_MOU_PREV_2M
      , COALESCE(TO_CHAR(RETN.DOM_VC_MOU_AVG_3M::DECIMAL(18,2) ),'0.00') AS DOM_VC_MOU_AVG_3M
      , COALESCE(TO_CHAR(RETN.DATA_VOL_PREV_1M::DECIMAL(18,2) ),'0.00') AS DATA_VOL_PREV_1M
      , COALESCE(TO_CHAR(RETN.DATA_VOL_PREV_2M::DECIMAL(18,2) ),'0.00') AS DATA_VOL_PREV_2M
      , COALESCE(TO_CHAR(RETN.DATA_VOL_AVG_3M::DECIMAL(18,2) ),'0.00') AS DATA_VOL_AVG_3M
      , COALESCE(TO_CHAR(RETN.RFLL_AMT_PREV_1M::DECIMAL(18,2) ),'0.00') AS RFLL_AMT_PREV_1M
      , COALESCE(TO_CHAR(RETN.RFLL_AMT_PREV_2M::DECIMAL(18,2) ),'0.00') AS RFLL_AMT_PREV_2M
      , COALESCE(TO_CHAR(RETN.RFLL_AMT_AVG_3M::DECIMAL(18,2) ),'0.00') AS RFLL_AMT_AVG_3M
      --, COALESCE(TO_CHAR(RETN.DOM_USG_AMT_PREV_1M::DECIMAL(18,2) ),'0.00') AS DOM_USG_AMT_PREV_1M
      , COALESCE(CAST(RETN.MNTH_ID AS VARCHAR(100)),'') AS MNTH_ID
      , COALESCE(CAST(SCOR.SCORE_GROUP AS VARCHAR(100)),'') AS SCORE_GROUP
      , COALESCE(CAST(SMSP.MOST_USED_4W_REGION AS VARCHAR(100)),'') AS MOST_USED_4W_REGION
      , COALESCE(CAST(SMSP.MOST_USED_4W_PRVNC AS VARCHAR(100)),'') AS MOST_USED_4W_PRVNC
  FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN SUBR
  LEFT JOIN ${TGTVDB}.OB_MNTH_OMR_RETN RETN
  ON  SUBR.CUST_NUMB = RETN.CUST_NUMB
  AND SUBR.SUBR_NUMB = RETN.SUBR_NUMB
  AND RETN.MNTH_ID = ${G_MNTH}
  LEFT JOIN
  (
      SELECT MN_FIN_SCOR.CUST_NUMB CUST_NUMB
            ,TRIM(MN_FIN_SCOR.SUBR_NUMB) SUBR_NUMB
            ,TRIM(MN_FIN_SCOR.SCORE_GROUP) SCORE_GROUP
      FROM ${MN_TGTVDB}.MN_FIN_SCOR MN_FIN_SCOR 
      LEFT JOIN ${TGTVDB}.ODS_CCB_CS_CUST CS_CUST 
      ON MN_FIN_SCOR.CUST_NUMB = CS_CUST.CUST_NUMB
      LEFT JOIN 
      ( SELECT DISTINCT BLCS.BLCK_ID_NUMB
        FROM ${TGTVDB}.ODS_CCB_CS_BLCS BLCS
        WHERE COALESCE(UBKL_DTTM,TIMESTAMP'9999-12-31 23:59:59')  > CAST(CURRENT_DATE AS TIMESTAMP(0))
      ) BLCS
      ON  CS_CUST.ID_NUMB = BLCS.BLCK_ID_NUMB
      WHERE MN_FIN_SCOR.PREDICTED_FLAG = 'G'
      AND MN_FIN_SCOR.KEY_MNTH = ${G_MNTH}
      AND MN_FIN_SCOR.MODEL_TYPE = 'MICRO LOAN'
      AND MN_FIN_SCOR.SCORE_GROUP >= 0
      AND BLCS.BLCK_ID_NUMB  IS NULL
  ) SCOR
  ON  SUBR.CUST_NUMB = SCOR.CUST_NUMB
  AND SUBR.SUBR_NUMB = SCOR.SUBR_NUMB
  
  LEFT JOIN ${OLPDB}.SNP_MNTH_SUBR_PROFL SMSP 
  ON  SUBR.CUST_NUMB = SMSP.ACCT_ID
  AND SUBR.SUBR_NUMB = SMSP.MSISDN
  AND SMSP.MNTH_ID = ${G_MNTH}
  AND SMSP.SUBR_PROFL_TYPE = 'EOM'
  
  WHERE SUBR.SUBR_STTS IN ('A','S')
  );
"
    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

    if [ $? -ne 0 ]
    then
        iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
        return 9
    fi

# G-Able
# split seq
for Seqn in 0 1 2 3 4 5 6 7 8 9
do

    ExpQry="SELECT * 
            FROM  ${DB_STAGE}.VOL_DAILY_APIHUB
            WHERE 
            MOD(SUBR_NUMB::INT,10) = ${Seqn};"


  NewFile=${FilePrefix}_${Seqn}.txt 
  ExpFileName=${EXPORT_PATH_NAME}/${NewFile}
  FullFileName="${FullFileName} ${ExpFileName}"
      #==========================================================#
      # Call FastExport Mode for Export data from Teradata table #
      #==========================================================#
  . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${ExpFileName}" -lf "${LOG_FILE_EXPORT}"
  
  RETURN_CODE=$?
  TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
  if [ ${RETURN_CODE} -ne 0 ]
  then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
  fi

      #===========================================================#
      #   Convert File                                            #
      #===========================================================#

  #iconv -c -f ascii -t UTF-8 ${ExpFileName} > ${ExpFileName}.conv
  iconv -f iso-8859-11 -sc -t utf-8 ${ExpFileName} > ${ExpFileName}.conv
  if [ $? -ne 0 ]
  then
    iecho "ERR: Convert file ${ExpFileName} to UTF8 failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
  else
    mv ${ExpFileName}.conv ${ExpFileName} 
  fi
      #===========================================================#
      #   Generate control File                                   #
      #===========================================================#
  CtlFile=${EXPORT_PATH_NAME}/${FilePrefix}_${Seqn}.sync
  FileSize=`ls -l ${ExpFileName}|awk '{print $5}'`

   echo "${ExpFileName} : ${ACTIVITY_COUNT}"
   echo "$(date +'%Y%m%d%H%M%S') ${NewFile} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CtlFile}

  if [ $? -ne 0 ]
  then
    iecho "ERR: Generate control file ${CtlFile} failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
  #else
    #iconv -f ascii -t UTF-8 ${CtlFile} > ${CtlFile}.conv
    #mv ${CtlFile}.conv ${CtlFile}
  fi
  FullFileName="${FullFileName} ${CtlFile}"
done

SCRIPT1="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAILY_APIHUB CASCADE;"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT1}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"
  
ACTIVITY_COUNT=${TOTAL_ROWS}
