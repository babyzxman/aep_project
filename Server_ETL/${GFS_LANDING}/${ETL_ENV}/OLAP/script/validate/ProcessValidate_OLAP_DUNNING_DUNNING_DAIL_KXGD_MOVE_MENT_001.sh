#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DUNNING_DUNNING_OB_CBS_CR_LMT_CTRL_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Paradee L.
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DUNNING_DUNNING_OB_CBS_CR_LMT_CTRL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
END_OF_PRE_MONTH=$(date -d "$(date -d ${DATA_DATE} +%Y-%m-01) -1 day" +'%Y%m%d')

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckProcessList="
SCD2_DWR_ACCT_DUNNING_GROUP_HIST
"
CheckFlag="Y"
for CheckProcess in ${CheckProcessList} 
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

