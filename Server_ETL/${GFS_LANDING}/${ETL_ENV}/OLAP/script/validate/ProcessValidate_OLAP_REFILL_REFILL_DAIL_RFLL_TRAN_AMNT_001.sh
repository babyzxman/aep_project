#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REFILL_REFILL_DAIL_RFLL_TRAN_AMNT_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2021-01-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REFILL_REFILL_DAIL_RFLL_TRAN_AMNT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################
for CheckProcess in REFILL_PRELOAD_REFILL_A_BONUS_DAILY REFILL_HAPPYBANK_REFILL_A_BONUS_DAILY REFILL_MGR_REFILL_A_BONUS_DAILY REFILL_OMGR_REFILL_A_BONUS_DAILY REFILL_GFT_REFILL_A_BONUS_DAILY REFILL_OGFT_REFILL_A_BONUS_DAILY REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_DAILY REFILL_GFT_ONETIME_REFILL_A_BONUS_DAILY REFILL_GFT_RECUR_REFILL_A_BONUS_DAILY REFILL_PRELOAD_REFILL_A_BONUS_POCKET_DAILY REFILL_HAPPYBANK_REFILL_A_BONUS_POCKET_DAILY REFILL_MGR_REFILL_A_BONUS_POCKET_DAILY REFILL_OMGR_REFILL_A_BONUS_POCKET_DAILY REFILL_GFT_REFILL_A_BONUS_POCKET_DAILY REFILL_OGFT_REFILL_A_BONUS_POCKET_DAILY REFILL_GFT_HAPPYBANK_REFILL_A_BONUS_POCKET_DAILY REFILL_GFT_ONETIME_REFILL_A_BONUS_POCKET_DAILY REFILL_GFT_RECUR_REFILL_A_BONUS_POCKET_DAILY SUB_D_KEY_MAP_DAILY REFILL_VOU_REFILL_A_RECHARGE_DAILY REFILL_MGR_REFILL_A_RECHARGE_DAILY REFILL_VOU_REFILL_A_RECHARGE_POCKET_DAILY REFILL_MGR_REFILL_A_RECHARGE_POCKET_DAILY REFILL_REFILL_D_RECHARGE_CHANNEL FIN_PRE_A_TRANSFER_DAILY FIN_POS_A_TRANSFER_DAILY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for CheckProcess in REFILL_DAIL_RFLL_TRAN_AMNT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
