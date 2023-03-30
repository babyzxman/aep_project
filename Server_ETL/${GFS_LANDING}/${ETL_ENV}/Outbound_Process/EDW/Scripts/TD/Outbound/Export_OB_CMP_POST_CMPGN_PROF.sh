#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_OB_CMP_POST_CMPGN_PROF.sh
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Maytavee J.
# CREATED DATE     : 2018-05-28
##################################################################################################
# CHANGED REVISION
# 2018-07-10 Maytavee J.     IM273908 : Add Condition UNBILL_CURR_DT <= UNBILL_END_DT and Change Schema Column
# 2018-08-07 Maytavee J.     SR293886 : Change field  from [MNTH1-3]_VC_ONNET_DOM_MOU to [MNTH1-3]_VC_DOM_MOU
# 2018-08_28 Watcharin Ko.   Q106793  : Promotion End Project : Add table 'MN_MODEL_NEWBIES_PO', 'MN_MODEL_PKG_END'
# 2018-09-13 Watcharin Ko.   IM278657 : Change column 'MODEL_PKG_GRP_CD' to 'MODEL_PKG_CD'
# 2018-10-16 Khachornpop W.  SR302228 : Change column 'DOM_REV' to get data from FCT_MNTH_BILL_SUBR
# 2018-11-30 Khachornpop W.  Q107615  : Modify main package offer of promo end model:
# 2019-02-15 Sunisa N.       Q107755  : Tuning Profile for CMP 
# 2019-10-29 Sasipa T.       SR339332 : Modify Postpaid Campaign Profile outbound
# 2019-11-04 Watcharin Ko.   SR339785 : Add Device OS
# 2019-11-12 Watcharin Ko.   SR340672 : SR340603 Add Device Brand & SIM Special Type
# 2019-11-12 Nattawut K.     SR341640 : Topping GoTravel : Model & SIFT Process - FUP
# 2019-12-18 Maytavee J.     SR343482 : Merge Table MN_MODEL_MAIN_PKG_PO , MN_MODEL_NEWBIES_PO , MN_MODEL_PKG_END , MN_MODEL_DOWNSELL_PO to MN_MODEL_MAIN_PKG_PO_RPA and Change Columns
# 2020-02-26 Nattawut K.     SR348824 : Add new 3 column MIN_SMP_FEE,MIN_VOICE_FEE,MIN_DATA_FEE
# 2020-05-13 Sunisa N.       SR356763 : Request 2 new postpaid subr profile to support new model NBA. State Recommend Main
# 2020-05-20 Sunisa N.       SRxxxxxx : Global consent - Add column CONSENT_NONTELCO_SERVICE 
# 2020-06-19 Naurebej H.     SR359204 : [Personalize Branding] - Add 8 empty columns on tail for next future
# 2020-07-06 Sunisa N.       SRxxxxxx : [Personalize Branding] - Add column NEXT_UPSELL_PKG_FLG,BD_SEGMENT,AOU_SEGMENT,DIGITAL_PAYMENT_FLG,RECURRING_PAYMENT_FLG,LIFESTYLE_SEGMENT ,FIRST_SWTCHON_DATE,BIRTHDAY_DATE
# 2020-08-10 Sunisa N.       SR363599 : Remove column AOU_SEGMENT, BD_SEGMENT
# 2020-09-25 Watcharin Ko.   SR367416 : Add Column RETENTION_ONTOP_PKG_CD ref (OFFER_ONTOP_R_PKGCD_1,OFFER_ONTOP_R_PKGCD_2)
# 2020-10-22 Maytavee J.   SR369611 : Add Column CREDIT_SCORE , BUY_DEVICE_FLAG
# 2021-01-13 Suebsakul A              : Migration to Vertica
# 2021-03-16 Anon Y.                  : Add Column
# 2021-08-10 NattawutK.      SR35430  : Add Column SEGMENT_VC_TYPE,SEGMENT_DATA_TYPE,SWEET_HEART_FLAG
# 2021-12-20 Krailas S.               : Add Column VOLUME_DATA_REMAIN_MB
# 2022-03-28 Maytavee J.               : Add Column DOB_TELENOR_SEGMENT , DOB_TELENOR_ACTV_30D_FLG 
# 2023-03-30 Weerasak M.     SR121073 : Add 6 new columns : OFFER_UP_PKGGRP_4, OFFER_UP_PKGGRP_5, BEST_SELLER_VC_1_PKGCD, BEST_SELLER_VC_2_PKGCD, BEST_SELLER_DATA_1_PKGCD, BEST_SELLER_DATA_2_PKGCD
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
FROM ${DB_AGG}.OB_CMP_POSTPAID_PROF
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

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    FILE_NO="$(printf "%02d" ${SEQ})"
    EXPORT_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    EXPORT_CTRL_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.sync

#    FILE_NO="$(printf "%02d" ${SEQ})"
#    EXPORT_FILE_NAME=${PathName}CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
#    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
#    EXPORT_CTRL_FILE_NAME=${PathName}CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.sync

    #OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

    ExpQry="
    SELECT A.SUBR_ID,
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
        A.USG_MOU_ONNET,
        A.USG_MOU_OFFNET,
        A.UNBILL_DATA,
        A.UNBILL_AMT_OFFNET,
        A.UNBILL_AMT_ONNET,
        A.UNBILL_CURR_DT,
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
        A.CCB_STAT_CD,
        A.DVC_TYPE,
        A.DVC_CLASS,
        A.PREF_SMS_CNTC_LANG,
        A.BAR_SMS_FLG,
        A.BAR_PRMSG_FLG,
        A.AS_OF_DT,
        A.CMP_SWTCH_ON_DT,
        A.DVC_DUAL_SIM_CAPABLE,
        A.ACCT_LAST_INFO_DTTM,
        A.DTAC_RWRD_SEGMENT,
        A.CNST_STTS,
        A.EOC_SEGMENT,
        A.EOC_PROACT_PKG_END_DTTM,
        A.EOC_REACT_PKG_END_DTTM,
        A.EOC_DVC_PKG_END_DTTM,
        A.VC_PKG_FEE,
        A.DATA_PKG_FEE,
        A.OFFER_C_PKGGRP_1,
        A.OFFER_C_PKGCD_1,
        A.SEGMENT_C_TYPE,
        A.INFO_C_FL,
        A.MODEL_PKG_CD_1,
        A.OFFER_R_PKGGRP_1,
        A.OFFER_R_PKGCD_1,
        A.SEGMENT_R_TYPE,
        A.INFO_R_FL,
        A.MODEL_PKG_CD_2,
        A.CURR_MAIN_PKG_STRT_DTTM,
        A.OFFER_ONTOP_C_PKGCD_1,
        A.OFFER_UPSS_PKGGRP_1,
        A.OFFER_UPSS_PKGGRP_2,
        A.DVC_OS,
        A.SIM_SPCL_TYPE_CD,
        A.DVC_BRAND,
        A.IR_ZONE_CD,
        A.MIN_SMP_FEE,
        A.MIN_VOICE_FEE,
        A.MIN_DATA_FEE,
        A.VC_USAGE_BAND,
        A.DATA_USAGE_BAND,
        A.CONSENT_NONTELCO_SERVICE,
        A.NEXT_UPSELL_PKG_FLG,
        A.DIGITAL_PAYMENT_FLG,
        A.RECURRING_PAYMENT_FLG,
        A.LIFESTYLE_SEGMENT,
        A.FIRST_SWTCHON_DATE,
        A.BIRTHDAY_DATE,
        A.OFFER_ONTOP_R_PKGCD_1,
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
        A.VOLUME_DATA_REMAIN_MB,
        A.DOB_TELENOR_SEGMENT,
        CASE WHEN A.DOB_TELENOR_ACTV_30D_FLG = 1 THEN 'Y' ELSE 'N' END AS DOB_TELENOR_ACTV_30D_FLG,
        A.OFFER_UP_PKGGRP_4,
        A.OFFER_UP_PKGGRP_5,
        A.BEST_SELLER_VC_1_PKGCD,
        A.BEST_SELLER_VC_2_PKGCD,
        A.BEST_SELLER_DATA_1_PKGCD,
        A.BEST_SELLER_DATA_2_PKGCD
    FROM ${DB_AGG}.OB_CMP_POSTPAID_PROF AS A
    WHERE MOD(A.SUBR_ID::INT,10) = (${SEQ} - 1)
    AND BUSINESS_DATE = '${BUSINESSDATE}'::DATE;"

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
     CP_FILE_NAME=CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.txt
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
     CP_LOG_PATH=${PathName}LOG
    # CP_LOG_PATH=${PathName%/}
     CP_LOG_NAME=CMP_POST_CMPGN_PROF_${YYYYMMDD}_${FILE_NO}.log
     FILE_SIZE=`ls -l ${CP_PATH_NAME}/${CP_FILE_NAME}|awk '{print $5}'`

     echo "$(date +'%Y%m%d%H%M%S') P_OB_CMP_POST_CMPGN_PROF_${FILE_NO}_D ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775  ${CP_LOG_PATH}/${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}/${CP_LOG_NAME} >> $FileTempB

done

#Drop temp table

SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#cat  ${FileTempB} >>  ${FileTempA}

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`

rm -f ${FileTempA} ${FileTempB}

