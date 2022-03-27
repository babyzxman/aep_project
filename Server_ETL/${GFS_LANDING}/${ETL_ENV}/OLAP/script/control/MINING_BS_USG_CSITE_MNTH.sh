#!/bin/bash
##########################################################################################
# Script Name    : MINING_BS_USG_CSITE_MNTH.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - MINING_BS_USG_CSITE_MNTH.sh
# Summary period : Monthly/Daily
# Author         : Anon Y.
# Date Created   : 2020-07-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

#################### ADD STEP IMPALA #########################
export DATA_DATE="$1"
if [[ "${DATA_DATE}" == "" ]]
then
  DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi
ksh /gfs_landing1/dtac/OLAP/script/control/IMINING_BS_USG_CSITE_MNTH.sh ${DATA_DATE}
if [ $? -ne 0 ];then
    exit 1;
fi
#################### ADD STEP IMPALA #########################

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=MINING

if [[ "${DATA_DATE}" == "" ]]
then
  DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

