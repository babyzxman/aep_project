#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_D_PROFILE_ACCOUNT_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-09-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_D_PROFILE_ACCOUNT_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWR_CBS_ACCOUNT SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_CORP_MAST SCD1_DWR_CCB_CS_CSBI SCD1_DWR_CBS_AR_INVOICE SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CBS_AR_CBS_AUTOPAY_REGISTER_LOG SCD2_DWR_ACCT_STATUS_HIST SCD2_DWR_ACCT_DUNNING_GROUP_HIST SCD2_DWR_ACCT_BILLING_ADDR_HIST SCD2_DWR_ACCT_CREDIT_LIMIT_HIST SUB_D_KEY_MAP_DAILY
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