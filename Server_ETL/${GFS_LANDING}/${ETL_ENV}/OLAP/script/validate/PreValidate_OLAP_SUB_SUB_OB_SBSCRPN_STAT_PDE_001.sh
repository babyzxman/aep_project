#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_OB_SBSCRPN_STAT_PDE_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-03-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_OB_SBSCRPN_STAT_PDE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

Func_Update_PMonth_List ${DATA_DATE}
PREV_MONTH_LDATE="${PREV_MONTH_LDATE[1]}"
PREV_MONTH_LDATE=$(echo "${PREV_MONTH_LDATE}" |sed 's/-//g')
echo "${PREV_MONTH_LDATE}" 

CheckFlag="Y"

ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_MONTH_LDATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
