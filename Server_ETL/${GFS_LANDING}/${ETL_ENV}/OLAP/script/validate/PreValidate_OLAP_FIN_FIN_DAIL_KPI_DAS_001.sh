#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_KPI_DAS_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-04-07
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_KPI_DAS_001.sh <PROCESS_NAME> <DATA_DATE>"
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
PREV_DATA_DATE2=$(date -d "${DATA_DATE} - 2 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##Check data last 3 months till current
srcThreeMonthTable="
#IM_OMR_EXT_CI
"
echo "${srcThreeMonthTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT CAST(ITEMSTARTDATETIME AS DATE)),(DATEDIFF(DAY,ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,6)||'01' AS DATE),-3),DATE'"${DATA_DATE}"'))+1 AS NO_OF_DAYS
      FROM "${DB_AGG}"."${Table}"
      WHERE CAST(ITEMSTARTDATETIME AS DATE) BETWEEN ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,6)||'01' AS DATE),-3) AND DATE'"${DATA_DATE}"';
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

##Check data last 12 months till current
srcTable="
CLSTR_DAIL_KEY_KPI
DAIL_SUM_NET_ADD
CLSTR_DAIL_PACK_FEE
DAIL_SUM_PP_REVN
DAIL_POP_SUBR_REVN_CLT_TTL
"
echo "${srcTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT DAY_ID),(DATEDIFF(DAY,ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12),DATE'"${DATA_DATE}"'))+1 AS NO_OF_DAYS
  FROM  "${DB_AGG}"."${Table}"
  WHERE DAY_ID BETWEEN ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12) AND DATE'"${DATA_DATE}"';
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

srcDTTable="
FCT_DAIL_TOPPING
"
echo "${srcDTTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT DT),(DATEDIFF(DAY,ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12),DATE'"${DATA_DATE}"'))+1 AS NO_OF_DAYS
  FROM  "${DB_AGG}"."${Table}"
  WHERE DT BETWEEN ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12) AND DATE'"${DATA_DATE}"';
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

##Check data last 12 months till current - 1 day
srcOneDayTable="
DAIL_KPI_ACTV_CALLER_DAS
"
echo "${srcOneDayTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT DAY_ID),(DATEDIFF(DAY,ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12),DATE'"${DATA_DATE}"' - 1))+1 AS NO_OF_DAYS
  FROM  "${DB_AGG}"."${Table}"
  WHERE DAY_ID BETWEEN ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12) AND DATE'"${DATA_DATE}"' - 1;
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

##Check data last 12 months till current - 2 days
srcTwoDayTable="
#DAIL_NPS_SURVEY
#DAIL_IC_CALLER_GA_TMBN
#DAIL_IC_CALLER_RATIO
"
echo "${srcTwoDayTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT CAST(REC_START_DT AS DATE)),(DATEDIFF(DAY,ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12),DATE'"${DATA_DATE}"' - 2))+1 AS NO_OF_DAYS
  FROM  "${DB_AGG}"."${Table}"
  WHERE CAST(REC_START_DT AS DATE) BETWEEN ADD_MONTHS(CAST(SUBSTR('"${DATA_DATE}"',1,4)||'-01-01' AS DATE),-12) AND DATE'"${DATA_DATE}"' - 2;
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne ${CHECK_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

#Check Process
ProcTable="
SUB_SBSCRPN_LOGIC
SCD2_DWR_DEF_CLSTR_MAST_HIST
SCD2_DWR_DEF_CLSTR_PACK_FEE_HIST
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
FIN_FCT_DAIL_TOPPING
FIN_CLSTR_DAIL_KEY_KPI
SUB_DAIL_SUM_NET_ADD
SUB_CLSTR_DAIL_PACK_FEE
FIN_DAIL_SUM_PP_REVN
FIN_DAIL_POP_SUBR_REVN_CLT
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

## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi



#Check Process
ProcTable="
USAGE_DAIL_KPI_ACTV_CALLER_DAS
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi



#Check Process
ProcTable="
CMPGN_DAIL_NPS_SURVEY
IC_DAIL_IC_CALLER_GA_TMBN
IC_DAIL_IC_CALLER_RATIO
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE2}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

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
