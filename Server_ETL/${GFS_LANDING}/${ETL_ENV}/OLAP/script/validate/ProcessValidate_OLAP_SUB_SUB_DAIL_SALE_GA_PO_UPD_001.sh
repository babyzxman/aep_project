#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_SALE_GA_PO_UPD_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : KRAILAS S.
# Date Created   : 2021-03-01
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_SALE_GA_PO_UPD_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_MNTH=$(date -d "${DATA_DATE} - 1 MONTH" +'%Y%m%d')
YYYY=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 5, 2);	print $1 }')
DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')
PREV_END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"


## Check Source Ready
CheckFlag="Y"

for Table in SUB_DAIL_SALE_GA_PO SUB_DAIL_USSD_COUPON_REDEMP DMS_FCT_DAIL_DVC_SELL DMS_MAST_DMS_PRTNR_INFO SUB_DIM_PKG_SPLMNTRY SUB_SNP_SBSCRPN_POP SCD1_DWR_CCB_CS_SUBR_PCN SUB_DIM_OFFER SCD2_DWR_ACCT_GROUP_CD_HIST SCD1_DWR_CCB_CS_CUST SUB_SNP_ACCOUNT_POP SUB_MAST_CORP_GRP SCD1_DWR_CCB_CS_AGMT_ICRS BILL_INV_INFO 
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
