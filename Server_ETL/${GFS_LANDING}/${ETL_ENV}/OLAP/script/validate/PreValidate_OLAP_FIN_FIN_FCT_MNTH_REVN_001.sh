#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_FCT_MNTH_REVN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_FCT_MNTH_REVN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
ERROR_MSG=''
IS_COMPLETED=''
STATR_DT=''
END_DATE=''


YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);	print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"
MONTH_NO="${YYYY}${MM}"

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

#
#ProcTable="
#USAGE_FCT_USG_MNTH
#"

#echo "${ProcTable}"|grep .|grep -v ^#|\
#while read Table
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${END_DATE} ${Table} ${END_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

ProcTable="
FCT_USG_MNTH 
"
echo "${cycleTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT COUNT(*) AS CYCLES
  FROM (
    SELECT DISTINCT CAST(REC_START_DT AS DATE) FROM "${DB_AGG}"."${Table}"
    WHERE DT = DATE '${END_DATE}'
  ) T"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking cycle table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -lt 7 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely cycles: Total run: ${NO_OF_RCRD} cycle(s), Expected: 7 cycles\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


#FCT_MNTH_BILL
SQL_STM="
SELECT COUNT(DISTINCT INV_TYPE_CD) AS INV_TYPE_CD 
  FROM ${DB_AGG}.FCT_MNTH_BILL
  WHERE MNTH_ID = ${MONTH_NO}
"
RET_RESULT=`vsql -qtc "${SQL_STM}" |awk '{print $1}' | head -1`
if [ ${RET_RESULT} -eq 2 ]
  then
	echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.FCT_MNTH_BILL (${MONTH_NO}) ... completed"
  else
	echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check INV_TYPE_CD of Table ${DB_AGG}.FCT_MNTH_BILL (${MONTH_NO}) ... Failed"
	IS_COMPLETED="${IS_COMPLETED}|N"
fi


cycleTable="
FCT_MNTH_BILL_SUBR
FCT_MNTH_BILL
"
echo "${cycleTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT COUNT(*) AS CYCLES
  FROM (
    SELECT DISTINCT BILL_CYCL FROM "${DB_AGG}"."${Table}"
    WHERE MNTH_ID=${MONTH_NO}
  ) T"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking cycle table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -lt 7 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely cycles: Total run: ${NO_OF_RCRD} cycle(s), Expected: 7 cycles\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


srcTable="
DAIL_VAS_REG
SBSCRPN_LOGIC
"
echo "${srcTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  select count(business_date) no_of_days 
  from ( select business_date,count(*) as cnt 
        from "${DB_AGG}"."${Table}"  
      where business_date between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE 
      group by business_date 
  ) t
  "
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


srcCommonTable="
FINANCE_A_RETURN_DAILY
FINANCE_A_CHARGE_DAILY
FINANCE_A_TRANSFER_DAILY
FINANCE_A_ADJUSTMENT_DAILY
PMT_T_PAYMENT_POSPAID_DAILY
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
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


## Check all conditions
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi


# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
