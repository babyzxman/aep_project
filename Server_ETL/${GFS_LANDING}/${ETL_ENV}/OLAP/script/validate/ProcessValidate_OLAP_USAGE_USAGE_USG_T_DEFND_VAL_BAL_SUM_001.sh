#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_USG_T_DEFND_VAL_BAL_SUM_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD1 - Subcription 
# Summary period : 
# Author         : Aman M.
# Date Created   : 2020-11-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK PROCESS AS OF CURRENT_DATE-1
for CheckProcess in IM2VC_DWO_CBS_CDR_OFREEUACC SCD1_DWR_CCB_CS_DUAL_MAST SCD1_DWR_CCB_CS_PKPL_PCN DWL_PRIMARY_MSISDN_LKP
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF CURRENT_DATE
for CheckProcess in DWR_CBS_ACCOUNT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
