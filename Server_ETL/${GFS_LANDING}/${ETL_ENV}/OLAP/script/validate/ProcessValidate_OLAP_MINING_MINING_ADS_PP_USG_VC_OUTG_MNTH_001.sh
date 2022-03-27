#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_ADS_PP_USG_VC_OUTG_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : MINING
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-03-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_ADS_PP_USG_VC_OUTG_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in MINING_BS_CUST_MNTH MINING_BS_USG_IR_OUTG_MNTH MINING_BS_USG_DOM_OUTG_MNTH MINING_BS_USG_IR_INCM_MNTH MINING_BS_USG_IDD_INCM_MNTH MINING_BS_USG_DOM_INCM_MNTH MINING_BS_USG_OUTG_TXN_MNTH MINING_BS_USG_IDD_OUTG_MNTH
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
