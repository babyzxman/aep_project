#!/bin/bash
##########################################################################################
# Script Name    : OPR_AH_HIST.sh
# Parameter      :
# Project        :
# Area           : Operation Report
# Summary period :
# Author         : Chusakulchat R.
# Date Created   : 2020-12-18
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

#VALID_QUERY1=$(echo "

#SELECT (GREG_MTH_ID - 1) AS G_MNTH
#FROM DTPVTA.GEOG_CLDR A WHERE GREG_DT_DT = DATE'${DATA_DATE}' + 1;

#")

#$(vsql -qtc "${VALID_QUERY1}" | awk '{print $1}')

#VALID_QUERY2=$(echo "

#SELECT MOD((GREG_MTH_ID - 1),100) AS mnth
#FROM DTPVTA.GEOG_CLDR A WHERE GREG_DT_DT = DATE'${DATA_DATE}' + 1;

#")

#mnth=$(vsql -qtc "${VALID_QUERY2}" | awk '{print $1}')

VALID_QUERY2=$(echo "
SELECT (GREG_MTH_ID - 1)||'|'||MOD((GREG_MTH_ID - 1),100)
FROM DTPVTA.GEOG_CLDR A WHERE GREG_DT_DT = DATE'${DATA_DATE}' + 1;
")

G_DATE=`vsql -qtc "${VALID_QUERY2}" | awk '{print $1}'`
G_MNTH=`echo ${G_DATE} | cut -d"|" -f1`
mnth=`echo ${G_DATE} | cut -d"|" -f2`

    if [ ${mnth} -eq 0 ]
    then
        G_MNTH=`expr ${G_MNTH} - 88`
    fi

## -- Get information for Check Source
#CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

#CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
#PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
#PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

echo "DATA_DATE=$DATA_DATE"
echo "G_MNTH=$G_MNTH"
echo "mnth=$mnth"

## -- Check Before Run
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

## -- Reconcile Data
#Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
