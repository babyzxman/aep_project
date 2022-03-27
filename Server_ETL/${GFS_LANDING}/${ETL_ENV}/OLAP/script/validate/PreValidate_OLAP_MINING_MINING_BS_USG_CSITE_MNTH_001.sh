#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_MINING_MINING_BS_USG_CSITE_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : Dunning
# Summary period :
# Author         :
# Date Created   : 2021-02-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_MINING_MINING_BS_USG_CSITE_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO OR SEMANTIC.
# ksh /gfs_landing1/dtac/OLAP/engine/Ebiz_OLAP_CheckJobs_Status.ksh DUNNING_DAIL_INV_COLLCT 20210217 BILL_A_BILL_CHARGE 20210217
##########################################################################################
validate_process_list="
SUB_SNP_DAIL_SUBR_PROFL
SUB_DIM_SUBR_PROFL
SUB_SBSCRPN_LOGIC
IUSAGE_USG_A_USAGE_DAILY
"
for process_name in ${validate_process_list}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${process_name} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

