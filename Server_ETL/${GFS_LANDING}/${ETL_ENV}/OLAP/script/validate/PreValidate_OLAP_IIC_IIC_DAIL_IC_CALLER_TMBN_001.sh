#!/bin/bash
##########################################################################################
# Script Name :  PreValidate_OLAP_IIC_DAIL_IC_CALLER_TMBN_001.sh 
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
echo "ic: ksh PreValidate_OLAP_IIC_DAIL_IC_CALLER_TMBN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
CheckFlag="Y"
NO_OF_RCRD=0

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')
DD=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 7, 2); print $1 }')

CHECK_DATE="${YYYY}-${MM}-${DD}"


echo "CHECK_DATE: ${CHECK_DATE}"
echo "DAY_START_DATE: ${DAY_START_DATE}"

DAYS=15

### Check data has been completed run entirely week ###
echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"

for Table in IC_USAGE_DAILY
do
SQL_STATE="
SELECT COUNT(data_date) AS NO_OF_DAYS
FROM (
SELECT data_date,COUNT(*) AS CNT
FROM "${DB_COMMON}"."${Table}"
WHERE    data_date  BETWEEN DATE_SUB('${CHECK_DATE}',15)  AND DATE_SUB('${CHECK_DATE}',1) 
GROUP BY  data_date
HAVING COUNT(1) > 4000000
) T
"
NO_OF_RCRD=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`

echo "### no of rec ### ${NO_OF_RCRD}"
if [ ${DAYS} -ne ${NO_OF_RCRD:--1} ]
then
echo ERROR_MSG="${ERROR_MSG}### ERROR: Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS} days\n"
exit 1
else
echo "### Validate completed ###"
fi
done

