#!/bin/bash
##########################################################################################
# Script Name : PreValidate_OLAP_IIC_IIC_WEEK_IC_CALLER_PROVNC_001.sh
# Parameter :
# Project :
# Area : XXXX
# Summary period :
# Author : XXXX.
# Date Created : 2020-XX-XX
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_XXX_Configuration.ksh

if [ $# -ne 2 ]
then
echo "usage: ksh PreValidate_OLAP_IIC_IIC_WEEK_IC_CALLER_PROVNC_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')

END_DATE="${YYYY}-${MM}-${DAYS_OF_MNTH}"

echo "END_DATE: ${END_DATE}"
DAYS_START=$(date -d "${END_DATE} 2 months" +'%j')
DAYS_END=$(date -d "${END_DATE}" +'%j')

DAYS_OF_MNTH=$((DAYS_END - DAYS_START))

### Check data has been completed run entirely month ###
for Table in PMT_T_PAYMENT_POSPAID_DAILY
do
SQL_STATE="
SELECT COUNT(NTWK_ACTY_START_DT) AS NO_OF_DAYS
FROM (
SELECT NTWK_ACTY_START_DT,COUNT(*) AS CNT 
FROM "${DB_COMMON}"."${Table}"
WHERE    NTWK_ACTY_START_DT BETWEEN LAST_DAY(ADD_MONTHS(${DATA_DATE},-2)) + INTERVAL 1 DAY AND LAST_DAY(${DATA_DATE})
GROUP BY NTWK_ACTY_START_DT
) T
"
NO_OF_RCRD=`impala -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`
echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
then
echo ERROR_MSG="${ERROR_MSG}### ERROR: Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
exit 1
else
echo "### Validate completed ###"
fi
done
