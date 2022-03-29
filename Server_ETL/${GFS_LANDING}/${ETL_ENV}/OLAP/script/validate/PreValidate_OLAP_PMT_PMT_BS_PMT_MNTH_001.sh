#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_BS_PMT_MNTH_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_PMT_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_BS_PMT_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
STATR_DT=''
END_DATE=''


YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);	print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"
MONTH_NO="${YYYY}${MM}"

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


#6 months check :
srcTable="
PMT_T_PAYMENT_POSPAID_DAILY
"
echo "${srcTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  select count(business_date) no_of_days, (DATEDIFF(DAY, (ADD_MONTHS(DATE '"${END_DATE}"',-6) +1 ), '"${END_DATE}"'::DATE )+1) AS check_days
    from ( 
        select business_date
          from "${DB_COMMON}"."${Table}"  
          where CAST(PMT_DTTM AS DATE) between (ADD_MONTHS(DATE '"${END_DATE}"',-6) +1 ) and '"${END_DATE}"'::DATE 
          group by business_date 
    ) t
   "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
    IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

#Common Check 1 month
srcCommonTable="
PMT_T_PAYMENT_ALLOC_DAILY
"
echo "${srcCommonTable}"|grep .|grep -v ^#|\
while read Table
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
  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

#Check 7 cycles
cycleTable="
BILL_T_INVOICE
"
echo "${cycleTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT COUNT(*) AS CYCLES
  FROM (
    SELECT DISTINCT BILL_CYCL FROM "${DB_COMMON}"."${Table}"
    WHERE BILL_MNTH=${MONTH_NO}
  ) T"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking cycle table ${DB_COMMON}.${Table} ###"
  if [ ${NO_OF_RCRD} -lt 7 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_COMMON}.${Table} did not completed run for entirely cycles: Total run: ${NO_OF_RCRD} cycle(s), Expected: 7 cycles\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

ProcTable="
SUB_SBSCRPN_LOGIC
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi

# PrevTable="
# "
# echo "${PrevTable}"|grep .|grep -v ^#|\
# while read Table
# do
#   ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#   if [ $? -ne 0 ]
#   then
#     CheckFlag="N"
#   fi
# done
 

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
