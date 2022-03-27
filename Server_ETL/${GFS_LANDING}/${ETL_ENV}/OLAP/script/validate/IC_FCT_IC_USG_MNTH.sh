#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IC_IC_FCT_IC_USG_MNTH_001.sh
# Parameter      :
# Project        : 
# Area           : Payment
# Summary period :
# Author         : Chutima K.
# Date Created   : 2020-12-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IC_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IC_IC_FCT_IC_USG_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
STATR_DT=''
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);   print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);     print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"

echo "STATR_DT: ${STATR_DT}"
echo "END_DATE: ${END_DATE}"



### Check data has been completed run entirely month ###
for Table in FCT_IC_USG
do
SQL_STATE="
select count(business_date) no_of_days
from ( select business_date,count(*) as cnt
       from "${DB_COMMON}"."${Table}"
           where business_date between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE
           group by business_date
) t
"
  NO_OF_RCRD=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`

  echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
        IS_COMPLETED="${IS_COMPLETED}|N"
   else
        S_COMPLETED="${IS_COMPLETED}|Y"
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

