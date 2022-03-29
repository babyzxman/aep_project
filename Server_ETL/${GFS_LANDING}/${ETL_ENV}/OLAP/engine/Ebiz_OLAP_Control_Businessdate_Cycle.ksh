#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Control_Businessdate_Cycle.ksh                              #
# Description    : Convert date to date of bill cycle                                    #
# Parameter      :                                                                       #
# Version        : Version 1.0                                                           #
# Create Date    : 14-SEP-2020                                                           #
# Author         : Paradee L.                                                            #
# Usage          : Input date parameter must be the schduling date of the process (cycle)#
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

RUN_DATE=$1
if [ "${RUN_DATE}" == "" ]
then
  RUN_DATE=$(date +'%Y%m%d')
fi

RUN_PERD=`echo ${RUN_DATE} | cut -b1-6`
DAY_DD=`echo ${RUN_DATE} | cut -b7-8`

RESULT=`vsql -qtc "SELECT TRIM(CYCLE_DAY)||'|'||TO_CHAR(DATE'${RUN_DATE}'-1,'YYYYMM') FROM DTPVTL.T_OLAP_CYCLE_CFG WHERE RUN_DAY = '${DAY_DD}';" | awk '{print $1}'`

CYCLE_DD=`echo ${RESULT} | cut -d"|" -f1`
PREV_PERD=`echo ${RESULT} | cut -d"|" -f2`

if [ "${CYCLE_DD}" == "" ]
then
  echo "ERROR: Input parameter is not valid for process (cycle)"
  exit 1
fi

if [ ${DAY_DD} == "01" ]
then
  BUSINESS_DATE="${PREV_PERD}28"
else
  BUSINESS_DATE="${RUN_PERD}${CYCLE_DD}"
fi

echo "INFO: BUSINESS_DATE=${BUSINESS_DATE}"

