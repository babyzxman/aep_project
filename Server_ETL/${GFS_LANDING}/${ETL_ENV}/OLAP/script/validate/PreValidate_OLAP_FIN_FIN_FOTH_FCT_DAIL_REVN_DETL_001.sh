#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_FOTH_FCT_DAIL_REVN_DETL_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_FOTH_FCT_DAIL_REVN_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

# for Table in DIM_CO_TYPE
# do
#   ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#   if [ $? -ne 0 ]
#   then
#     CheckFlag="N"
#   fi
# done


ProcTable="
FIN_SOS_A_RETURN_DAILY
FIN_PRE_A_TRANSFER_DAILY
FIN_POS_A_TRANSFER_DAILY
FIN_PRE_A_ADJUSTMENT_DAILY
FIN_EXPR_A_ADJUSTMENT_DAILY
REFILL_MGR_REFILL_A_BONUS_DAILY
REFILL_GFT_RECUR_REFILL_A_BONUS_DAILY
REFILL_GFT_ONETIME_REFILL_A_BONUS_DAILY
REFILL_PRELOAD_REFILL_A_BONUS_DAILY
REFILL_HAPPYBANK_REFILL_A_BONUS_DAILY
REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_DAILY
REFILL_GFT_REFILL_A_BONUS_DAILY
SUB_SBSCRPN_LOGIC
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


# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
