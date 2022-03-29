#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_OPR_OPR_BACKUP_AGING_02_001.sh
# Parameter      : 
# Project        : 
# Area           : Oper Report
# Summary period : 
# Author         : Watcharin KO
# Date Created   : 2022-03-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

if [ $# -ne 2 ]
then
echo "usage: ksh ${EXEC_NAME} <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

FDATE_DATE=$(echo "${DATA_DATE}" | awk '{print substr($1,1,6) "01"}')
LDATE_DATE=$(date -d "${FDATE_DATE} +1 month - 1 day" +'%Y%m%d')

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

NEXT_DAY=$(echo "${NEXT_DATA_DATE}" | awk '{print substr($1,7,2)}')

if [ "${NEXT_DAY}" = "01" ]
then 
    PREV_FDATA_DATE="${FDATE_DATE}"
    PREV_LDATE_DATE="${LDATE_DATE}"
else 
    PREV_FDATA_DATE=$(date -d "${FDATE_DATE} - 1 month" +'%Y%m%d')
    PREV_LDATE_DATE=$(date -d "${FDATE_DATE} - 1 day" +'%Y%m%d')
fi

echo "DATA_DATE       : ${DATA_DATE}        "
echo "FDATE_DATE      : ${FDATE_DATE}       "
echo "LDATE_DATE      : ${LDATE_DATE}       "
echo "PREV_DATA_DATE  : ${PREV_DATA_DATE}   "
echo "NEXT_DATA_DATE  : ${NEXT_DATA_DATE}   "
echo "NEXT_DAY        : ${NEXT_DAY}         "
echo "PREV_FDATA_DATE : ${PREV_FDATA_DATE}  "
echo "PREV_LDATE_DATE : ${PREV_LDATE_DATE}  "

CheckFlag="Y"
CheckProcess="DUNNING_DIM_ACCT_EXTRA_CREDIT_TERM"
#for CheckProcess in DUNNING_DIM_ACCT_EXTRA_CREDIT_TERM
#do

  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_LDATE_DATE}

  if [ $? -ne 0 ]
  then
    exit 1
  fi
#done

#if [ ${CheckFlag} = "N" ]
#then
#  exit 1
#fi

=Num(MNTH_ID)=Num(Max(ALL [MNTH_ID]))
