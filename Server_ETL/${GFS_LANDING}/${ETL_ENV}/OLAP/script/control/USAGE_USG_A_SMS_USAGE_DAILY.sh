#!/bin/bash
##########################################################################################
# Script Name    : USAGE_USG_A_SMS_USAGE_DAILY.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - USAGE_USG_A_SMS_USAGE_DAILY
# Summary period : Monthly/Daily
# Author         : Thanyalak S.
# Date Created   : 2020-09-23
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
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

#CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
#PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

ksh /gfs_landing1/dtac/spark/shell/run_sync_v2h.sh DTPVTT.DIM_DEF_CBS_MAST_SHORTNUM_OPTR_TMP1_SMS DIM_SHORTNUM_OPTR_TMP1_SMS
ksh /gfs_landing1/dtac/spark/shell/run_sync_v2h.sh DTPVTT.TMP_DIM_CBS_TB_COUNTRYDEF_TMP1_SMS DIM_COUNTRYDEF_TMP1_SMS
ksh /gfs_landing1/dtac/spark/shell/run_sync_v2h.sh DTPVTT.DWR_DIM_USG_SVC_TYPE_TMP1_SMS DWR_DIM_USG_SVC_TYPE_SMS
## -- END SCRIPT





#if [[ "${DATA_DATE}" == "" ]]; then
#    DATA_DATE=`vsql -qtc "select to_char(current_date,'YYYYMMDD')"|awk '{print $1}' | head -1`
#fi

#echo "DATA_DATE=$DATA_DATE"
## Ebiz_OLAP_Master_Control.ksh DMS_T_ORDER_ITEM.cfg "${DATA_DATE}"
#echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
#${OLAP_MASTER_CONTROL} USG_A_VCE_USAGE_DAILY_vertica.cfg "${DATA_DATE}"




