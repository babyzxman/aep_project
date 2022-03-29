#!/bin/bash
##########################################################################################
# Script Name    : REFILL_ADS_PP_RFLL_BALTF_MNTH.sh
# Parameter      : MonthID
# Project        : Ebiz/OLAP
# Area           : Summary report - ADS_PP_RFLL_BALTF_MNTH
# Summary period : Monthly/Daily
# Author         : Apicharn L.
# Date Created   : 2020-10-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[8]}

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
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT




#if [[ "${DATA_DATE}" == "" ]]; then
#    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
#fi

#echo "DATA_DATE=$DATA_DATE"
## Ebiz_OLAP_Master_Control.ksh DMS_T_ORDER_ITEM.cfg "${DATA_DATE}"
#echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
#${OLAP_MASTER_CONTROL} USG_A_VCE_USAGE_DAILY_impala.cfg "${DATA_DATE}"


#. /edge1/dtac/OLAP/engine/Ebiz_OLAP_Check_ODS_Source.ksh USG_A_VCE_USAGE_DAILY ${DATA_DATE}
#. /edge1/dtac/OLAP/engine/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${PREV_DATA_DATE}
