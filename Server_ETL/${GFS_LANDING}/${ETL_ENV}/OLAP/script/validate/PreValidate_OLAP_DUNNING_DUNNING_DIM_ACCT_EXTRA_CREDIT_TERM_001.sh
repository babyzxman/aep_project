#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DUNNING_DUNNING_DIM_ACCT_EXTRA_CREDIT_TERM_001.sh
# Parameter      : 
# Project        : 
# Area           : Dunning
# Summary period : 
# Author         : Kosin Y.
# Date Created   : 2022-02-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh


if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DUNNING_DUNNING_DIM_ACCT_EXTRA_CREDIT_TERM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

cbsTable="
DWO_CBS_ACCOUNT
"
echo "${cbsTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATE_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


ProcTable="
SCD1_DWR_CCB_CS_CUST
SCD2_DWR_ACCT_DUNNING_GROUP_HIST
SCD1_DWR_DUNNING_EXTRA_CREDIT_TERM
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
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
