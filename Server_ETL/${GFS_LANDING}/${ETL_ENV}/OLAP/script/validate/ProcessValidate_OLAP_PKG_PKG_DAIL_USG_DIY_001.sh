#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_PKG_PKG_DAIL_USG_DIY_001.sh
# Parameter      : 
# Project        : 
# Area           : Package
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021_01-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_PKG_PKG_DAIL_USG_DIY_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="SUB_DIM_PKG_SPLMNTRY
SUB_SBSCRPN_LOGIC
PKG_DIM_PROD_DIY_HRCY
IUSAGE_FCT_USG_DAIL
DWR_DIM_USG_SVC_TYPE"

echo "${ProcTable}"|grep -v ^#|\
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
