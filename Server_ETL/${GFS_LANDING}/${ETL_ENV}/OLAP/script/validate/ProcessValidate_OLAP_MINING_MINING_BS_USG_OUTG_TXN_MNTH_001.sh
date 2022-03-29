#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_BS_USG_OUTG_TXN_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : Mining
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-03-31
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_BS_USG_OUTG_TXN_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in MINING_BS_CUST_MNTH MINING_USG_A_USAGE_DAILY_MINING VC2IM_MAST_CELL_SITE SUB_SBSCRPN_LOGIC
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
