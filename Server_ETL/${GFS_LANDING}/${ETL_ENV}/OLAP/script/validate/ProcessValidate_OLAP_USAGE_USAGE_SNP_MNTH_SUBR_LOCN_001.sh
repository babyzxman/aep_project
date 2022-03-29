#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_SNP_MNTH_SUBR_LOCN_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Thanyalak S.
# Date Created   : 2020-11-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_SNP_MNTH_SUBR_LOCN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi


PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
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

##-- CHECK PROCESS AS OF BUSINESS DATE

SQL_STATE="
select count(distinct dt) 
from DTPVTA.SNP_DAIL_SUBR_LOCN
where dt between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE
"
NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

echo "NO_OF_RCRD: ${NO_OF_RCRD}"  
echo "DAYS_OF_MNTH: ${DAYS_OF_MNTH}"

echo "### INFO: Checking table DTPVTA.SNP_DAIL_SUBR_LOCN ###"

if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
then
	ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.SNP_DAIL_SUBR_LOCN  did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	IS_COMPLETED="${IS_COMPLETED}|N"
else
	IS_COMPLETED="${IS_COMPLETED}|Y"
fi

## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
        echo -e ${ERROR_MSG}
        CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

#if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
#then
#	echo -e ${ERROR_MSG}
#	CheckFlag="N"
#fi

#if [ ${CheckFlag} = "N" ]
#then
#  exit 1
#fi
