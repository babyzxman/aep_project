#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_OB_MNTH_PMT_HIST_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-09-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_PMT_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_OB_MNTH_PMT_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED=''
STATR_DT=''
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);	print $1 }')

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"
MONTH_NO="${YYYY}${MM}"

echo "STATR_DT: ${STATR_DT}"
echo "END_DATE: ${END_DATE}"


### Check ODS Sources
srcTable="
DIM_CCB_CS_SNRS_PCN
DIM_CCB_CS_SNRT
"
echo "${srcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


ProcTable="
SCD2_DWR_ACCT_CLASS_HIST
SCD1_DWR_CCB_CS_SUBR_PCN
DWL_PRIMARY_MSISDN_LKP
SCD2_DWR_CCB_STATUS_HIST
SUB_DIM_SBSCRPN_POP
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

### Check data has been completed run entirely month ###
ProcMnthAggTable="
DAIL_PMT_ALLC
"
echo "${ProcMnthAggTable}"|grep .|grep -v ^#|\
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


