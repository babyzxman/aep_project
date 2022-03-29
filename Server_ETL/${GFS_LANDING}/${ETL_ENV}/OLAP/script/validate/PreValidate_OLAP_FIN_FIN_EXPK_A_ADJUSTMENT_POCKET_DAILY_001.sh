#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_EXPK_A_ADJUSTMENT_POCKET_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-02-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_EXPK_A_ADJUSTMENT_POCKET_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
## Check Source Ready
CheckFlag="Y"


cbsTable="
DWO_CBS_TC_ACCOUNT_BALANCE
DIM_CBS_ACCOUNT_TYPE
DWR_CBS_BMP_CBE_SUBSCRIBER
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
DWR_CBS_NUMSERVICE
SCD1_DWR_CCB_CS_DUAL_MAST
SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CCB_CS_SUBR_PCN
SCD1_DWR_CCB_CS_SPKD_PCN
DWL_PRIMARY_MSISDN_LKP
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
