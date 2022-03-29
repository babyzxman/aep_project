##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period : MNTH_BILL_USAG_DETL
# Author         : Sunisa N.
# Date Created   : 2021-03-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

CYCLE_NO=${BC_CYCLE_NO}
PREV_MONTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')


## Check Source Ready
CheckFlag="Y"

## Check data has been completed run entirely month ###
SQL_STATE=$(echo "
SELECT COUNT(*)
FROM ${DB_COMMON}.BILL_D_BILL_DAY_INSTC AS BDI
INNER JOIN ${DB_COMMON}.BILL_DAY AS BD
ON  BDI.BILL_DAY_ID = BD.BILL_DAY
WHERE BDI.BILL_MTH_VAL = '${PREV_MONTH_ID}'
AND   BD.BILL_CYC_ID = ${CYCLE_NO}
AND   BDI.BILL_RUN_STAT_CD = 3
")

NO_OF_RCRD=`impala -B -d "${DB_COMMON}" -q "${SQL_STATE}" |awk '{print $1}' | head -1 2>/dev/null`
#echo "${NO_OF_RCRD}"
if [ ${NO_OF_RCRD:-0} -le  0 ]
then
  echo "ERROR : SRC IS NOT READY TO RUN"
  exit 1
fi


