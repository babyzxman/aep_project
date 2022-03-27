#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_SNP_AGING_CREDIT_SCOR_EXTRNL_001.sh
# Parameter      :
# Project        :
# Area           : Aging
# Summary period :
# Author         : Kosin Yodped
# Date Created   : 2022-02-25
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

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready

CheckFlag="Y"

ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} OPR_BACKUP_AGING_02 ${DATA_DATE}

if [ $? -ne 0 ]; then CheckFlag="N"; fi

if [ ${CheckFlag} = "N" ]; then exit 1; fi
