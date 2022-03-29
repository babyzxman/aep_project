#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MNP_MNP_OB_MNP_PORT_IN_D_001.sh
# Parameter      : 
# Project        : 
# Area           : MNP
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-01-05
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_MNP_MNP_OB_MNP_PORT_IN_D_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="SCD1_DWR_CCB_CS_PKPL_PCN
DWR_MNP_TBL_PAYMENT_DETAIL
DWR_MNP_TBL_ORDER_MSISDN
DWR_MNP_TBL_PORTIN_ORDER
DWR_MNP_TBL_MSISDN_SIM
DWR_MNP_TBL_ORDER_ADDRESS
DWR_MNP_TBL_ORDER_PACKAGE" 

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
