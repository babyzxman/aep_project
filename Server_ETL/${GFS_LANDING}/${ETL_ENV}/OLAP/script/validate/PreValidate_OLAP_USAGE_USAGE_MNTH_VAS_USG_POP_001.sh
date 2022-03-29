##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_MNTH_VAS_USG_POP_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period :
# Author         : Chutima K
# Date Created   : 2021-03-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_PMT_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_MNTH_VAS_USG_POP_001.sh <PROCESS_NAME> <DATA_DATE>"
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

DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"

echo "STATR_DT: ${STATR_DT}"
echo "END_DATE: ${END_DATE}"

### Check data has been completed run entirely month ###
for Table in DAIL_VAS_USG_POP
do
SQL_STATE="
select count(NTWK_ACTY_START_DT) no_of_days
from ( select NTWK_ACTY_START_DT,count(*) as cnt
       from ${DB_AGG}."${Table}"
       where NTWK_ACTY_START_DT between '"${STATR_DT}"'::date and '"${END_DATE}"'::DATE
       group by NTWK_ACTY_START_DT
) t
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

  echo "### INFO: Checking table ${DB_AGG}.${Table} ###"
  #echo "### INFO: qry : ${SQL_STATE} ###"
  echo "### INFO: no of record : ${NO_OF_RCRD} ###"
  
  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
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
