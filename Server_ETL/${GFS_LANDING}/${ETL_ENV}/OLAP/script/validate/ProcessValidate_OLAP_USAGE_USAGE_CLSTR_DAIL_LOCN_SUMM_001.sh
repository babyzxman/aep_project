#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_CLSTR_DAIL_LOCN_SUMM_001.sh 
# Parameter      : PROCESS_NAME, DATA_DATE
# Project        : 
# Area           : USAGE
# Summary period : 
# Author         : Ugrite H.
# Date Created   : 2020-10-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_CLSTR_DAIL_LOCN_SUMM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in IUSAGE_CLSTR_DAIL_USG USAGE_SNP_DAIL_SUBR_LOCN SUB_SNP_DAIL_SUBR_PROFL SUB_MAST_SBSCRPN_STAT_RSN
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for Table in USAGE_CLSTR_DAIL_LOCN_SUMM 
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
