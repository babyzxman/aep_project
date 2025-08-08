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

Header="ACTV_TDS_CHANNEL
ACTV_PARTNER_CCAATT
DWH_PROD_STAT
CUR_NETWORK_DEVICE
PROD_KEY
CERT_ID
TVS_SUBS
TOL_SUBS
TRUEYOU_POINT_REDEEM
TOT_PPU_DATA_AMT_30D
ACTV_TDS_SUB_CHANNEL
CUR_BRAND_DEVICE
CUR_MODEL_DEVICE
CUR_OS_DEVICE
CUR_MANUFACTURER_DEVICE
TRUECARD_TYPE
CUR_TYPE_DEVICE
MOST_USE_CCAATT_CD
TOT_REVENUE
TMN_FLAG
TRUE_ISV_FLAG
TRUE_ID_FLAG
CUST_BIRTHDATE
SUBS_ACTV_TM_KEY_DAY
SILENT_TWOWAY_DATE
TRUE_ISV_ACTIVE
TRUE_ID_ACTIVE
TMN_ACTIVE
MSISDN"

headtxt=$(echo ${Header} | sed 's/ /\|/g')

ExpQry="
SELECT
 GROSSADD_CHNL AS ACTV_TDS_CHANNEL
,PARTNER_CCAATT_CD AS ACTV_PARTNER_CCAATT
,CCB_STAT_CD AS DWH_PROD_STAT
,NTWK_DVC AS CUR_NETWORK_DEVICE
,CURR_SBSCRPN_ID AS PROD_KEY
,ID_NUMB AS CERT_ID
,'' AS TVS_SUBS
,'' AS TOL_SUBS
,'' AS TRUEYOU_POINT_REDEEM
,'' AS TOT_PPU_DATA_AMT_30D
,'' AS ACTV_TDS_SUB_CHANNEL
,CUR_BRAND_DEVICE
,DVC_MODEL AS CUR_MODEL_DEVICE
,DVC_OS AS CUR_OS_DEVICE
,CUR_MANUFACTURER_DEVICE
,'' TRUECARD_TYPE
,DVC_TYPE AS CUR_TYPE_DEVICE
,MOST_USE_CCAATT_CD
,REVN_AMT AS TOT_REVENUE
,'' AS TMN_FLAG
,'' AS TRUE_ISV_FLAG
,'' AS TRUE_ID_FLAG
,DATE_OF_BRTH AS CUST_BIRTHDATE
,SWTCH_ON_DT AS SUBS_ACTV_TM_KEY_DAY
,SLNT_2WAY_LATEST_ACTY_DT AS SILENT_TWOWAY_DATE
,'' AS TRUE_ISV_ACTIVE
,'' AS TRUE_ID_ACTIVE
,'' AS TMN_ACTIVE
,MSISDN
FROM (
SELECT 
 hash_sha512(GKEY.TRUE_SALT_KEY,VoltageSecureAccess(SNP.MSISDN USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')) AS MSISDN
,hash_sha512(GKEY.TRUE_SALT_KEY,VoltageSecureAccess(CCST.ID_NUMB USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')) AS ID_NUMB
,SNP.CURR_SBSCRPN_ID
,SNP.CCB_STAT_CD
,CCST.DATE_OF_BRTH
,SNP.SWTCH_ON_DT
,SNP.SWTCH_ON_RSN_CD
,NETADD.GROSSADD_CHNL
,SNP.DTAC_RWRD_SEGMENT
,SNP.BLCK_FLG
,CASE WHEN SNP.BLCK_FLG = 'Y' THEN SNP.ACCT_ID END AS BLCK_LIST
,DVC.DVC_GRP
,DVC.DVC_BRAND CUR_BRAND_DEVICE
,DVC.DVC_MODEL
,DVC.DVC_BRAND CUR_MANUFACTURER_DEVICE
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
,COALESCE(MAP_DLR_LOCN.CCAATT_CD,'100000') AS PARTNER_CCAATT_CD
,FDT.REVN_AMT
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

LEFT JOIN (SELECT 
                SBSCRPN_ID
               ,SUM(REVN_AMT) AS REVN_AMT
           FROM ${DB_AGG}.FCT_DAIL_TOPPING  
           WHERE 1=1 
            AND DT BETWEEN DATE '${BUSINESSDATE}' -90 AND DATE '${BUSINESSDATE}' 
            AND ACCT_TYPE = 'Prepaid'
           GROUP BY 1) FDT
  ON FDT.SBSCRPN_ID = SNP.CURR_SBSCRPN_ID

LEFT  JOIN ${DB_AGG}.MAST_DMS_PRTNR_ADDR AS ADDR  --- TAMBON_CD is PROVINCE_CD & AMPHUR_CD & TAMBON_CD
ON    NETADD.GROSSADD_PRTNR_ID = ADDR.PRTNR_ID 
AND   UPPER(ADDR.ADDR_TYPE) = 'SHOP ADDRESS'

LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_DLR_LOCN
ON    CASE WHEN UPPER(ADDR.TAMBON_CD) = '380103' /* 'NONG KHENG'  */ THEN '380113' /*  'NON SAWANG'  */
           ELSE UPPER(ADDR.TAMBON_CD) END <=> 	UPPER(CONCAT(CONCAT(MAP_DLR_LOCN.D_PROVINCE_CD,MAP_DLR_LOCN.D_AMPHUR_CD),MAP_DLR_LOCN.D_TUMBON_CD))
AND   MAP_DLR_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'

LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_LOCN
ON    UPPER(SNP.MOST_USED_PROVNC_CD) <=> UPPER(MAP_LOCN.D_PROVINCE_CD)
AND   UPPER(SNP.MOST_USED_AMPHUR_CD)   <=> UPPER(MAP_LOCN.D_AMPHUR_CD)
AND   UPPER(CASE WHEN UPPER(SNP.MOST_USED_PROVNC_CD) = '38' -- 'BUENG KAN' 
                  AND UPPER(SNP.MOST_USED_AMPHUR_CD) = '01' -- 'MUEANG BUENG KAN' 
                  AND UPPER(SNP.MOST_USED_TMBN_CD)   = '03' -- 'NONG KHENG' 
                 THEN '13' -- 'NON SAWANG' 
                 ELSE SNP.MOST_USED_TMBN_CD 
            END)               <=> UPPER(MAP_LOCN.D_TUMBON_CD)
AND   MAP_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'
  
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
AND SNP.ACCT_TYPE_CD = '0' -- prepaid
) A1
;
"

#EXPORT_FILE_NM="${EXPORT_FILE_NAME%.txt}_pre.txt"
EXPORT_FILE_NM="${EXPORT_FILE_NAME}"
EXPORT_LOG_FILE_NAME="${LOG_FILE_EXPORT%.log}.log"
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
