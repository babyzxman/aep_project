#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_MINING_BS_PNSD_REV_DETL_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : Mining
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-02-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MINING_MINING_BS_PNSD_REV_DETL_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in MINING_BS_CUST_MNTH FIN_FADD_FCT_DAIL_REVN_DETL FIN_FMAI_FCT_DAIL_REVN_DETL FIN_FOTH_FCT_DAIL_REVN_DETL FIN_CHRG_FCT_DAIL_REVN_DETL PKG_DIM_PROD_HRCY 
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
