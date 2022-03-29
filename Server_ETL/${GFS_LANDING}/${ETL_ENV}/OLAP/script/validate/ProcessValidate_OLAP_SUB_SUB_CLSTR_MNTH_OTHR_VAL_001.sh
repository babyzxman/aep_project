#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_CLSTR_MNTH_OTHR_VAL_001.sh
# Parameter      : 
# Project        : 
# Area           : Profile
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_CLSTR_MNTH_OTHR_VAL_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

#PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="
FIN_FCT_MNTH_REVN
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_HRCY
SUB_SBSCRPN_LOGIC
SUB_MNTH_SNP_SBSCRPN_PRP
SUB_MNTH_SNP_SBSCRPN_POP
SUB_SNP_MNTH_SUBR_PROFL
SUB_DIM_SUBR_PROFL
#REFILL_DIM_SPCL_SIM
USAGE_SNP_MNTH_SLNT
USAGE_SNP_DAIL_SUBR_LOCN
SUB_D_SWITCH_OFF_RSN
"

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
