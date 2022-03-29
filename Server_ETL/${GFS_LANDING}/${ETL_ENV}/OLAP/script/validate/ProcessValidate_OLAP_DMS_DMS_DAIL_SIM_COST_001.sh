#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DMS_DMS_DAIL_SIM_COST_001.sh
# Parameter      : 
# Project        : 
# Area           : DMS
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DMS_DMS_DAIL_SIM_COST_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_SUBR_PCN SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST SUB_MAST_SBSCRPN_STAT_RSN DMS_DAIL_SIM_SELL_OUT_SUBR DMS_MAST_DMS_PRTNR_INFO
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