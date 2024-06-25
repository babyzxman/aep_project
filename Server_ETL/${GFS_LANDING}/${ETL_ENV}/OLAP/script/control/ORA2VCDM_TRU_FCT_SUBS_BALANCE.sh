##!/bin/bash
###########################################################################################
## Script Name    : ORA2VCDM_TRU_FCT_SUBS_BALANCE.sh
## Parameter      : DATA_DATE
## Project        : Data Monetization
## Area           : Profile-ThaiID
## Summary period : Daily
## Author         : Natthamon R.
## Date Created   : 09-05-2024
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="ORA2VCDM"
export SCHEMA_NAME="TEDWACSAPPO"
export TABLE_NAME="TRU_FCT_SUBS_BALANCE"
export refreshed_date=""
export FLAG_STATUS="N"
export RUN_DATE="$1"


if [[ "${DATA_DATE}" == "" ]]
then
   DATA_DATE=$(date -d "- 1 day" +'%Y%m%d')
fi

echo "DATA_DATE=$DATA_DATE"

#### -- Run Transform
echo "OLAP_MASTER_CONTROL=${SPARK_MASTER_CONTROL}"

#. ${SPARK_MASTER_CONTROL} ${PROCESS_NAME}.cfg "${DATA_DATE}"


echo ". /gfs_landing1/dtac/OLAP/script/transform/BackupDM/SPARK_Prevalidate_pyspark.sh ${SCHEMA_NAME} ${TABLE_NAME} ${RUN_DATE}"
. /gfs_landing1/dtac/OLAP/script/transform/BackupDM/SPARK_Prevalidate_pyspark.sh ${SCHEMA_NAME} ${TABLE_NAME} ${RUN_DATE}

Func_check_dependency ${SCHEMA_NAME} ${TABLE_NAME}
echo $refreshed_date

if [ ${FLAG_STATUS} = "N" ]
then
  echo "Exception: NOT RUN| Finished with failed status, check Error please."
  echo "Check dependency of ${SCHEMA_NAME}.${TABLE_NAME} failed."
  exit 1
fi


## -- Check Before Run
Func_Run_Validate_ORA2VCDM "${AREA}" "${PROCESS_NAME}" "Pre" "${FLAG_STATUS}" "${DATA_DATE}"

#. /gfs_landing1/dtac/OLAP/datamart_engine/SPARK_Master_Control.ksh ${PROCESS_NAME}.cfg "${DATA_DATE}"


