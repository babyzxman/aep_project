cript Name    : PreValidate_OLAP_IC_IC_MNTH_POP_INTRCONN_USG_BILL_001.sh
# Parameter      :
# Project        : 
# Area           : IC
# Summary period :
# Author         : Chutima K.
# Date Created   : 2020-12-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IC_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "ic: ksh PreValidate_OLAP_IC_IC_MNTH_POP_INTRCONN_USG_BILL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

ERROR_MSG=''
IS_COMPLETED='N'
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



## Check data has been completed run entirely month ###
for Table in IC_USAGE_DAILY_BILL
do
SQL_STATE="
SELECT COUNT(NTWK_ACTY_START_DT) AS NO_OF_DAYS
FROM ( SELECT NTWK_ACTY_START_DT,COUNT(*) AS CNT
       FROM ${DB_STAGE}.IC_USAGE_DAILY_BILL
           WHERE NTWK_ACTY_START_DT::DATE BETWEEN '"${STATR_DT}"'::DATE AND '"${END_DATE}"'::DATE
           GROUP BY NTWK_ACTY_START_DT
) T
"
  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

  echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_STAGE}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
        IS_COMPLETED="${IS_COMPLETED}|N"
   else
        S_COMPLETED="${IS_COMPLETED}|Y"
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


#for Table in DWB_NTWRK_ACTVTY_PTH_TYP DWR_ACCT_BILL_DAY_HIST DWB_NTWRK_IC DWR_CCB_CS_SPKD_PCN
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done
 
#if [ ${CheckFlag} = "N" ]
#then
#  exit 1
#fi


