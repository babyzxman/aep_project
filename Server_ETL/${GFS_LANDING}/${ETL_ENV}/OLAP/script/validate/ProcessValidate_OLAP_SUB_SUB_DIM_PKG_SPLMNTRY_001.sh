#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DIM_PKG_SPLMNTRY_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2020-09-30
# Date Modified  : 2021-06-23 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DIM_PKG_SPLMNTRY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_SPKD_PASS SCD1_DWR_CCB_SC_USER SCD1_DWR_CCB_CS_PKGP_PCN SCD1_DWR_CCB_CS_SPKD_DIY SCD1_DWR_CCB_CS_PKPL_PCN SUB_D_KEY_MAP_DAILY SCD2_DWR_CBS_EVENTSTORE_SUSP_HIST SUB_SBSCRPN_LOGIC
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
