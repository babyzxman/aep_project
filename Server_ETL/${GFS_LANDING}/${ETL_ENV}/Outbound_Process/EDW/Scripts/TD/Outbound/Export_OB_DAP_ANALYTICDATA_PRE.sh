#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2018-05-14
##################################################################################################
# CHANGED REVISION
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


# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/DTACAPP                            #
# Export File Name: OMR_AnalyticData_PRE_yyyymm.txt                                  #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"

FullFileName=""

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    FILE_NO="$(printf "%02d" ${SEQ})"
    EXPORT_FILE_NAME=${PathName}OMR_AnalyticData_PRE_${YYYYMM}_${FILE_NO}.txt
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    EXPORT_CTRL_FILE_NAME=${PathName}OMR_AnalyticData_PRE_${YYYYMM}_${FILE_NO}.sync

    #OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

    ExpQry="

        SELECT CAST(CUST_NUMB AS VARCHAR(30))
        , CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(30))
        , COALESCE(CAST(RETN_GRDE AS VARCHAR(1000)),'')
        , COALESCE(CAST(BEHV_SEG_NM AS VARCHAR(1000)),'')
        , COALESCE(TO_CHAR(CALL_DURN_PREV_1M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(CALL_DURN_PREV_2M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(CALL_DURN_AVG_3M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(ARPU_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(ARPU_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(ARPU_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TRIM( TO_CHAR(CAST(DATA_VOL_PREV_1M AS DECIMAL(18,2) ))),'')
        , COALESCE(TO_CHAR(DATA_VOL_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DATA_VOL_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(RFLL_AMT_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(RFLL_AMT_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(RFLL_AMT_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(NO_OF_RFLL_PREV_1M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(NO_OF_RFLL_PREV_2M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(NO_OF_RFLL_AVG_3M::DECIMAL(18,0)),'')
        , COALESCE(TO_CHAR(DOM_USG_AMT_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_USG_AMT_AVG_3M::DECIMAL(18,0)),'')
        , '${YYYY}-${MM}'
        FROM ${TGTVDB}.OB_MNTH_OMR_RETN
        WHERE MNTH_ID = '${YYYYMM}'
        AND MOD(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB)::INTEGER,10) = (${SEQ} - 1)
        AND ACCT_TYPE = 'Prepaid';
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"

    RETURN_CODE=$?
    TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ===========================================================#
    #                    Copy File				 #
    #    Export Path Name: /${TDENV}/EDW/OUTPUT/OUTBOUND/DTACAPP #
    # ===========================================================#
     #CP_PATH_NAME=${TDENV}/EDW/OUTPUT/OUTBOUND/DTACAPP
     #EDIT BY G_ABLE TEAM 
     CP_PATH_NAME=/gfs_landing1/OUTPUT/OUTBOUND/DTACAPP
     #CP_PATH_NAME=/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP
     CP_FILE_NAME=OMR_AnalyticData_PRE_${YYYYMM}_${FILE_NO}.txt
     cp  ${EXPORT_FILE_NAME}.tmp ${CP_PATH_NAME}/${CP_FILE_NAME}

    #if [ $? -ne 0 ]
    #then
    #   iecho "ERR: Copy file ${EXPORT_FILE_NAME}.tmp to ${CP_PATH_NAME}/${CP_FILE_NAME} failed" | tee -a ${LOGFILE} 
    #   iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    #   iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    # return 9
    #fi

    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
    else
       rm -f ${EXPORT_FILE_NAME}.tmp
       echo "OMR_AnalyticData_PRE_${YYYYMM}_${FILE_NO}.txt|${ACTIVITY_COUNT}" > ${EXPORT_CTRL_FILE_NAME}
    fi

     FullFileName="${FullFileName} ${EXPORT_CTRL_FILE_NAME}"

done
ACTIVITY_COUNT=${TOTAL_ROWS}

