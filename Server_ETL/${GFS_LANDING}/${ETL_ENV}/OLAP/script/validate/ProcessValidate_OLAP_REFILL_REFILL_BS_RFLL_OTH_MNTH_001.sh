#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REFILL_REFILL_BS_RFLL_OTH_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2021-01-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REFILL_REFILL_BS_RFLL_OTH_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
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
for CheckProcess in SUB_SBSCRPN_LOGIC VC2IM_SBSCRPN_LOGIC FIN_POS_A_ADJUSTMENT_DAILY FIN_PRE_A_ADJUSTMENT_DAILY FIN_CPA_A_ADJUSTMENT_DAILY FIN_EXPR_A_ADJUSTMENT_DAILY FIN_RFND_A_ADJUSTMENT_DAILY FIN_SOS_A_ADJUSTMENT_DAILY REFILL_VOU_REFILL_T_RECHARGE_DAILY REFILL_MGR_REFILL_T_RECHARGE_DAILY SUB_D_PROFILE_SUBSCRIPTION_DAILY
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
for CheckProcess in REFILL_BS_RFLL_OTH_MNTH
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
