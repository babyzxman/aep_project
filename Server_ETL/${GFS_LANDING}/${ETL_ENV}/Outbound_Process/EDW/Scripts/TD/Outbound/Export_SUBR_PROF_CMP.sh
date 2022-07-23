#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_SUBR_PROF_CMP.sh
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2018-05-28
##################################################################################################
#  Change History:
#  Version      Changed By         Date            Descriptions
#  1.0          Watcharin Ko.      2021-10-07      Add column BAR_NET_FLAG
#  1.1          Maytavee J.        2022 03-28      Add column : DOB_TELENOR_SEGMENT , DOB_TELENOR_ACTV_30D_FLG , DOB_TELENOR_REV_LAST_30D , CCB_STATUS_CD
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
  LOG_FILE_EXPORT1=`echo "${LOG_FILE_EXPORT}.tmp"`
else
  Usage
  return 9
fi
#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/CMP/                                            #
# Export File Name: CMP_CMPGN_PROF_YYYYMMDD_[00-09].txt                         #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

FullFileName=""

#echo ${EXPORT_FILE_NAME}
#echo ${LOG_FILE_EXPORT}
#echo ${PathName}

outtmpcheck=${LOG_FILE_EXPORT}_tmp_check.$RANDOM.tmp

# Check Source Table ready
CHCKQRY=$(echo "SELECT SUBR_ID
FROM ${DB_AGG}.OB_CMP_PREPAID_PROF
WHERE BUSINESS_DATE = '${BUSINESSDATE}'
LIMIT 1
;
");

vsql -qtc "${CHCKQRY}" -o "${outtmpcheck}"

OUTPUTCHK=$(cat ${outtmpcheck} | awk '{print $1}')
rm -f ${outtmpcheck}

if [ "${OUTPUTCHK}" == "" ]
then
    echo "Not found data on ${DB_AGG}.OB_CMP_PREPAID_PROF, Business date: ${BUSINESSDATE}" | tee -a ${LOGFILE}
    echo "Please re-run Semantic process for this Outbound first." | tee -a ${LOGFILE}
    exit 4
fi


for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    FILE_NO="$(printf "%02d" ${SEQ})"
    OUTPUT_FILE_NAME=$(echo ${EXPORT_FILE_NAME%.txt}_${FILE_NO}.txt | sed "s/YYYYMMDD/${YYYYMMDD}/g")
    EXPORT_CTRL_FILE_NAME=$(echo ${OUTPUT_FILE_NAME%.txt}.sync)
    OUTPUT_LOG_FILE=$(echo ${LOG_FILE_EXPORT%.log}_${FILE_NO}.log | sed "s/YYYYMMDD/${YYYYMMDD}/g")
    FullFileName="${FullFileName} ${OUTPUT_FILE_NAME}"

    ExpQry=$(echo "
SELECT COALESCE(CAST(SUBR_ID AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(${DB_BASE}.SECUREACCESS('AlphaNumeric',MSISDN)) AS VARCHAR (15)), '') || '|' ||
       COALESCE(CAST(ACCT_ID AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(ACCT_CLASS_CD) AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST(TRIM(CASE WHEN SBSCRPN_CLASS_CD = 'N' THEN NULL ELSE SBSCRPN_CLASS_CD END) AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST(DOB AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(TRIM(SPCL_SEG_ID) AS VARCHAR (10)), '') || '|' ||
       COALESCE(CAST(CASE WHEN ACCT_TYPE_NM = 'PREPAID' THEN IN_STAT_CD::VARCHAR(2) WHEN ACCT_TYPE_NM = 'POSTPAID' THEN CCB_STAT_CD END AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST(TO_CHAR(FRST_SWTCH_ON_DT,'YYYY-MM-DD hh:mi:ss') AS VARCHAR (30)), '') || '|' ||
       COALESCE(CAST(TO_CHAR(SWTCH_ON_DT,'YYYY-MM-DD hh:mi:ss') AS VARCHAR (30)), '') || '|' ||
       COALESCE(CAST(SIM_SPCL_TYPE_CD AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(LAST_AOU_DAY AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(LAST_AOU_MNTH AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(PKG_CD) AS VARCHAR (10)), '') || '|' ||
       COALESCE(CAST(TRIM(PKG_GRP) AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(TRIM(DVC_TYPE) AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(TRIM(DVC_GRP) AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(TRIM(PREF_SMS_CNTC_LANG) AS VARCHAR (6)), '') || '|' ||
       COALESCE(CAST(TRIM(BAR_SMS_FLG) AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(BAR_PRMSG_FLG  ) AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST(TRIM(STG_SEG_CTRL_FLG) AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST(DATA_VOL_MB_L30D AS VARCHAR (50)), '') || '|' ||
       COALESCE(CAST(NO_ADDL_PKG_60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(PP_FRUAD_ID_FLG) AS VARCHAR (2)), '') || '|' ||
       COALESCE(CAST((AS_OF_DT) AS VARCHAR (15)), '') || '|' ||
       COALESCE(CAST(INCM_SLNT_DAY AS VARCHAR (255)), '') || '|' ||
       COALESCE(CAST(CMP_SWTCH_ON_DT AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(REVN_30D_BEF_SLNT AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(REVN_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(VC_REVN_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(DATA_REVN_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(COALESCE(ARPU_AVG_3M,0) AS VARCHAR (50)), '')|| '|' ||
       COALESCE(CAST(DATA_TOPPING_AMT_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(VC_TOPPING_AMT_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(COMBO_TOPPING_AMT_31T60D AS VARCHAR (20)), '') || '|' ||
       COALESCE(TRIM(SIM_SPCL_TYPE),'NA') || '|' ||
       COALESCE(CAST(TRIM(CASE WHEN UPPER(DVC_DUAL_SIM_CAPABLE) = 'YES' THEN 'Y' ELSE 'N' END) AS VARCHAR(1)), '') || '|' ||
       COALESCE(CAST(DATA_VOL_MB_L7D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(VC_ONNET_MOU_L30D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(VC_OFFNET_MOU_L30D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(DATA_VOL_MB_31T60D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(VC_ONNET_MOU_31T60D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(VC_OFFNET_MOU_31T60D AS VARCHAR(50)), '') || '|' ||
       COALESCE(CAST(TRIM(SWTC_ON_RSN_SRC_CD) AS VARCHAR (10)), '') || '|' ||
       COALESCE(CAST(TRIM(DTAC_RWRD_SEGMENT) AS VARCHAR (100)), '') || '|' ||
       COALESCE(CAST(DATA_REV_ACTV_DAY_L30D AS VARCHAR(10)), '') || '|' ||
       COALESCE(CAST(VC_REV_ACTV_DAY_L30D AS VARCHAR(10)), '') || '|' ||
       COALESCE(CAST(DATA_VC_REV_ACTV_L30D AS VARCHAR(10)), '') || '|' ||
       COALESCE(CAST(COALESCE(DATA_USG_AMT_L30D,0)+COALESCE(DATA_PKG_SBSCRPN_AMT_L30D,0) AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(COALESCE(VC_USG_AMT_L30D,0)+COALESCE(VC_PKG_SBSCRPN_AMT_L30D,0) AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(TRIM(TO_CHAR((CASE WHEN SBSCRPN_PKG_LATEST_ACTY_DT > SLNT_OUTG_LATEST_ACTY_DT THEN COALESCE(SBSCRPN_PKG_LATEST_ACTY_DT,FRST_SWTCH_ON_DT) ELSE COALESCE(SLNT_OUTG_LATEST_ACTY_DT,FRST_SWTCH_ON_DT) END)::DATE,'YYYY-MM-DD')) AS VARCHAR (30)), '') || '|' ||
       COALESCE(CAST(TRIM(CASE WHEN CNST_STTS = 'Consent' THEN 'Y'
                               WHEN CNST_STTS = 'Un-consent' THEN 'N'
                               ELSE 'N/A'
                          END) AS VARCHAR (30)), '') || '|' ||
       COALESCE(TRIM(EOC_SEGMENT)||'_'||TRIM(PKG_DISCOUNT_FLG),'') || '|' ||
       COALESCE(TRIM(CAST(EOC_DVC_PKG_END_DTTM AS VARCHAR (19))), '') || '|' ||
       COALESCE(TRIM(TO_CHAR(LONG_VALD_DATA_PKG_END_DT,'YYYY-MM-DD hh:mi:ss')),'') || '|' ||
       COALESCE(CAST(CASE WHEN UPPER(DVC_OS)    LIKE 'ANDROID%' THEN 'ANDROID'
                          WHEN UPPER(DVC_OS)    LIKE 'IOS%'     THEN 'IOS'
                          ELSE 'OTHER'
                     END AS VARCHAR(20)),'') || '|' ||
       COALESCE(CAST(TRIM(DVC_BRAND) AS VARCHAR(50)), '') || '|' ||
       COALESCE(TRIM(TO_CHAR(ACQUSITION_ELIG_END_DTTM,'YYYY-MM-DD hh:mi:ss')),'') || '|' ||
       COALESCE(CAST(LOAN_CR_LMT_AMT AS VARCHAR(50)), '0') || '|' ||
       COALESCE(TRIM(TO_CHAR(IN_CE_DTTM  ::TIMESTAMP(6),'YYYY-MM-DD hh:mi:ss')),'') || '|' ||
       COALESCE(TRIM(USE_JAIDEE_SERVICE_FLG), 'N')|| '|' ||
       '|' ||
       '|' ||
       COALESCE(CAST(TRIM(SOS_ELIGIBLE_FLG) AS VARCHAR (1)), '') || '|' ||
       COALESCE(CAST(AUTO_BORROW_FLG AS VARCHAR (20)), '') || '|' ||
       COALESCE(CAST(SLNT_OUTG_DAY_BF_NBTC10GB AS VARCHAR (10)), '-99') || '|' ||
       COALESCE(CAST(TRIM(DATA_REVN_LAST3M) AS VARCHAR (100)), '0;0;0') || '|' ||
       COALESCE(CAST(TRIM(NBTC_FREE10GB_RESULT_CD) AS VARCHAR (20)), '')|| '|' ||
       COALESCE(TRIM(CAST(TO_DATE(LATEST_FREE_JAKWAN_DT::VARCHAR(30), 'YYYY-MM-DD') AS VARCHAR (30))), '') || '|' ||
       COALESCE(CAST(TRIM(CONSENT_NONTELCO_SERVICE) AS VARCHAR (255)), '0') || '|' ||
       COALESCE(CAST(TRIM(LIFESTYLE_SEGMENT) AS VARCHAR (255)), '') || '|' ||
       COALESCE(CAST(TRIM(CAST(OUTG_ACTV_DAY_L30D AS VARCHAR(255))) AS VARCHAR (255)), '') || '|' ||
       COALESCE(CAST(TRIM(CAST(MAX_REFILL_AMT_L60D AS VARCHAR(255))) AS VARCHAR (255)), '') || '|' ||
       COALESCE(CAST(CMPGN_BANK_RFLL_CNT AS VARCHAR (38)), '0')|| '|' ||
       COALESCE(CAST(TRIM(AUTO_RCUR_SUSP_PKG_CD) AS VARCHAR (255)), '') || '|' ||
       COALESCE(CAST(TRIM(WINBACK_OFFER_CODE) AS VARCHAR (100)), '') || '|' ||
       COALESCE(TRIM(CAST(TO_DATE(SLNT_2WAY_LATEST_ACTY_DT::VARCHAR(30), 'YYYY-MM-DD') AS VARCHAR (30))), '') || '|' ||
       COALESCE(CAST(TRIM(TOPP_DROP_STOP_FLG) AS VARCHAR (1)), 'N') || '|' ||
       COALESCE(TRIM(TO_CHAR(MAX_LONG_VALD_DATA_COMBO_PKG_END_DT::TIMESTAMP(6),'YYYY-MM-DD hh:mi:ss')),'') || '|' ||
       COALESCE(CAST(TRIM(SWEET_HEART_FLAG) AS VARCHAR (1)), 'N') || '|' ||
       COALESCE(CAST(TRIM(BAR_NET_FLAG) AS VARCHAR (1)), 'N') || '|' ||
       COALESCE(CAST(TRIM(DOB_TELENOR_SEGMENT) AS VARCHAR (100)), 'Non-DOB') || '|' ||
       COALESCE(CAST(TRIM(CCB_STAT_CD) AS VARCHAR (50)), 'N') || '|' ||
       COALESCE(CAST(DOB_TELENOR_REV_LAST_30D AS VARCHAR (10)), '0') || '|' ||
       COALESCE(CAST(TRIM(CASE WHEN DOB_TELENOR_ACTV_30D_FLG = 1 THEN 'Y' ELSE 'N' END) AS VARCHAR (1)), 'N') 
       AS TxT
FROM ${DB_AGG}.OB_CMP_PREPAID_PROF
WHERE MOD(SUBR_ID,10) =  (${SEQ} - 1)
AND BUSINESS_DATE = '${BUSINESSDATE}'
;
");

    #==========================================================#
    # Call FastExport Mode for Export data from Teradata table #
    #==========================================================#
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${OUTPUT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

    RETURN_CODE=$?
    TOTAL_ROWS=$( expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )
    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    #===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/             #
    #===========================================================#
    #  CP_PATH_NAME=${TDENV}/EDW/OUTPUT/CMP
    # CP_PATH_NAME=${PathName}
    # CP_FILE_NAME=CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
    # cp  ${OUTPUT_FILE_NAME}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
    # rm -f ${OUTPUT_FILE_NAME}*.tmp
    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${OUTPUT_FILE_NAME}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
     return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${OUTPUT_FILE_NAME} >> $FileTempA
    chmod 775 ${OUTPUT_FILE_NAME}

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#
    #  CP_LOG_PATH=${TDENV}/EDW/OUTPUT/CMP/LOG
     CP_LOG_PATH=${PathName}LOG
    # CP_LOG_PATH=${PathName%/}
     CP_LOG_NAME=SUBR_PROF_CMP_${YYYYMMDD}_${FILE_NO}.log
     FILE_SIZE=`ls -l ${OUTPUT_FILE_NAME} | awk '{print $5}'`

     echo "$(date +'%Y%m%d%H%M%S') P_OB_CMP_POST_CMPGN_PROF_${FILE_NO}_D ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME} 

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

     chmod 775 ${CP_LOG_PATH}/${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}/${CP_LOG_NAME} >> $FileTempB

done

#cat ${FileTempB} >> ${FileTempA}

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`

rm -f ${FileTempA} ${FileTempB}

