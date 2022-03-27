#!/bin/bash
##########################################################################################
# Script Name : PreValidate_OLAP_IIC_IIC_IC_USAGE_DAILY_BILL_001.sh
# Parameter :
# Project :
# Area : IC
# Summary period :
# Author : Chutima K.
# Date Created : 2020-12-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IIC_Configuration.ksh

if [ $# -ne 2 ]
then
echo "ic: ksh PreValidate_OLAP_IIC_IIC_IC_USAGE_DAILY_BILL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
CheckFlag="Y"
NO_OF_RCRD=0

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END {print DAYS}')

#START_DT="${YYYY}-${MM}-01"
DAY_END_DATE="${YYYY}-${MM}-${DAYS_OF_MNTH}"

##DAYS_START=$(date -d "${END_DATE} 2 months" +'%j')
##DAYS_END=$(date -d "${END_DATE}" +'%j')

SECOND_START_DATE=$(date -d "${END_DATE} - 2 months" +'%s')
SECOND_END_DATE=$(date -d "${END_DATE}" +'%s')

echo "DAY_END_DATE: ${DAY_END_DATE}"


echo "SECOND_START_DATE: ${SECOND_START_DATE}"
echo "SECOND_END_DATE: ${SECOND_END_DATE}"

DAYS=$(echo "$(((SECOND_END_DATE - SECOND_START_DATE + 86400)/86400))" | bc)

echo "DAYS = ${DAYS}"

#DAYS=$(echo "(`date -d $DAY_END_DATE +%s` - `date -d $DAY_START_DATE +%s`)/86400" | bc)
### Check data has been completed run entirely week ###
#for Table in IC_USAGE_DAILY
for Table in IC_POSTPAID_USAGE_MONTHLY
do
SQL_STATE="
SELECT COUNT(NTWK_ACTY_START_DT) AS NO_OF_DAYS
FROM (
SELECT NTWK_ACTY_START_DT,COUNT(*) AS CNT
FROM "${DB_COMMON}"."${Table}"
WHERE    NTWK_ACTY_START_DT BETWEEN LAST_DAY(ADD_MONTHS('${DAY_END_DATE}',-2)) + INTERVAL 1 DAY AND LAST_DAY('${DAY_END_DATE}')
GROUP BY NTWK_ACTY_START_DT
) T
"
NO_OF_RCRD=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`

echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
echo "### no of rec ### ${NO_OF_RCRD}"
if [ ${DAYS} -ne ${NO_OF_RCRD} ]
then
echo ERROR_MSG="${ERROR_MSG}### ERROR: Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS} days\n"
exit 1
else
echo "### Validate completed ###"
fi
done

