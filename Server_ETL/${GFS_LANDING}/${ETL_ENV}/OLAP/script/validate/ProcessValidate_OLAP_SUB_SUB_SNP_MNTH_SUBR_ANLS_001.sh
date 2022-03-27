#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_SNP_MNTH_SUBR_ANLS_001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Maytavee J.
# Date Created   : 2021-01-27
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_SNP_MNTH_SUBR_ANLS_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="SUB_CLSTR_DAIL_NET_ADD
SUB_DIM_SUBR_PROFL
FIN_FCT_MNTH_REVN_ANLS
REFILL_FCT_MNTH_RFLL_ANLS
FIN_FCT_MNTH_TOPPING_ANLS
USAGE_FCT_MNTH_USG_ANLS
USAGE_SNP_DAIL_SLNT
SUB_SNP_MNTH_SUBR_PROFL"

for Table in ${ProcTable}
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

