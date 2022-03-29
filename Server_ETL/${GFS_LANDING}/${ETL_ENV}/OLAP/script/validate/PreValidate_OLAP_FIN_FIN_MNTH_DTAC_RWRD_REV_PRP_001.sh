#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_MNTH_DTAC_RWRD_REV_PRP_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_MNTH_DTAC_RWRD_REV_PRP_001.sh <PROCESS_NAME> <DATA_DATE>"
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

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

srcTable="
FCT_USG_DAIL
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
FINANCE_A_CHARGE_DAILY
FINANCE_A_ADJUSTMENT_DAILY
FINANCE_A_TRANSFER_DAILY
FINANCE_A_RETURN_DAILY
"
echo "${srcCommonTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  select count(business_date) no_of_days 
  from ( select business_date,count(*) as cnt 
        from "${DB_COMMON}"."${Table}"  
      where business_date between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE 
	  and subr_type  = 'Prepaid'
	  and process_name in (
		'FIN_PRE_A_CHARGE_DAILY'
		,'FIN_PRE_A_ADJUSTMENT_DAILY'
		,'FIN_PRE_A_TRANSFER_DAILY'
		,'FIN_CPA_A_RETURN_DAILY'
		,'FIN_SOS_A_RETURN_DAILY'
	  )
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

## Check monthly have entirely data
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
