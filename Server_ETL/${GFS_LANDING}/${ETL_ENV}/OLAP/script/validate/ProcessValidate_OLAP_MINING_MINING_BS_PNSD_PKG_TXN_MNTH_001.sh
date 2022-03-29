#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_BS_PNSD_PKG_TXN_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : SUB
# Summary period : 
# Author         : Kanokwan R. 
# Date Created   : 2021-03-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_BS_PNSD_PKG_TXN_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SUB_DIM_PKG_SPLMNTRY SUB_MAPP_PACK SUB_MAPP_PACK_PROD FIN_CPA_A_RETURN_DAILY FIN_POS_A_CHARGE_DAILY FIN_PRE_A_CHARGE_DAILY MINING_BS_CUST_MNTH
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
