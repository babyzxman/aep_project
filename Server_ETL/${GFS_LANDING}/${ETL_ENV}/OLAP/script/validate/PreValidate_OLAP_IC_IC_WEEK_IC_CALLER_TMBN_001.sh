#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IC_IC_FCT_IC_USG_001.sh
# Parameter      : 
# Project        : 
# Area           : IC
# Summary period : 
# Author         : Chutima K.
# Date Created   : 2020-12-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
 
if [ $# -ne 2 ]
then
  echo "ic: ksh PreValidate_OLAP_IC_IC_FCT_IC_USG_001.sh <PROCESS_NAME> <DATA_DATE>"
fi
 
PROCESS_NAME=$1
DATA_DATE=$2
 
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
CHECK_DATE=$(date -d "${DATA_DATE}" +'%Y-%m-%d')
 
## Check Source Ready
CheckFlag="Y"
 
for Table in DWB_NTWRK_IC  
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
    exit 1
  fi
done

SQL_STATE="
select count(1)
from DTPVTA.SNP_DAIL_SUBR_LOCN
where dt = '${CHECK_DATE}' 
"
NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

echo "NO_OF_RCRD: ${NO_OF_RCRD}"

echo "### INFO: Checking table DTPVTA.SNP_DAIL_SUBR_LOCN ###"

if [ ${NO_OF_RCRD} -lt 20000000 ]
then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table DTPVTA.SNP_DAIL_SUBR_LOCN  did not completed run for date ${DATE_DATE}: Total count: ${NO_OF_RCRD} records, Expected: more than 20,000,000  records.\n"
        IS_COMPLETED="${IS_COMPLETED}|N"
else
        IS_COMPLETED="${IS_COMPLETED}|Y"
fi

if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
        echo -e ${ERROR_MSG}
        CheckFlag="N"
	exit 1
fi

 
if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
 
