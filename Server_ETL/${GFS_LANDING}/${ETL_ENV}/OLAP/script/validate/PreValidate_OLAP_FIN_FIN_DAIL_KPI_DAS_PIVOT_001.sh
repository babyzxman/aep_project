#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_KPI_DAS_PIVOT_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-04-07
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_KPI_DAS_PIVOT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
PREV_DATA_DATE2=$(date -d "${DATA_DATE} - 2 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')


## Check Source Ready
CheckFlag="Y"

ProcTable="
FIN_DAIL_KPI_DAS 
FIN_DAIL_KPI_TARGET
SUB_DAIL_SUM_NET_ADD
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



#Check Process
ProcTable="
CMPGN_DAIL_NPS_SURVEY
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE2}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
