#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Naruebej H.
# CREATED DATE     : 2024-05-06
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

OUT_PATH_NAME=$(dirname ${EXPORT_FILE_NAME})
OUT_NAME=$(basename ${EXPORT_FILE_NAME})
FileTempA=${OUT_PATH_NAME}/List_File_Name.temp
FileTempB=${OUT_PATH_NAME}/List_Log_File_Name.temp
# ================================================================================== #
# Call Center
# Export Path Name: /gfs_landing1/OUTPUT/Outbound                                    #
# Export File Name: DAILY_RECURING_PACKAGE_INCENTIVE_YYYYMMDD_Call_Center.csv          #                   #
# ================================================================================== #

Header="PROD_KEY
MSISDN
CERT_ID
CUST_BIRTHDATE
SUBS_ACTV_TM_KEY_DAY
TRUECARD_TYPE
TRUEYOU_POINT_REDEEM
TMN_FLAG
TMN_ACTIVE
TRUE_ISV_FLAG
TRUE_ISV_ACTIVE
TOL_SUBS
TVS_SUBS
ACTV_TDS_CHANNEL
ACTV_TDS_SUB_CHANNEL
CRM_BLACKLIST_STATUS
BLACK_LIST
CUR_TYPE_DEVICE
CUR_BRAND_DEVICE
CUR_MODEL_DEVICE
CUR_MANUFACTURER_DEVICE
CUR_OS_DEVICE
CUR_NETWORK_DEVICE
MOST_USE_CCAATT_CD
INVC_CRT_DT
TOT_INVC_AMT
ARPU_1M
PAY_OVERDUE_DAY"

headtxt=$(echo ${Header} | sed 's/ /\|/g')

ExpQry="
SELECT 
 CURR_SBSCRPN_ID AS PROD_KEY
,MSISDN
,ID_NUMB AS CERT_ID
,DATE_OF_BRTH AS CUST_BIRTHDATE
,SWTCH_ON_DT SUBS_ACTV_TM_KEY_DAY
,DTAC_RWRD_SEGMENT AS TRUECARD_TYPE
,'' AS TRUEYOU_POINT_REDEEM
,'' AS TMN_FLAG
,'' AS TMN_ACTIVE
,'' AS TRUE_ISV_FLAG
,'' AS TRUE_ISV_ACTIVE
,'' AS TOL_SUBS
,'' AS TVS_SUBS
,'' AS ACTV_TDS_CHANNEL
,'' AS ACTV_TDS_SUB_CHANNEL
,BLCK_FLG AS CRM_BLACKLIST_STATUS
,COALESCE(BLCK_LIST::VARCHAR(30),'') AS BLACK_LIST
,DVC_GRP AS CUR_TYPE_DEVICE
,CUR_BRAND_DEVICE
,DVC_MODEL AS CUR_MODEL_DEVICE
,CUR_MANUFACTURER_DEVICE
,DVC_TYPE AS CUR_OS_DEVICE
,NTWK_DVC AS CUR_NETWORK_DEVICE
,MOST_USE_CCAATT_CD
,INV_DATE AS INVC_CRT_DT
,INV_AMNT AS TOT_INVC_AMT
,INV_AMNT AS ARPU_1M
,DATEDIFF(day, INV_DUE_DATE, LAST_PAID_DATE)  AS PAY_OVERDUE_DAY
FROM (
SELECT 
 hash_sha512(GKEY.TRUE_SALT_KEY,VoltageSecureAccess(SNP.MSISDN USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')) AS MSISDN
,hash_sha512(GKEY.TRUE_SALT_KEY,VoltageSecureAccess(CCST.ID_NUMB USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')) AS ID_NUMB
,SNP.CURR_SBSCRPN_ID
,CCST.DATE_OF_BRTH
,SNP.SWTCH_ON_DT
,SNP.SWTCH_ON_RSN_CD
,NETADD.GROSSADD_CHNL
,SNP.DTAC_RWRD_SEGMENT
,COALESCE(SNP.BLCK_FLG,'') AS BLCK_FLG
,CASE WHEN SNP.BLCK_FLG = 'Y' THEN SNP.ACCT_ID END AS BLCK_LIST
,DVC.DVC_GRP
,DVC.DVC_BRAND AS CUR_BRAND_DEVICE
,DVC.DVC_MODEL
,DVC.DVC_BRAND AS CUR_MANUFACTURER_DEVICE
,DVC.DVC_TYPE
,DVC.DVC_OS
,SUBSTR(CASE WHEN DVC_2G_900_CAPABLE  LIKE '%Yes%' THEN ',2G' ELSE '' END
|| CASE WHEN DVC_3G_700_CAPABLE || DVC_3G_850_CAPABLE || DVC_3G_900_CAPABLE || DVC_3G_2100_CAPABLE LIKE '%Yes%' THEN ',3G' ELSE '' END
|| CASE WHEN DVC_4G_700_CAPABLE || DVC_4G_900_CAPABLE || DVC_4G_1800_CAPABLE || DVC_4G_2100_CAPABLE || DVC_4G_2300_CAPABLE LIKE '%Yes%' THEN ',4G' ELSE '' END
|| CASE WHEN DVC_5G_700_CAPABLE || DVC_5G_2600_CAPABLE LIKE '%Yes%' THEN ',5G' ELSE '' END,2) AS NTWK_DVC
,CTRN.COINS
,SNP.PREV_DTAC_SWON_DT
,SLNT.SLNT_2WAY_LATEST_ACTY_DT
,COALESCE(MAP_LOCN.CCAATT_CD,'100000') AS MOST_USE_CCAATT_CD
,INV.INV_DATE
,INV.INV_AMNT
,INV.INV_DUE_DATE
,INV.LAST_PAID_DATE
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS SNP
JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS CCST
  ON SNP.ACCT_ID = CCST.CUST_NUMB
  
JOIN ${DB_AGG}.SNP_DAIL_SLNT AS SLNT
  ON SNP.SUBR_ID = SLNT.SUBR_ID

LEFT JOIN ${DB_AGG}.DAIL_NET_ADD_SUBR AS NETADD
  ON NETADD.CURR_SBSCRPN_ID = SNP.CURR_SBSCRPN_ID

LEFT JOIN ${DB_AGG}.REWARD_COIN_TRANS AS CTRN
  ON CTRN.SBSCRPN_ID = SNP.CURR_SBSCRPN_ID
AND CTRN.BUSINESS_DATE = DATE '${BUSINESSDATE}' 
LEFT JOIN ${DB_AGG}.DIM_DVC AS DVC
  ON SNP.IMEI_RNG = DVC.IMEI_RNG

LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_LOCN
ON    UPPER(SNP.MOST_USED_PROVNC_CD) <=> UPPER(MAP_LOCN.D_PROVINCE_CD)
AND   UPPER(SNP.MOST_USED_AMPHUR_CD)   <=> UPPER(MAP_LOCN.D_AMPHUR_CD)
-- AND   UPPER(PP_USAG.TUMBON_EN)   <=> UPPER(MAP_LOCN.D_TUMBON_EN)
AND   UPPER(CASE WHEN UPPER(SNP.MOST_USED_PROVNC_CD) = '38' -- 'BUENG KAN' 
                  AND UPPER(SNP.MOST_USED_AMPHUR_CD) = '01' -- 'MUEANG BUENG KAN' 
                  AND UPPER(SNP.MOST_USED_TMBN_CD)   = '03' -- 'NONG KHENG' 
                 THEN '13' -- 'NON SAWANG' 
                 ELSE SNP.MOST_USED_TMBN_CD 
            END)               <=> UPPER(MAP_LOCN.D_TUMBON_CD)
AND   MAP_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'
LEFT JOIN ${DB_AGG}.INV_INFO AS INV
  ON SNP.ACCT_ID = INV.ACCT_ID
 AND INV.INV_MNTH =  TO_CHAR(ADD_MONTHS(DATE '${BUSINESSDATE}',-1),'YYYYMM') 
,( SELECT VoltageSecureAccess(TRUE_SALT_KEY USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') TRUE_SALT_KEY
  FROM DTPVTL.T_KEY_GPG_TRUE_SALT_KEY
  WHERE PROJECT_NAME = 'HASH_FUNCTION_EGG'	
  AND PROCESS_NAME = 'HASH_SHA_512' limit 1 ) GKEY
WHERE 1=1
AND SNP.DT = DATE '${BUSINESSDATE}' 
AND SLNT.DT = DATE '${BUSINESSDATE}'  
AND SNP.CCB_STAT_CD in ('A','S')
AND  (CONSENT_NONTELCO_DTAC_STAT = 'CONSENT'
  or CONSENT_NONTELCO_AFFILIATE_STAT = 'CONSENT' )
AND SNP.ACCT_TYPE_CD = '1' -- postpaid
) A1
;
"

EXPORT_FILE_NM="${EXPORT_FILE_NAME}"
EXPORT_LOG_FILE_NAME="${EXPORT_FILE_NAME}.log"
# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NM}" -lf "${EXPORT_LOG_FILE_NAME}"

RETURN_CODE=$?
TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

rm -f ${EXPORT_FILE_NM%.txt}.part*

split -d -C 1G ${EXPORT_FILE_NM} ${EXPORT_FILE_NM%.txt}.part

find "${OUT_PATH_NAME}" -name "${OUT_NAME%.txt}*.part*" | while read list ; do
    optxt="${list}.txt"
    echo ${headtxt} > ${list}.new
    cat ${list} >> ${list}.new
    mv ${list}.new ${optxt}
    gpg --always-trust --batch --yes --output ${optxt}.gpg -r true@samprasan.com --encrypt ${optxt}
    echo ${optxt}.gpg >> ${FileTempA}
done 


echo ${EXPORT_LOG_FILE_NAME}>>${FileTempB}

FullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`

rm -f ${FileTempA}  ${FileTempB}  
