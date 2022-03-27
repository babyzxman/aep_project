##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_FCT_IDD_USG_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period : FCT_USG_MNTH
# Author         : Chutima K.
# Date Created   : 2021-03-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_FCT_IDD_USG_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
NO_OF_RCRD=0
NO_OF_RCRD_CM=0
IS_COMPLETED=''

YYYY=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 1, 4); print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${DATA_DATE}"', 5, 2); print $1 }')
DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END {print DAYS}')

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 60 day" +'%Y-%m-%d')

PREV_MONTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

echo "### day of month ### ${DAYS_OF_MNTH}"
echo "### prev 60 day ### ${PREV_DATA_DATE}"
echo "YYYY: ${YYYY}"

STATR_DT="${YYYY}${MM}01"
END_DATE="${YYYY}-${MM}-${DAYS_OF_MNTH}"

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
#for Table in DIM_CALL_TYPE
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done
#
#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi

##########################################################################################
# CHECK SOURCE BILL.
##########################################################################################

## Check data has been completed run entirely month ###
for Table in BILL_D_BILL_DAY_INSTC
do
SQL_STATE="
        SELECT COUNT(*)
        FROM "${DB_COMMON}".BILL_D_BILL_DAY_INSTC AS BDI
        INNER JOIN "${DB_COMMON}".BILL_DAY AS BD
        ON  BDI.BILL_DAY_ID = BD.BILL_DAY
        WHERE BDI.BILL_RUN_STAT_CD = 3
        AND   BDI.BILL_MTH_VAL = '${PREV_MONTH_ID}'
"

NO_OF_RCRD=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1`

echo "### INFO: Checking table ${DB_COMMON}.BILL_D_BILL_DAY_INSTC ###"
echo "### no of rec ### ${NO_OF_RCRD}"

  if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD} ]
  then
        ERROR_MSG="${ERROR_MSG}### ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days\n"
        IS_COMPLETED="${IS_COMPLETED}|N"
   else
        IS_COMPLETED="${IS_COMPLETED}|Y"
  fi
done


#if [ ${NO_OF_RCRD} -le  0 ]
#then
#echo ERROR_MSG="${ERROR_MSG}### ERROR: Please check data from table ${DB_COMMON}.BILL_D_BILL_DAY_INSTC and ${DB_COMMON}.BILL_DAY did not completed \n"
#exit 1
#else
#echo "### bill Validate completed ###"
#fi
#done



##########################################################################################
# CHECK SOURCE COMMON.
##########################################################################################

## Check data has been completed run entirely month ###
for Table in USG_A_USAGE_DAILY
do
SQL_STATE_CM="
                SELECT COUNT(DATA_DT) AS NO_OF_DAYS
                FROM (
                SELECT DATA_DT,COUNT(*) AS CNT
                FROM "${DB_COMMON}"."${Table}"
                WHERE    DATA_DT > CAST('${PREV_DATA_DATE}' AS TIMESTAMP)
                GROUP BY DATA_DT
                ) T
"

NO_OF_RCRD_CM=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE_CM}" |awk '{print $1}' | head -1`

echo "### INFO: Checking table ${DB_COMMON}.${Table} ###"
echo "### common no of rec ### ${NO_OF_RCRD}"
#if [ ${DAYS_OF_MNTH} -ne ${NO_OF_RCRD_CM} ]
if [ ${NO_OF_RCRD_CM} -lt 60 ]
then
ERROR_MSG="${ERROR_MSG}### ERROR: Please check data from table ${DB_COMMON}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD_CM} day(s), Expected: ${DAYS_OF_MNTH} days\n"
exit 1
else
echo "### common Validate completed ###"
fi
done
