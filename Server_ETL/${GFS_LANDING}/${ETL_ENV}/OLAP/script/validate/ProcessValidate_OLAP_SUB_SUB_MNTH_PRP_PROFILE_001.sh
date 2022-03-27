#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_MNTH_PRP_PROFILE_001.sh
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
SUB_SNP_MNTH_SUBR_PROFL
SUB_MNTH_SNP_SBSCRPN_PRP
SUB_MNTH_SNP_ACCOUNT_PRP
SUB_MNTH_SNP_CUSTOMER
USAGE_SNP_MNTH_SLNT
USAGE_SNP_MNTH_SUBR_LOCN
"

for Table in ${ProcTable}
do

  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}

  if [ $? -ne 0 ]; then CheckFlag="N"; fi

done


DATE_CHEK=$(date -d "- 1 day" +'%Y%m%d')

ProcTable="
USAGE_DIM_DTAC_APP
SCD2_DWR_DEF_CLSTR_MAST_HIST
"

for Table in ${ProcTable}
do

  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATE_CHEK}

  if [ $? -ne 0 ]; then CheckFlag="N"; fi

done

if [ ${CheckFlag} = "N" ]; then exit 1; fi
