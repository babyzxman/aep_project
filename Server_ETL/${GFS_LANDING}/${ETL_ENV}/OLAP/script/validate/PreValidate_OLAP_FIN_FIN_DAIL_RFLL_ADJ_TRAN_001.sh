#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_RFLL_ADJ_TRAN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_RFLL_ADJ_TRAN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


cbsTable="
DIM_CBS_ACCOUNT_TYPE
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
FIN_EXPR_A_ADJUSTMENT_POCKET_DAILY
FIN_RFND_A_ADJUSTMENT_POCKET_DAILY
FIN_CPA_A_ADJUSTMENT_POCKET_DAILY
FIN_EXPK_A_ADJUSTMENT_POCKET_DAILY
FIN_SOS_A_ADJUSTMENT_POCKET_DAILY
FIN_PRE_A_ADJUSTMENT_POCKET_DAILY
SCD1_DWR_CCB_CS_SUBR_PCN
FIN_POS_A_TRANSFER_DAILY
FIN_PRE_A_TRANSFER_DAILY
FIN_CPA_A_RETURN_DAILY
FIN_SOS_A_RETURN_DAILY
FIN_POS_A_CHARGE_POCKET_DAILY
FIN_PRE_A_CHARGE_POCKET_DAILY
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
