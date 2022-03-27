#!/bin/bash
##########################################################################################
# Script Name    : OPR_BACKUP_AGING_01.sh
# Parameter      :
# Project        :
# Area           : Operation Report
# Summary period :
# Author         : Watcharin Ko.
# Date Created   : 2021-03-03
##########################################################################################
# Change History:
# Version   Changed By            Date            Descriptions
# ---------------------------------------------------------------------------------------
# 1.0       Watcharin Ko.         02-11-2020      Initial Version
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[16]}

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

PREV_DATA_DATE=$(date "+%Y%m%d" -d "${DATA_DATE} - 1 day")
NEXT_DATA_DATE=$(date "+%Y%m%d" -d "${DATA_DATE} + 1 day")

G_MNTH=$(date -d "${NEXT_DATA_DATE} - 1 month" +"%Y%m")
PREV2_G_MNTH=$(date -d "${NEXT_DATA_DATE} - 3 month" +"%Y%m")

echo "DATA_DATE=$DATA_DATE"
echo "PREV_DATA_DATE=${PREV_DATA_DATE}"
echo "NEXT_DATA_DATE=${NEXT_DATA_DATE}"
echo "G_MNTH=$G_MNTH"
echo "PREV2_G_MNTH=$PREV2_G_MNTH"

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

## -- Check Before Run
## -- Source SCD1 , SCD2 , T3
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
## -- Source ODS (T1)
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
