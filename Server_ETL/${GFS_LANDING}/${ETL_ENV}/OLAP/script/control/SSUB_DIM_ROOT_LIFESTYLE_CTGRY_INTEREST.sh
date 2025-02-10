#!/bin/bash
##########################################################################################
# Script Name    : SSUB_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST.sh 
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Spark Sub - SSUB_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST
# Summary period : Monthly
# Author         : Phuwasit C.
# Date Created   : 2024-09-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

#export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[29]}
export ROUND=1

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')
DD=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 7, 2); print $1 }')
month_id="${YYYY}${MM}"

CHECK_DATE="${YYYY}-${MM}-${DD}"

## -- Get information for Check Source
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag='N'; #`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag='N'; #`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag='N'; #`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
#Func_Run_Validate "${AREA}" "SSUB_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
#Func_Run_Validate "${AREA}" "SSUB_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${SPARK_MASTER_CONTROL} SSUB_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST.cfg "${DATA_DATE}"

## -- END SCRIPT
