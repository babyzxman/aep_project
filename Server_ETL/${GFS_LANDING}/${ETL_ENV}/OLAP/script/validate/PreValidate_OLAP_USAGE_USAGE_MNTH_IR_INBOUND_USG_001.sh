#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_MNTH_IR_INBOUND_USG.sh
# Parameter      :
# Project        : AEP
# Area           : Usage
# Summary period :
# Author         : Thanyalak S..
# Date Created   : 2021-03-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_USAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_MNTH_IR_INBOUND_USG.sh <PROCESS_NAME> <DATA_DATE>"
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

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done
#
#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi

### Check data has been completed run entirely month ###
for Table in DAIL_IR_INBOUND_USG
do
SQL_STATE="
select count(rec_start_dt::date) no_of_days
from ( select rec_start_dt::date,count(*) as cnt
       from "${DB_AGG}"."${Table}"
           where rec_start_dt::date between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE
           group by rec_start_dt::date
) t
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

  echo "### INFO: Checking table ${DB_AGG}.${Table} >> Day of mnth = ${DAYS_OF_MNTH}, no of rcrd = ${NO_OF_RCRD} ###"
#  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
#  then
#        ERROR_MSG="${ERROR_MSG}### ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
#        IS_COMPLETED="${IS_COMPLETED}|N"
#   else
#        IS_COMPLETED="${IS_COMPLETED}|Y"
#  fi
if [ ${DAYS_OF_MNTH} == ${NO_OF_RCRD} ]
then 
	#IS_COMPLETED="${IS_COMPLETED}|Y"
	CheckFlag="Y"
else
	#IS_COMPLETED="${IS_COMPLETED}|N"
	CheckFlag="N"
fi

done

#if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
#then
#        echo -e ${ERROR_MSG}
        #CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
