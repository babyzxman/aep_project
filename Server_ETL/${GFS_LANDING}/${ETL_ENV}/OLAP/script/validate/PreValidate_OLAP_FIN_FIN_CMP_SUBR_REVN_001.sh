#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_CMP_SUBR_REVN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-04-05
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CMP_SUBR_REVN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
IS_COMPLETED=""

#SUB_SNP_MNTH_SUBR_ANLS
#Check date for 60 days
ProcSixtyTable=" 
FCT_DAIL_REVN_DETL
DAIL_VAS_REG
"
echo "${ProcSixtyTable}"|grep .|grep -v ^#|\
while read Table
do
SQL_STATE="SELECT COUNT(DISTINCT BUSINESS_DATE) AS NO_RDS
  FROM "${DB_AGG}"."${Table}"  
  WHERE BUSINESS_DATE BETWEEN  (DATE '"${DATA_DATE}"'-59) AND DATE '"${DATA_DATE}"';
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne 60 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for 60 days: Total run: ${NO_OF_RCRD} day(s).\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


ProcSixtyTable2="
SNP_DAIL_SLNT 
"
echo "${ProcSixtyTable2}"|grep .|grep -v ^#|\
while read Table
do
SQL_STATE="SELECT COUNT(DISTINCT DT) AS NO_RDS
  FROM "${DB_AGG}"."${Table}"  
  WHERE DT BETWEEN  (DATE '"${DATA_DATE}"'-59) AND DATE '"${DATA_DATE}"';
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne 60 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for 60 days: Total run: ${NO_OF_RCRD} day(s).\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


#Check date for 120 days
ProcOnTwentyTable="
FCT_DAIL_REVN
CLSTR_DAIL_SUBR_PP_REVN
"
echo "${ProcOnTwentyTable}"|grep .|grep -v ^#|\
while read Table
do
SQL_STATE="SELECT COUNT(DISTINCT BUSINESS_DATE) AS NO_RDS
  FROM "${DB_AGG}"."${Table}"  
  WHERE BUSINESS_DATE BETWEEN  (DATE '"${DATA_DATE}"'-119) AND DATE '"${DATA_DATE}"';
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`
  
  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  if [ ${NO_OF_RCRD} -ne 120 ]
  then
	  ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for 120 days: Total run: ${NO_OF_RCRD} day(s).\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${Table} (${DATA_DATE}) ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done

ProcTable="
SUB_SBSCRPN_LOGIC
SUB_CMP_SUBR_PROF
FIN_FADD_FCT_DAIL_REVN_DETL
FIN_FOTH_FCT_DAIL_REVN_DETL
FIN_FMAI_FCT_DAIL_REVN_DETL
FIN_CHRG_FCT_DAIL_REVN_DETL
FIN_DAIL_VAS_REG
FIN_FCT_DAIL_REVN
FIN_CLSTR_DAIL_SUBR_PP_REVN
USAGE_SNP_DAIL_SLNT 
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

# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi

if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
