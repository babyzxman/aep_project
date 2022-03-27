#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_ADS_PMT_DEBT_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_PMT_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_ADS_PMT_DEBT_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

ProcTable="
MINING_BS_CUST_MNTH
MINING_BS_DEBT_MNTH
PMT_BS_PMT_MNTH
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


