#!/bin/bash
##########################################################################################
# Script Name    : BILL_SNP_MNTH_BNPL_SUM.sh
# Parameter      : DateID
# Project        : Ebiz/OLAP
# Area           : Summary report - BILL_SNP_MNTH_BNPL_SUM
# Summary period : Monthly/Daily
# Author         : Kosin Y.
# Date Created   : 2022-12-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

## cd /usr/home/aepuser/OLAP/script/control
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export BYPASS_VALID="$2"
export BYPASS_POSTVALID="$3"
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[7]}


#if [[ "${DATA_DATE}" == "" ]]; then
#    DATA_DATE=`vsql -qtc "select to_char(current_date -1,'YYYYMMDD')"|awk '{print $1}' | head -1`
#fi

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
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"


## -- Check Before Run
if [ "X${BYPASS_VALID}" != "XY" ]
then
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"
fi

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
if [ "X${BYPASS_POSTVALID}" != "XY" ]
then
    Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"
fi

