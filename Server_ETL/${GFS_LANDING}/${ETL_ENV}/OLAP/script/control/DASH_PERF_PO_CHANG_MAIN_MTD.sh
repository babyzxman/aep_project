#!/bin/bash
##########################################################################################
# Script Name    : DASH_CVM_PERF_PO_CHANG_MAIN_MTD.sh
# Parameter      : DATE_DATE
# Project        : Dashboard
# Area           : Dashnoard
# Summary period : Daily
# Author         : NARUEBEJ H.
# Date Created   : 2021-09-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[31]}

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 0 day" +'%Y%m%d')
fi

## -- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

TMP_DATE=$(vsql -qtc "SELECT to_char(max(run_date),'yyyymmdd') FROM DTPVTT.VOL_TEMP_RUN_DATE_LST;" | awk '{print $1}')

echo "DATA_DATE=$DATA_DATE"
echo " TMP_DATE=$TMP_DATE"

  if [[ "${DATA_DATE}" != "${TMP_DATE}" ]]
  then
      echo "###############################################################"
      echo "Parameter Date: ${DATA_DATE} and ${TMP_DATE} date on DTPVTT.VOL_TEMP_RUN_DATE_LST temporary table are not updated which this table create by DASH_VOL_TEMP_RUN_DATE_LST_MTD Process"
      echo "Please Execute DASH_VOL_TEMP_RUN_DATE_LST_MTD process by ${DATA_DATE} business date first."
      echo "Cautious:"
      echo "   The DTPVTT.VOL_TEMP_RUN_DATE_LST Table is used in many MTD Process."
      exit 4
  fi

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
. ${PATH_ENGINE}/aep_reconcile.sh -job ${PROCESS_NAME} -bd ${DATA_DATE}

## -- END SCRIPT


