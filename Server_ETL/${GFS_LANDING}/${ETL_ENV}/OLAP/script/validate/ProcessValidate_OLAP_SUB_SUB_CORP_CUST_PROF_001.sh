#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_CORP_CUST_PROF_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-09-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_CORP_CUST_PROF_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SUB_D_PROFILE_ACCOUNT_DAILY SUB_D_PROFILE_CUSTOMER_PARTY_DAILY SUB_CORP_D_MAST_CORP_GROUP SUB_D_PROFILE_SUBSCRIPTION_DAILY SCD1_DWR_CCB_CS_DUAL_MAST SCD2_DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST SCD2_DWR_ACCT_DUAL_BILLING_ADDR_HIST SCD1_DWR_CBS_TS_SUBSCREDIT SCD1_DWR_CCB_CS_SUBR_PCN SCD2_DWR_ACCT_DUNNING_GROUP_HIST SCD2_DWR_CBS_BLL_TS_GROUPCUSTOMER_HIST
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