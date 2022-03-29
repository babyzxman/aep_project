#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_B2B_SALE_PERM_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_B2B_SALE_PERM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

ERROR_MSG=''
IS_COMPLETED=''
STATR_DT=''
END_DATE=''
CheckFlag="Y"


## Check Source Ready
SrcTable="
DIM_DEF_MASTER_GROUP_NAME
DIM_DEF_MASTER_SERVICE_TYPE
DIM_DEF_SALEMAN_TARGET
"
echo "${SrcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

#Check data 1 month
srcOneMonthTable="
CLSTR_DAIL_NET_ADD
DAIL_POP_SUBR_REVN_CLT
CLSTR_DAIL_PACK_FEE
"
echo "${srcOneMonthTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT CAST(DAY_ID AS DATE)),DATEDIFF(DAY, ADD_MONTHS(DATE '"${DATA_DATE}"', -1), DATE '"${DATA_DATE}"') AS NO_OF_DAYS
            FROM "${DB_AGG}"."${Table}" 
            WHERE CAST(DAY_ID AS DATE) BETWEEN ADD_MONTHS(DATE '"${DATA_DATE}"', -1) AND DATE '"${DATA_DATE}"';
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`
  
  if [ ${CHECK_RCRD} -gt ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check 1 month data on table ${DB_AGG}.${Table} ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


srcOneMonthTable2="
SNP_DAIL_SUBR_PROFL
"
echo "${srcOneMonthTable2}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="SELECT COUNT(DISTINCT CAST(DT AS DATE)),DATEDIFF(DAY, ADD_MONTHS(DATE '"${DATA_DATE}"', -1), DATE '"${DATA_DATE}"') AS NO_OF_DAYS 
			FROM "${DB_AGG}"."${Table}" 
            WHERE OUTG_USR_FLG = 'Y' 
			AND ACCT_TYPE_CD = 1 
			AND DT BETWEEN ADD_MONTHS(DATE '"${DATA_DATE}"', -1) AND DATE '"${DATA_DATE}"'
  ;
  "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`

  #echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${CHECK_RCRD} -gt ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run: Total run: ${NO_OF_RCRD} day(s), Expected: ${CHECK_RCRD} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi

ProcTable="
SUB_MAST_CORP_GRP
SUB_CLSTR_DAIL_NET_ADD
FIN_DAIL_POP_SUBR_REVN_CLT
SUB_CLSTR_DAIL_PACK_FEE
SUB_SNP_DAIL_SUBR_PROFL
SUB_SNP_DAIL_SUBR_PROFL_UPD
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


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
