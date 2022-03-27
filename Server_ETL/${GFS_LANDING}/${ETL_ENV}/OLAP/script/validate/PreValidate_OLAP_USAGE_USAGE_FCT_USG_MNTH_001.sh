#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_FCT_USG_MNTH.sh
# Parameter      :
# Project        : AEP
# Area           : Usage
# Summary period :
# Author         : Chutima K.
# Date Created   : 2021-03-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_USAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_FCT_USG_MNTH.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED=''
STATR_DT=''
END_DATE=''
CheckFlag="Y"

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4);   print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2);     print $1 }')

#DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')
#CYCLE_DATE=$(date -d "${DATA_DATE} - 4 day" +'%Y%m%d')

${DATA_DATE}

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"

CYCLE_DAYS=$(( ($(date -d ${DATA_DATE} +%s) - $(date -d ${STATR_DT} +%s)) / 86400 + 1))

echo "DATA_DATE: ${DATA_DATE}"
echo "STATR_DT: ${STATR_DT}"
echo "END_DATE: ${END_DATE}"
echo "CYCLE_DAYS: ${CYCLE_DAYS}"

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in IUSAGE_FCT_USG_MNTH_BILLED_SUM
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

### Check data has been completed run entirely month ###
for Table in FCT_USG_DAIL
do
SQL_STATE="
select count(dt) no_of_days
from ( select dt,count(*) as cnt
       from "${DB_AGG}"."${Table}"
           where dt between '"${STATR_DT}"'::date and '"${DATA_DATE}"'::DATE
           group by dt
) t
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  echo "### INFO: no of rec ${NO_OF_RCRD} ###"
  if [ ${CYCLE_DAYS} -ne ${NO_OF_RCRD} ]
  then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for this cycle : ${CYCLE_DAYS} \n"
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
