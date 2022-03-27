#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SCD2_SCD2_DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-09-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD2_SCD2_DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWO_CCB_CS_CSAD DWO_CCB_CS_CUST DIM_CCB_CS_PSCD DIM_CCB_CS_PVNC DIM_CCB_CS_CNTY DWO_CCB_CS_DUAL_ADDR
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SCD2_DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
