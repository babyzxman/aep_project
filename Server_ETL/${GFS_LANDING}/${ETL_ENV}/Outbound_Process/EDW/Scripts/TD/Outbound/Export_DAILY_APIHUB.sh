#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_DAILY_APIHUB.sh
# DESCRIPTION      : Run Outbound for API Hub
# AUTHOR           : Sunisa N.
# CREATED DATE     : 2020-01-14
##################################################################################################
# CHANGED REVISION
# 2021-03-17 Anon Y.         SR14659 : Remove codition and Add column  
# 2022-07-05 Kanokwan R.     SR84830 : Modify codition column DOM_REV  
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
FROM ${MN_TGTVDB}.MN_MODEL_PP2PO_RPA
WHERE 1=1
--AND CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${MN_TGTVDB}.MN_MODEL_PP2PO_RPA)
AND '${BUSINESSDATE}'::DATE +2 BETWEEN EFFECTIVE_DT AND EXPIRED_DT
GROUP BY 1
HAVING COUNT(*) > 1;

-- .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidQry}" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
   iecho "ERR: Validate fail : MN_MODEL_PP2PO_RPA data is duplicate"                | tee -a ${LOGFILE}
   iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
   return 9
fi
rm -f ${FileTemp} ${LogFileTemp}

ValidQry="
SELECT SUBR_ID,COUNT(*)
FROM ${MN_TGTVDB}.MN_MODEL_MAIN_PKG_PO_RPA AS I
WHERE CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${MN_TGTVDB}.MN_MODEL_MAIN_PKG_PO_RPA)
GROUP BY 1
HAVING COUNT(*) > 1;

-- .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidQry}" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ $? -ne 0 ]
then
   iecho "ERR: Validate fail : MN_MODEL_MAIN_PKG_PO_RPA data is duplicate"                | tee -a ${LOGFILE}
   iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
   return 9
fi
rm -f ${FileTemp} ${LogFileTemp}


    # ================================================================================== #
    # Export Path Name: /PROD/EDW/OUTPUT/APIHUB                                          #
    # Export File Name: <YYYYMMDDD>_DAILY_APIHUB_Seqn.txt                                 #
    # ================================================================================== #
EXPORT_PATH_NAME=`dirname ${EXPORT_FILE_NAME}`
FullFileName=""
FilePrefix=`echo $(basename ${EXPORT_FILE_NAME})|cut -d . -f1`



  SCRIPT="

 DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAILY_APIHUB CASCADE;

  CREATE TABLE ${DB_STAGE}.VOL_DAILY_APIHUB AS (
    SELECT  
       CAST(SUBR.CUST_NUMB AS VARCHAR(100)) AS CUST_NUMB
    --,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR.SUBR_NUMB) AS VARCHAR(100)) AS SUBR_NUMB
      ,CAST(VoltageSecureAccess(SUBR.SUBR_NUMB USING PARAMETERS config_dfs_path='/voltagesecure/conf'::varchar(1024),format='AlphaNumeric') AS VARCHAR(100)) AS SUBR_NUMB
      ,COALESCE(CAST(P2P.COLOR_FLG AS VARCHAR(100)),'') AS COLOR_FLG
      ,COALESCE(CAST(P2P.CAMPAIGN_FLG AS VARCHAR(100)),'') AS CAMPAIGN_FLG
      ,COALESCE(CAST(PKG.INFO_C_FL AS VARCHAR(100)),'') AS INFO_C_FL 
      ,COALESCE(CAST(PKG.INFO_R_FL AS VARCHAR(100)),'') AS INFO_R_FL
      ,COALESCE(CAST((DATE '${BUSINESSDATE}' - CAST(COALESCE(DSP.FIRST_SWTCH_ON_DT,SUBR.SWON_DTTM) AS DATE)) + 2 AS VARCHAR(100)),'0')  AS SWTCH_ON_DT
      ,COALESCE(CAST(TDD.SGMT_CODE AS VARCHAR(100)),'') AS SGMT_CODE
--      ,COALESCE(to_char(BLL.DOM_AVG3_REVN_AMT::DECIMAL(18,2),'FM9999999999999999999.99'),'0.00') AS DOM_AVG3_REVN_AMT
      ,COALESCE(to_char(PKG.DOM_REV::DECIMAL(18,2),'FM9999999999999999999.99'),to_char(P2P.DOM_REV_MNTH_AVG::DECIMAL(18,2)),'0.00') AS DOM_REV
    FROM
      ${TGTVDB}.ODS_CCB_CS_SUBR_PCN SUBR
      LEFT JOIN
          ${OLPDB}.SBSCRPN_LOGIC SL
          ON
              SUBR.CUST_NUMB     = SL.ACCT_ID
              AND SUBR.SUBR_NUMB = SL.MSISDN              
              AND DATE '${BUSINESSDATE}' BETWEEN SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT
      LEFT JOIN
          ${OLPDB}.DIM_SUBR_PROFL DSP
          ON
              SL.SUBR_ID = DSP.SUBR_ID
      LEFT JOIN
          (
              SELECT
                  ACCT_ID  ,
                  MSISDN   ,
                  COLOR_FLG,
                  CAMPAIGN_FLG,
				  DOM_REV_MNTH_AVG
              FROM
                  ${MN_TGTVDB}.MN_MODEL_PP2PO_RPA
              WHERE 1=1
                -- AND CAST(CRTD_DTTM AS DATE) = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${MN_TGTVDB}.MN_MODEL_PP2PO_RPA)
                AND '${BUSINESSDATE}'::DATE +2 BETWEEN EFFECTIVE_DT AND EXPIRED_DT
          )
          P2P
          ON
              SUBR.CUST_NUMB     = P2P.ACCT_ID
              AND SUBR.SUBR_NUMB = P2P.MSISDN
      LEFT JOIN
          (
              SELECT
                  ACCT_ID  ,
                  MSISDN   ,
                  INFO_C_FL,
                  INFO_R_FL,
                  DOM_REV
              FROM
                  ${MN_TGTVDB}.MN_MODEL_MAIN_PKG_PO_RPA
              WHERE
                  CAST(CRTD_DTTM AS DATE) = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${MN_TGTVDB}.MN_MODEL_MAIN_PKG_PO_RPA)
          )
          PKG
          ON
              SUBR.CUST_NUMB     = PKG.ACCT_ID
              AND SUBR.SUBR_NUMB = PKG.MSISDN
      LEFT JOIN
          (
              SELECT
                  ACCT_ID,
                  MSISDN ,
                  SGMT_CODE
              FROM
                  ${TGTVDB}.DAIL_TDD_SEGMENT
              WHERE DT = (SELECT MAX(DT) FROM ${TGTVDB}.DAIL_TDD_SEGMENT)
          )
          TDD
          ON
              SUBR.CUST_NUMB     = TDD.ACCT_ID
              AND SUBR.SUBR_NUMB = TDD.MSISDN
--      LEFT JOIN
--          (
--              SELECT *
--              FROM
--                  (
--                      SELECT
--                          BLL.SUBR_ID           ,
--                          BLL.DOM_AVG3_REVN_AMT ,
--                          ROW_NUMBER() OVER (PARTITION BY BLL.SUBR_ID ORDER BY
--                                             BLL.MNTH_ID DESC, BLL.DT DESC ) AS ROW_NUMB
--                      FROM
--                          ${OLPDB}.FCT_MNTH_BILL_SUBR AS BLL
--                  )
--                  T
--              WHERE
--                  T.ROW_NUMB=1
--          )
--          BLL
--          ON
--              SL.SUBR_ID = BLL.SUBR_ID
  WHERE
      SUBR.SUBR_STTS IN ('A','S')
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

  iconv -f ascii -t UTF-8 ${ExpFileName} > ${ExpFileName}.conv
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

  echo "$(date +'%Y%m%d%H%M%S') ${NewFile} ==> ${FileSize} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CtlFile}
  if [ $? -ne 0 ]
  then
    iecho "ERR: Generate control file ${CtlFile} failed" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
  else
    iconv -f ascii -t UTF-8 ${CtlFile} > ${CtlFile}.conv
    mv ${CtlFile}.conv ${CtlFile}
  fi
  FullFileName="${FullFileName} ${CtlFile}"
done

SCRIPT1="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAILY_APIHUB CASCADE;"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT1}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"
  
ACTIVITY_COUNT=${TOTAL_ROWS}
