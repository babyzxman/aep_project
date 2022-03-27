##########################################################################################
# Script Name    : IUSAGE_FCT_USG_MNTH.sh
# Parameter      : Bill Day
# Project        : Ebiz/OLAP
# Area           : Summary report - IUSAGE_FCT_USG_MNTH
# Summary period : Bill Cycle
# Author         : Ugrite H.
# Date Created   : 2020-10-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

cd ${PATH_OLAP_CONTROL}

export DATA_DATE="$1"
export VSQL_USER='aepvuser'
export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="${PROCESS_AREA[9]}"; # IUSAGE

if [[ "${DATA_DATE}" == "" ]]
then
  echo "usage: ksh $(basename $0) <DATA_DATE>"
  exit 1
fi

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

export CycleNo=${BC_CYCLE_NO}
echo "Business date = ${DATA_DATE}, Cycle = ${CycleNo}"

CycleDayID=`echo ${DATA_DATE} | cut -b7-8`

##-- Get information for Check Source
CheckList=`vsql -qtc "SELECT UPPER(COALESCE(SOURCE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(PRE_VALIDATE_FLAG,'N'))||'|'||UPPER(COALESCE(POST_VALIDATE_FLAG,'N')) FROM ${DB_LOG_CONTROL}.T_OLAP_VALIDATE_CFG WHERE PROCESS_NAME = '${PROCESS_NAME}';" | awk '{print $1}'`

CheckSourceFlag=`echo ${CheckList} | cut -d"|" -f1`
PreValdFlag=`echo ${CheckList} | cut -d"|" -f2`
PostValdFlag=`echo ${CheckList} | cut -d"|" -f3`

PREV_MONTH_ID=$(date -d "${DATA_DATE} - 1 months" +'%Y%m')
export PREV_MONTH_ID

echo "DATA_DATE=$DATA_DATE"

## -- Check Before Run
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Process" "${CheckSourceFlag}" "${DATA_DATE}"
Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Pre" "${PreValdFlag}" "${DATA_DATE}"

## -- Run Transform
echo "OLAP_MASTER_CONTROL=${OLAP_MASTER_CONTROL}"
echo "PROCESS_NAME CONFIG=${PROCESS_NAME}.cfg"
. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"

if [ $CycleDayID -eq 28 ]; then
export PROCESS_NAME=$(basename ${0%.*})
   echo "PROCESS_NAME CONFIG=${PROCESS_NAME}_CDR.cfg"
#. ${OLAP_MASTER_CONTROL} ${PROCESS_NAME}_CDR.cfg "${DATA_DATE}"
fi

## -- Reconcile Data
##Func_Run_Validate "${AREA}" "${PROCESS_NAME}" "Post" "${PostValdFlag}" "${DATA_DATE}"

## -- END SCRIPT
