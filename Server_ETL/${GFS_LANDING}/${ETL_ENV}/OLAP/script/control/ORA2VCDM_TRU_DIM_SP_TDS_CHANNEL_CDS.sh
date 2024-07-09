##!/bin/bash
###########################################################################################
## Script Name    : ORA2VCDM_TRU_DIM_SP_TDS_CHANNEL_CDS.sh
## Parameter      : DATA_DATE
## Project        : Data Monetization
## Area           : Profile-ThaiID
## Summary period : Daily
## Author         : Apipa K.
## Date Created   : 08-03-2024
###########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

export DATA_DATE="$1"
export PROCESS_NAME=$(basename ${0%.*})
export AREA="ORA2VCDM"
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


echo ". /gfs_landing1/dtac/OLAP/script/transform/BackupDM/SPARK_Prevalidate_pyspark.sh ${PROCESS_NAME} ${RUN_DATE}"
. /gfs_landing1/dtac/OLAP/script/transform/BackupDM/SPARK_Prevalidate_pyspark.sh ${PROCESS_NAME} ${RUN_DATE}



if [[ "$SRC_SCHEMA_NM" != "CDSAPPO" ]];
then 
  Func_check_dependency "${SRC_SCHEMA_NM}" "${SRC_TABLE_NM}" "${PRCS_NM}" "${DPND_DB_NM}" "${DPND_SCHEMA_NM}" "${DPND_TABLE_NM}" "${DPND_WF_NM}" "${LAST_FRESHNESS_DTTM}"
  echo $refreshed_timestamp
  
  if [[ "${FLAG_STATUS}" == "N" ]];
  then
    echo "Exception: NOT RUN| Finished with failed status, check Error please."
    echo "Check dependency of ${SRC_SCHEMA_NM}.${SRC_TABLE_NM} failed."
    exit 1
  elif [[ "${FLAG_STATUS}" == "X" ]]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: SPARK_Master_Control will be skipped."
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: No need to run function Func_Run_Validate_ORA2VCDM."
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: END OF PROCESS $PROCESS_NAME..."
  else
    Func_Run_Validate_ORA2VCDM "${AREA}" "${PROCESS_NAME}" "Pre" "${FLAG_STATUS}" "${DATA_DATE}"
  fi

else
  export FLAG_STATUS="Y"
  Func_Run_Validate_ORA2VCDM "${AREA}" "${PROCESS_NAME}" "Pre" "${FLAG_STATUS}" "${DATA_DATE}"
fi



Func_Insert_Vsql_Hist "${FLAG_STATUS}" "${refreshed_timestamp}" "${PROCESS_NAME}" "${RUN_DATE}"
#. /gfs_landing1/dtac/OLAP/spark_engine_test/SPARK_Master_Control.ksh ${PROCESS_NAME}.cfg "${DATA_DATE}"