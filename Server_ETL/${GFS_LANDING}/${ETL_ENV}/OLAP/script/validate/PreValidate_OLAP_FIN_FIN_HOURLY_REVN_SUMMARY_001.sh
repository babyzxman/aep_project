#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_HOURLY_REVN_SUMMARY_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD1 - Subscritpion
# Summary period : 
# Author         : Sasipin S.
# Date Created   : 2021-08-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_HOURLY_REVN_SUMMARY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DIM_DEF_MAST_LONGVALIDITY_SIM,DIM_DEF_MAST_PREPAID0BAHT_PKG,DIM_DEF_CBS_CALL_TYPE_HCRY
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SUB_SBSCRPN_LOGIC,SUB_DIM_SUBR_PROFL,SUB_DAIL_PP_REVN_SBSCRPN,DIM_SIM_SPCL_TYPE,SCD2_DWR_SIM_COST_PRICE_MAST_HIST #,SUB_HOUR_NET_ADD,SUB_CLSTR_DAIL_NET_ADD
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
