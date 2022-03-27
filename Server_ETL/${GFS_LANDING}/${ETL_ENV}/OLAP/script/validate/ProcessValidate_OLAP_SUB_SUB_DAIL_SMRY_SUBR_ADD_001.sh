#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_SMRY_SUBR_ADD_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-03-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_SMRY_SUBR_ADD_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWR_MNP_TBL_PORTIN_ORDER DWR_MNP_TBL_ORDER_MSISDN SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_RD_TELP SCD1_DWR_MNP_OSSGW_OID SUB_SBSCRPN_LOGIC SUB_SNP_DAIL_SUBR_PROFL SUB_SNP_DAIL_SUBR_PROFL_UPD SUB_D_KEY_MAP_DAILY SUB_D_PROFILE_SUBSCRIPTION_DAILY MNP_DAIL_MNP_PORTOUT_TRAN MNP_DAIL_MNP_PORTIN_TRAN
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