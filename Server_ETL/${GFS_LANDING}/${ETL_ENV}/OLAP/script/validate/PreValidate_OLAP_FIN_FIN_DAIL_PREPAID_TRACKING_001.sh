#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_PREPAID_TRACKING_001.sh
# Parameter      : Process_Name, Data_Date
# Project        : AEP
# Area           : FINANCE
# Summary period :
# Author         : Puvadee I.
# Date Created   : 2021-05-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CLSTR_DAIL_KEY_KPI_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ERROR_MSG=''
IS_COMPLETED=''

#LAST_4_MONTH_DATE,MAX_INSERT_DATE
src4MnthsTable="
CLSTR_DAIL_NET_ADD
"
echo "${src4MnthsTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT COUNT(DISTINCT DAY_ID),DATEDIFF(DAY, (ADD_MONTHS(DATE '"${DATA_DATE}"' -1 ,-4)-(day(DATE '"${DATA_DATE}"')-2)), DATE '"${DATA_DATE}"')+1 AS NO_OF_DAYS
  FROM "${DB_AGG}"."${Table}" 
  WHERE DAY_ID BETWEEN (ADD_MONTHS(DATE '"${DATA_DATE}"' -1 ,-4)-(day(DATE '"${DATA_DATE}"')-2)) AND DATE '"${DATA_DATE}"';
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`
  
  if [ ${CHECK_RCRD} -ne ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check 4 months data on table ${DB_AGG}.${Table} ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

ProcTable="
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
DMS_MAST_DMS_PRTNR_INFO
FIN_CHRG_FCT_DAIL_REVN_DETL
FIN_CLSTR_DAIL_SUBR_PP_REVN
FIN_DAIL_VAS_REG
FIN_FADD_FCT_DAIL_REVN_DETL
FIN_FCT_DAIL_REVN
FIN_FMAI_FCT_DAIL_REVN_DETL
FIN_FOTH_FCT_DAIL_REVN_DETL
SUB_DIM_SIM_SPCL_TYPE
SUB_DIM_SUBR_PROFL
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


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


