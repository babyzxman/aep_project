#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REFILL_REFILL_EDW_RTS_BFARI069_RPT_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-11-26
# Date Modified  : 2021-06-24 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REFILL_REFILL_EDW_RTS_BFARI069_RPT_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
SQL_LAST_MONTH="SELECT (LAST_DAY(ADD_MONTHS('${DATA_DATE}'::DATE,-1))) AS DATE_DATE
FROM DTPVTA.GEOG_CLDR LIMIT 1;"

PREV_MONTH_LDATE=`vsql -qtc "${SQL_LAST_MONTH}"`
PREV_MONTH_LDATE1=$(date -d "${PREV_MONTH_LDATE}" +'%Y%m%d')
echo "PREV_MONTH_LDATE: $PREV_MONTH_LDATE"

for CheckProcess in REFILL_DAIL_PRP_RFLL_7_ELEVEN_1ST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_MONTH_LDATE1}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi