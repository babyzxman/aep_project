#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_FCT_MNTH_REVN_ANLS_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-30
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_FCT_MNTH_REVN_ANLS_001.sh <PROCESS_NAME> <DATA_DATE>"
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
MONTH_ID="${YYYY}${MM}"

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

src3MnthsTable="
DAIL_POP_SUBR_REVN_CLT
CLSTR_DAIL_SUBR_PP_REVN
FCT_DAIL_REVN_DETL
"
echo "${src3MnthsTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  select count(business_date) no_of_days, (DATEDIFF(DAY, ADD_MONTHS(DATE '"${STATR_DT}"',-2) , '"${END_DATE}"'::DATE )+1) AS check_days
    from ( 
        select business_date,count(*) as cnt 
          from "${DB_AGG}"."${Table}"  
          where business_date between ADD_MONTHS(DATE '"${STATR_DT}"',-2) and '"${END_DATE}"'::DATE 
          group by business_date 
    ) t
   "
  RET_RESULT=`vsql -qtc "${SQL_STATE}"`
  NO_OF_RCRD=`echo $RET_RESULT |awk '{print $1}'`
  CHECK_RCRD=`echo $RET_RESULT |awk '{print $3}'`
  
  if [ ${CHECK_RCRD} -ne ${NO_OF_RCRD} ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check 3 months data on table ${DB_AGG}.${Table} ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done



#INV_ADV_PMT
SQL_STM="
SELECT CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END AS RSLT
  FROM ${DB_AGG}.INV_ADV_PMT ADV
  WHERE ${MONTH_ID} BETWEEN ADV.INV_PERD_START AND ADV.INV_PERD_END
"
RET_RESULT=`vsql -qtc "${SQL_STM}" |awk '{print $1}' | head -1`
if [ ${RET_RESULT} = 'Y' ]
  then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.INV_ADV_PMT (${MONTH_ID}) ... completed"
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.INV_ADV_PMT (${MONTH_ID}) ... Failed"
    IS_COMPLETED="${IS_COMPLETED}|N"
fi



#FCT_MNTH_BILL
SQL_STM="
SELECT COUNT(DISTINCT INV_TYPE_CD) AS INV_TYPE_CD 
  FROM ${DB_AGG}.FCT_MNTH_BILL
  WHERE MNTH_ID = ${MONTH_ID}
"
RET_RESULT=`vsql -qtc "${SQL_STM}" |awk '{print $1}' | head -1`
if [ ${RET_RESULT} -eq 2 ]
  then
	echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${DB_AGG}.FCT_MNTH_BILL (${MONTH_ID}) ... completed"
  else
	echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check INV_TYPE_CD of Table ${DB_AGG}.FCT_MNTH_BILL (${MONTH_ID}) ... Failed"
	IS_COMPLETED="${IS_COMPLETED}|N"
fi


#Check cycles process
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
    WHERE MNTH_ID=${MONTH_ID}
  ) T"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

  if [ ${NO_OF_RCRD} -lt 7 ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table ${DB_AGG}.${Table} did not completed run for entirely cycles: Total run: ${NO_OF_RCRD} cycle(s), Expected: 7 cycles\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
   echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check cycle table ${DB_AGG}.${Table} ... completed"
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
#SUB_SNP_MNTH_SUBR_PROFL
SUB_DIM_SUBR_PROFL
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


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
