#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REFILL_REFILL_MNTH_RFLL_SOS_STAT_AMT_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2021-01-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REFILL_REFILL_MNTH_RFLL_SOS_STAT_AMT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 30 day" +'%Y%m%d')

Func_Update_PMonth_List ${DATA_DATE}
P_MONTH_LDATE="${PREV_MONTH_LDATE[1]}"
echo "P_MONTH_LDATE : ${P_MONTH_LDATE}"

PREV_MONTH_LDATE=$( echo ${P_MONTH_LDATE} | sed s/-//g )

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
for CheckProcess in REFILL_VOU_REFILL_T_RECHARGE_DAILY REFILL_MGR_REFILL_T_RECHARGE_DAILY FIN_CPA_A_RETURN_DAILY FIN_SOS_A_RETURN_DAILY FIN_POS_A_ADJUSTMENT_DAILY FIN_PRE_A_ADJUSTMENT_DAILY FIN_CPA_A_ADJUSTMENT_DAILY FIN_EXPR_A_ADJUSTMENT_DAILY FIN_RFND_A_ADJUSTMENT_DAILY FIN_SOS_A_ADJUSTMENT_DAILY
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
for CheckProcess in REFILL_MNTH_RFLL_SOS_STAT_AMT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_MONTH_LDATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
