#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_OB_PTRO_POST_CMPGN_PROF.sh
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2022-03-01
##################################################################################################
# CHANGED REVISION
# 2022-05-31 Maytavee J.     Pelatro : Add New 3 Column : DOB_TELENOR_SEGMENT , DOB_TELENOR_ACTV_30D_FLG , BNPL_SEGMENT
# 2022-09-30 Kanokwan R.     Pelatro : Add New 2 Column : OFFER_GROUP , CORP_INDI_FLAG
# 2022-11-22 Weerasak M.     Pelatro : Add 4 New Column : OFFER_C_PKGGRP_4, OFFER_C_PKGGRP_5, OFFER_R_PKGGRP_4, OFFER_R_PKGGRP_5
# 2022-11-22 Naruebej H.     Pelatro : Add 4 New Column : OFFER_ONTOP_C_PKGCD_3, OFFER_ONTOP_C_PKGCD_4, OFFER_ONTOP_R_PKGCD_3, OFFER_ONTOP_R_PKGCD_4
# 2022-11-28 Kanokwan R.     Pelatro : Add New 1 Column : CONSENT_NONTELCO_AFFILIATE_STAT 
#                                    : Modify 1 column  : Change column CONSENT_NONTELCO_SERVICE to CONSENT_NONTELCO_DTAC_STAT
# 2023-02-13 Weerasak M.     Pelatro : Add 1 New Column : BAR_PROFILE
#                                    : Drop 11 Column : OFFER_C_PKGGRP_1, OFFER_C_PKGCD_1, SEGMENT_C_TYPE, MODEL_PKG_CD_1, OFFER_R_PKGGRP_1, OFFER_R_PKGCD_1, SEGMENT_R_TYPE, MODEL_PKG_CD_2, OFFER_ONTOP_C_PKGCD_1, NEXT_UPSELL_PKG_FLG, OFFER_ONTOP_R_PKGCD_1
# 2023-03-31 Weerasak M.     Pelatro : Add 6 New Column : OFFER_UP_PKGGRP_4, OFFER_UP_PKGGRP_5, BEST_SELLER_VC_1_PKGCD, BEST_SELLER_VC_2_PKGCD, BEST_SELLER_DATA_1_PKGCD, BEST_SELLER_DATA_2_PKGCD
# 2023-07-21 Naruebej H.     Pelatro : Add 2 new column : PROPENSITY_BUY and LIFESTYLE_SEGMENT_2
##################################################################################################
#PDUVREDW --- ${TGTVDB}
#PDUVRCMN --- ${TODSDB}
#PDUVROLP --- ${OLPDB}
#PDUVRMN --- ${TMPDB}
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
  LOG_FILE_EXPORT1=`echo "${LOG_FILE_EXPORT}.tmp"`
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/CMP/                                            #
# Export File Name: CMP_POST_CMPGN_PROF_YYYYMMDD_[00-09].txt                         #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

FullFileName=""
outtmpcheck=${LOG_FILE_EXPORT}_tmp_check.$RANDOM.tmp

# Check Source Table ready
CHCKQRY=$(echo "SELECT SUBR_ID
FROM ${DB_AGG}.OB_PTRO_CMP_POST_SUBR_PROF
WHERE BUSINESS_DATE = '${BUSINESSDATE}'
LIMIT 1
;
");

vsql -qtc "${CHCKQRY}" -o "${outtmpcheck}"

OUTPUTCHK=$(cat ${outtmpcheck} | awk '{print $1}')
rm -f ${outtmpcheck}

if [ "${OUTPUTCHK}" == "" ]
then
    echo "Not found data on ${DB_AGG}.OB_CMP_POSTPAID_PROF, Business date: ${BUSINESSDATE}" | tee -a ${LOGFILE}
    echo "Please re-run Semantic process for this Outbound first." | tee -a ${LOGFILE}
    exit 4
fi

#iecho "############################################################"
#iecho "Remove Existing Outbound file on Business Date: ${YYYYMMDD}."
# Remove existing Outbound file by BD
#ls -1 ${PathName}CMP_POST_CMPGN_PROF_${YYYYMMDD}*.txt ${PathName}LOG/CMP_POST_CMPGN_PROF_${YYYYMMDD}*.log |
#while read ob_file
#do
#    if [ "${ob_file}" != "" ]
#    then
#        echo "        ${ob_file}"
#        rm -f ${ob_file}
#    fi
#done

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    HHMMSS=$(date +'%H%M%S')
    FILE_NO="$(printf "%02d" ${SEQ})"
    EXPORT_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_POST_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.csv
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    EXPORT_CTRL_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_POST_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.sync

#    FILE_NO="$(printf "%02d" ${SEQ})"
#    EXPORT_FILE_NAME=${PathName}CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
#    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
#    EXPORT_CTRL_FILE_NAME=${PathName}CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.sync

    #OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

    ExpQry="
    SELECT
        A.SUBR_ID,
        A.MSISDN,
        A.ACCT_ID,
        A.MODEL_VC_QUOTA,
        A.MODEL_DATA_QUOTA_MB,
        A.DOM_REV,
        A.OVER_PACK_FL,
        A.MODEL_PKG_SEGMENT,
        A.SEGMENT_UP_TYPE,
        A.MODEL_PKG_CD,
        A.OFFER_UP_PKGGRP_1,
        A.OFFER_UP_PKGCD_1,
        A.OFFER_UP_PKGGRP_2,
        A.OFFER_UP_PKGCD_2,
        A.OFFER_UP_PKGGRP_3,
        A.OFFER_UP_PKGCD_3,
        A.MOST_BUY_VC_PKGCD,
        A.MOST_BUY_VC_PKG_TYPE,
        A.MOST_BUY_VC_WEIGHT,
        A.MOST_BUY_DATA_PKGCD,
        A.MOST_BUY_DATA_PKG_TYPE,
        A.MOST_BUY_DATA_WEIGHT,
        A.RECENT_BUY_VC_PKGCD,
        A.RECENT_BUY_VC_PKG_TYPE,
        A.RECENT_BUY_VC_WEIGHT,
        A.RECENT_BUY_DATA_PKGCD,
        A.RECENT_BUY_DATA_PKG_TYPE,
        A.RECENT_BUY_DATA_WEIGHT,
        A.MIN_VC_PRICE,
        A.MIN_VC_TOP_FEEPERDAY,
        A.MIN_VC_TOP_USGPERDAY,
        A.MIN_DATA_PRICE,
        A.MIN_DATA_TOP_FEEPERDAY,
        A.MIN_DATA_TOP_USGPERDAY_MB,
        A.MIN_DATA_TOP_USGPERDAY_MIN,
        A.MAX_VC_TOP_FEEPERMIN,
        A.MAX_DATA_TOP_FEEPERMB,
        A.SEGMENT_TYPE,
        A.PKG_FEE,
        A.SCORE_ORDER,
        A.USG_DATA_MB,
        A.UNBILL_DATA,
        A.MNTH1_ID,
        A.MNTH1_VC_DOM_MOU,
        A.MNTH1_DATA_VOL_DOM_MB,
        A.MNTH2_ID,
        A.MNTH2_VC_DOM_MOU,
        A.MNTH2_DATA_VOL_DOM_MB,
        A.MNTH3_ID,
        A.MNTH3_VC_DOM_MOU,
        A.MNTH3_DATA_VOL_DOM_MB,
        A.ACCT_CLASS_CD,
        A.SBSCRPN_CLASS_CD,
        A.STAT_CD,
        A.IMEI_RNG,
        A.PREF_SMS_CNTC_LANG,
        A.DW_LAST_UPDATE_TIME,
        A.CMP_SWTCH_ON_DT || ' 00:00:00',
        A.ACCT_LAST_INFO_DTTM || ' 00:00:00',
        A.DTAC_RWRD_SEGMENT,
        A.VC_PKG_FEE,
        A.DATA_PKG_FEE,
        A.INFO_C_FL,
        A.INFO_R_FL,
        A.OFFER_UPSS_PKGGRP_1,
        A.OFFER_UPSS_PKGGRP_2,
        A.SIM_SPCL_TYPE_CD,
        A.MIN_SMP_FEE,
        A.MIN_VOICE_FEE,
        A.MIN_DATA_FEE,
        A.VC_USAGE_BAND,
        A.DATA_USAGE_BAND,
        A.CONSENT_NONTELCO_DTAC_STAT,
        A.DIGITAL_PAYMENT_FLG,
        A.RECURRING_PAYMENT_FLG,
        A.LIFESTYLE_SEGMENT,
        A.FIRST_SWTCHON_DATE || ' 00:00:00',
        A.BIRTHDAY_DATE || ' 00:00:00',
        A.CREDIT_SCORE,
        A.OFFER_BUY_DVC_CARE_FLG,
        A.PO_FRAUD_FLG,
        A.BAR_CPA_FLG,
        A.PREFER_VALID,
        A.PREFER_VALID_DATA,
        A.PREFER_VALID_VC,
        A.SEGMENT_VC_TYPE,
        A.SEGMENT_DATA_TYPE,
        A.SWEET_HEART_FLAG,
        A.PO_ADV_CLOSE_FLAG,
        A.LATEST_SUSPEND_REASON_CODE_30D,
        A.BAR_CHNL_CD_LIST,
        A.UNBILL_CPA,
        A.DATA_SUBSCRIPTION_FAIL,
        A.VOICE_SUBSCRIPTION_FAIL,
        A.FFG_SUBSCRIPTION_FAIL,
        A.INSUR_SUBSCRIPTION_FAIL,
        A.LAST_DATE_LOG_ON_DTAC_APP,
        A.BUY_TOPPING_DTAC_APP,
        A.EVER_PRESS_CHK_BAL_30D,
        A.BILL_DAY,
        A.MOST_USED_PROVINCE,
        A.MOST_USED_AMPHUR,
        A.MOST_USED_TUMBON,
        A.REGION,
        A.MODEL_PKG_NM,
        A.DATA_VOL,
        A.VC_DUR,
        A.OFFER_C_PKGGRP_1,
        A.OFFER_C_PKGGRP_2,
        A.OFFER_C_PKGGRP_3,
        A.OFFER_ONTOP_C_PKGCD_1,
        A.OFFER_ONTOP_C_PKGCD_2,
        A.OFFER_R_PKGGRP_1,
        A.OFFER_R_PKGGRP_2,
        A.OFFER_R_PKGGRP_3,
        A.OFFER_ONTOP_R_PKGCD_1,
        A.OFFER_ONTOP_R_PKGCD_2,
        A.DOB_TELENOR_SEGMENT AS DOB_TELENOR_SEGMENT,
        A.DOB_TELENOR_ACTV_30D_FLG AS DOB_TELENOR_ACTV_30D_FLG,
        A.BNPL_SEGMENT AS BNPL_SEGMENT,
	A.OFFER_GROUP  AS OFFER_GROUP,
	A.CORP_INDI_FLAG AS CORP_INDI_FLAG,
        A.OFFER_C_PKGGRP_4,
        A.OFFER_C_PKGGRP_5,
        A.OFFER_R_PKGGRP_4,
        A.OFFER_R_PKGGRP_5,
        A.OFFER_ONTOP_C_PKGCD_3,
        A.OFFER_ONTOP_C_PKGCD_4,
        A.OFFER_ONTOP_R_PKGCD_3,
        A.OFFER_ONTOP_R_PKGCD_4,
        A.CONSENT_NONTELCO_AFFILIATE_STAT,
        A.BAR_PROFILE,
        A.OFFER_UP_PKGGRP_4,
        A.OFFER_UP_PKGGRP_5,
        A.BEST_SELLER_VC_1_PKGCD,
        A.BEST_SELLER_VC_2_PKGCD,
        A.BEST_SELLER_DATA_1_PKGCD,
        A.BEST_SELLER_DATA_2_PKGCD,
        A.LIFESTYLE_SEGMENT_2,
		    A.PROPENSITY_BUY,
        A.OFFER_PKGCD1,
        A.OFFER_PKGCD2,
        A.OFFER_PKGCD3,
        A.OFFER_PKGCD4,
        A.OFFER_PKGCD5,
        A.TOL_PACKAGE_GROUP,
        A.UNIVERSAL_CONTROL_FLAG,
		    A.PROB_DEVICE_CHANGE_RANK,
		    A.COUPON_HUB_MODEL_FLAG,
		    A.LIFESTYLE_SEGMENT_3
    FROM ${DB_AGG}.OB_PTRO_CMP_POST_SUBR_PROF AS A
    WHERE MOD(A.SUBR_ID::INT,10) = (${SEQ} - 1)
    AND BUSINESS_DATE = '${BUSINESSDATE}'::DATE
    ;"

    #==========================================================#
    # Call FastExport Mode for Export data from Teradata table #
    #==========================================================#
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"    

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
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=CMP_POST_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.csv
     cp  ${EXPORT_FILE_NAME}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     rm -f ${EXPORT_FILE_NAME}*.tmp
    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${EXPORT_FILE_NAME}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
     return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${CP_PATH_NAME}${CP_FILE_NAME} >> $FileTempA
    chmod 775 ${CP_PATH_NAME}${CP_FILE_NAME}

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#
    #  CP_LOG_PATH=${TDENV}/EDW/OUTPUT/CMP/LOG
     CP_LOG_PATH=${PathName}
    #echo "CP_LOG_PATH := ${CP_LOG_PATH}"
    # CP_LOG_PATH=${PathName%/}
     CP_LOG_NAME=CMP_POST_CMPGN_PROF_${YYYYMMDD}${HHMMSS}_${FILE_NO}.log
     FILE_SIZE=`ls -l ${CP_PATH_NAME}/${CP_FILE_NAME}|awk '{print $5}'`

     echo "$(date +'%Y%m%d%H%M%S') P_OB_PTRO_POST_CMPGN_PROF_${FILE_NO}_D ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775  ${CP_LOG_PATH}${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}${CP_LOG_NAME} >> $FileTempB

done

#Drop temp table

#SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#cat  ${FileTempB} >>  ${FileTempA}

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
#iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "file OB for Register"
#echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}

