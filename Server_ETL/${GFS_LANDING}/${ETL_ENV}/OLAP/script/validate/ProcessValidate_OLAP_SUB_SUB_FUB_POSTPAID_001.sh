#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_FUB_POSTPAID_001.sh
# Parameter      : 
# Project        : 
# Area           : SUB
# Summary period : 
# Author         : Krailas S.
# Date Created   : 2021-10-26										
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

# Remove from list on 20210608
# SUB_DIM_DVC
#DMS_DAIL_SELL_OUT_IMEI

PROCESS_LIST="
SBSCRPN_LOGIC
DWR_ACCT_BILL_DAY_HIST
"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in ${PROCESS_LIST}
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

