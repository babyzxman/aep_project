#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_DAIL_POP_PROFILE_001.sh
# Parameter      : 
# Project        : 
# Area           : Profile
# Summary period : 
# Author         : Watcharin Ko.
# Date Created   : 2021-03-28
##########################################################################################

. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

if [ $# -ne 2 ]
then
  echo "usage: ksh ${EXEC_NAME}.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

## Check Source Ready
CheckFlag="Y"

ProcTable="
SUB_SNP_DAIL_SUBR_PROFL
SUB_SNP_SBSCRPN_POP
SUB_SNP_ACCOUNT_POP
SUB_SNP_CUSTOMER
USAGE_SNP_DAIL_SLNT
USAGE_DIM_DTAC_APP
USAGE_SNP_DAIL_SLNT
USAGE_SNP_DAIL_SUBR_LOCN
SCD2_DWR_DEF_CLSTR_MAST_HIST
"

for Table in ${ProcTable}
do

  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}

  if [ $? -ne 0 ]; then CheckFlag="N"; fi

done

if [ ${CheckFlag} = "N" ]; then exit 1; fi
