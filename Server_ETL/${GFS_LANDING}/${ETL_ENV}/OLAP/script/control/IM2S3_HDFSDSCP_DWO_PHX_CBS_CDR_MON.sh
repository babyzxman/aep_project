#!/bin/bash
##########################################################################################
# Script Name    : IM2S3_HDFSDSCP_DWO_PHX_CBS_CDR_MON.sh
# Parameter      : DATA_DATE
# Project        : Ebiz/OLAP
# Area           : Common - PHX CDR
# Summary period : Daily
# Author         : NARUEBEJ h.
# Date Created   : 2020-08-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export BYPASSVALID="$2"
export VSQL_USER='aepvuser'
export PROCESS_NAME=$(basename ${0%.*})
export AREA=${PROCESS_AREA[50]}
# PROCESS_AREA[50]=HDFSDSCP

if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

## -- GET CYCLE NO
#Func_Bill_Cycle ${DATA_DATE}

echo "Business date = ${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data

## -- END SCRIPT
