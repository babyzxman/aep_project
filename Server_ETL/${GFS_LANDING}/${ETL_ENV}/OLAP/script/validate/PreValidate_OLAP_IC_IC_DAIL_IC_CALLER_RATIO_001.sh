#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IC_IC_FCT_IC_USG_MNTH_001.sh
# Parameter      :
# Project        : 
# Area           : IC
# Summary period :
# Author         : Chutima K.
# Date Created   : 2020-12-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IC_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "ic: ksh PreValidate_OLAP_IC_IC_FCT_IC_USG_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED=''
STATR_DT=''
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);   print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);     print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}-${MM}-01"
END_DATE="${YYYY}-${MM}-${DAYS_OF_MNTH}"

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
PREV_DATA_2DATE=$(date -d "${DATA_DATE} - 2 day" +'%Y%m%d')
PREV_DATA_7DATE=$(date -d "${DATA_DATE} - 7 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

echo "Checking DTPVTA.DAIL_IC_CALLER_GA_TMBN from ${PREV_DATA_7DATE} to ${PREV_DATA_DATE}."

### Check data has been completed run entirely month ###

for i in 7 6 5 4 3 2 1

do

CHECK_DATE=$(date -d "${DATA_DATE} - $i day" +'%Y%m%d')

ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} IC_DAIL_IC_CALLER_GA_TMBN ${CHECK_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

done

