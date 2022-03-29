#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_CLSTR_DAIL_NET_ADD_001.sh
# Parameter      : 
# Project        : 
# Area           : Profile
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021_01-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_CLSTR_DAIL_NET_ADD_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="
SUB_DAIL_NET_ADD_SUBR
USAGE_SNP_DAIL_SUBR_LOCN
USAGE_SNP_DAIL_SLNT
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_HRCY
SCD1_DWR_CCB_CS_SUBR_PCN
SCD2_DWR_SIM_COST_PRICE_MAST_HIST"

echo "${ProcTable}"|grep .|grep -v ^#|\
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
