#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_ERFL_ERFL_CLSTR_DAIL_PP_HOL_001.sh
# Parameter      : 
# Project        : 
# Area           : E-Refill
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_ERFL_ERFL_CLSTR_DAIL_PP_HOL_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in ERFL_DAIL_ERFLL_TXN ERFL_MAST_RTR_PROF ERFL_MAST_DTR_PROF SCD1_DWR_DEF_MAPP_HOL_CHNL SCD2_DWR_DEF_CLSTR_MAST_HIST SUB_SBSCRPN_LOGIC SUB_MAST_SBSCRPN_STAT_RSN USAGE_SNP_DAIL_SUBR_LOCN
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