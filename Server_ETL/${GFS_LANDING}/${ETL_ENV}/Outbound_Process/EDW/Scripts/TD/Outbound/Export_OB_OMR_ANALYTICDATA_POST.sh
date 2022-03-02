#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2015-11-18
##################################################################################################
# CHANGED REVISION
# 2017-04-20 : Thanapol P. : change iconv from "-f TIS-620 -t UNICODE" (DOS) to "-f ISO885911 -t UTF16 (UNIX) with BOM refer IM237362
# 2017-06-29 : Khachornpop W. Q102770 OMR Retention enhancement add new columns
# 2018-06-27 : Maytavee J. Change SSH_HOSTNAME="10.94.9.26" to "nickel7"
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
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/CALLCENTER/                            #
# Export File Name: OMR_AnalyticData_POST_yyyymm.txt                                 #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"

FullFileName=""

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    FILE_NO="$(printf "%02d" ${SEQ})"
    EXPORT_FILE_NAME=${PathName}OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.txt
    EXPORT_CTRL_FILE_NAME=${PathName}OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.sync
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME} ${EXPORT_CTRL_FILE_NAME}"

    #OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

    ExpQry="
        SELECT CAST(CUST_NUMB AS VARCHAR(30))
        , CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(30))
        , COALESCE(CAST(RETN_GRDE AS VARCHAR(1000)),'')
        , COALESCE(CAST(BEHV_SEG_NM AS VARCHAR(1000)),'')
        , COALESCE(TO_CHAR(CALL_DURN_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(CALL_DURN_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(CALL_DURN_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(ARPU_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(ARPU_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(ARPU_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_PREV_1M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_PREV_2M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DOM_VC_MOU_AVG_3M::DECIMAL(18,2)),'')
        , COALESCE(TO_CHAR(DATA_VOL_PREV_1M::DECIMAL(18,2)),'')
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
        AND ACCT_TYPE = 'Postpaid';
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #

    ##for unicode supported version
    #SSH_HOSTNAME="10.94.9.26"   #NICKEL7
    SSH_HOSTNAME="nickel7"
    #SSH_HOSTNAME="10.89.88.205" #NICKEL17
    CURR_USR=$(ps -o user= -p $$ | awk '{print $1}')

    #scp  ${EXPORT_FILE_NAME}.tmp ${CURR_USR}@${SSH_HOSTNAME}:${PathName}
    xfile=$(file ${EXPORT_FILE_NAME}.tmp  | awk '{print $2}')
    iecho $xfile
    # Comment by G-Able disapble ssh remote command iconv to local iconver 2020-09-29
    # ssh ${CURR_USR}@${SSH_HOSTNAME} "iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}"
    #iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

    iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}.utf8
    iconv -f utf-8 -sc -t utf-16 ${EXPORT_FILE_NAME}.utf8 > ${EXPORT_FILE_NAME}
    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
       rm - ${EXPORT_FILE_NAME}.utf8
    else
       rm -f ${EXPORT_FILE_NAME}.tmp
       rm - ${EXPORT_FILE_NAME}.utf8
       echo "OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.txt|${ACTIVITY_COUNT}" > ${EXPORT_CTRL_FILE_NAME}
    fi
done
ACTIVITY_COUNT=${TOTAL_ROWS}
