#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_BS_DEBT_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : SUB
# Summary period : 
# Author         : Sasipin S. 
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_BS_DEBT_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in BILL_T_INVOICE PMT_T_PAYMENT_ALLOC_DAILY PMT_ADJ_T_PAYMENT_POSPAID_DAILY PMT_POS_T_PAYMENT_POSPAID_DAILY SUB_SBSCRPN_LOGIC MINING_BS_CUST_MNTH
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
