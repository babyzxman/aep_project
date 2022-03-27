#!/bin/bash
##########################################################################################
# Script Name : PreValidate_OLAP_IIC_IIC_WEEK_IC_CALLER_PROVNC_001.sh
# Parameter :
# Project :
# Area : IIC
# Summary period :
# Author : Chutima K.
# Date Created : 2020-12-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IIC_Configuration.ksh

if [ $# -ne 2 ]
then
echo "ic: ksh PreValidate_OLAP_IIC_IIC_WEEK_IC_CALLER_PROVNC_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
CheckFlag="Y"

### Check data has been completed run entirely week ###
for Table in IC_USAGE_DAILY
do
SQL_STATE="
SELECT COUNT(NTWK_ACTY_START_DT) AS NO_OF_DAYS
FROM (
SELECT NAIU.NTWK_ACTY_START_DT,COUNT(*) AS CNT
FROM ${DB_COMMON}.${Table} NAIU
WHERE NTWK_ACTY_START_DT >= TO_DATE(CAST('${DATA_DATE}' AS TIMESTAMP) - INTERVAL 6 DAY)
AND NTWK_ACTY_START_DT <= '${DATA_DATE}'
GROUP BY NTWK_ACTY_START_DT
) T
"
NO_OF_RCRD=`impala -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`
echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
if [ 7 -ne ${NO_OF_RCRD} ]
then
ERROR_MSG="${ERROR_MSG}### ERROR: Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely week: Total run: ${NO_OF_RCRD} day(s), Expected: 7 days\n"
IS_COMPLETED="${IS_COMPLETED}|N"
else
IS_COMPLETED="${IS_COMPLETED}|Y"
fi
done

if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
echo -e ${ERROR_MSG}
CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
exit 1
fi


