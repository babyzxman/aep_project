#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REVN_REVN_DAIL_PP2PO_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-09-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REVN_REVN_DAIL_PP2PO_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD2_DWR_DEF_CLSTR_MAST_HIST DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL DMS_MAST_DMS_PRTNR_INFO DMS_MAST_DMS_PRTNR_ADDR DMS_MAST_DMS_PRTNR_HRCY SUB_CLSTR_DAIL_NET_ADD SUB_DIM_OFFER SUB_DIM_SUBR_PROFL SUB_MAPP_PACK SUB_SBSCRPN_LOGIC SUB_DIM_PKG_SPLMNTRY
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