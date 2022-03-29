#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_REFILL_REFILL_MNTH_RFLL_SOS_STAT_AMT_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2021-01-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_MINING_Configuration.ksh


if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_MINING_MINING_BS_RFLL_OTH_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

ERROR_MSG=''
IS_COMPLETED='Y'
STATR_DT=''
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);	print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"

echo "STATR_DT: ${STATR_DT}"
echo "END_DATE: ${END_DATE}"

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
##-- Check data has been completed run entirely month
##########################################################################################
for Table in REFILL_T_RECHARGE_DAILY FINANCE_A_RETURN_DAILY FINANCE_A_ADJUSTMENT_DAILY
do
SQL_STATE="
select count(business_date) no_of_days 
from ( select business_date,count(*) as cnt 
       from "${DB_COMMON}"."${Table}"  
	   where business_date between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE 
	   group by business_date 
) t
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
  echo "Day of Month: ${DAYS_OF_MNTH}"
  echo "No of records: ${NO_OF_RCRD}"

  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	IS_COMPLETED="${IS_COMPLETED}|N"
   else
	IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
 
  echo "IS_COMPLETED: ${IS_COMPLETED}"
 echo "CheckFlag: ${CheckFlag}"
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi
echo "CheckFlag: ${CheckFlag}"
if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
done

