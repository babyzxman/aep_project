#!/bin/bash
#********************************************************************************************
# Declare parameter
#********************************************************************************************
export PROCESS_NAME=$1
export DATA_DATE=$2
export refreshed_date=''
export FLAG_STATUS="N"

export result=$(mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "SELECT prcs_nm, dpnd_db_nm, dpnd_schema_nm, dpnd_table_nm, dpnd_prcs_nm, src_schema_nm, src_table_nm, last_freshness, flag_force_run FROM aepprod.ctlfw_tru_cfg_prcs WHERE prcs_nm = '${PROCESS_NAME}';" -B -N)
if [ "$result" == "" ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Prevalidate with mysql Failed, Process information does not match. Please recheck in TRU_CNTL_CFG_PRCS"
  exit 1
fi
echo $result

# Split the string into variables
read PRCS_NM DPND_DB_NM DPND_SCHEMA_NM DPND_TABLE_NM DPND_PRCS_NM SRC_SCHEMA_NM SRC_TABLE_NM LAST_FRESHNESS FLAG_FORCE_RUN <<<"$result"

LAST_FRESHNESS_DT=$(echo "$LAST_FRESHNESS" | cut -d ' ' -f 1 | tr -d '-')
LAST_FRESHNESS_TM=$(echo "$LAST_FRESHNESS" | cut -d ' ' -f 2)
LAST_FRESHNESS_DTTM="${LAST_FRESHNESS_DT} ${LAST_FRESHNESS_TM}"

echo $PRCS_NM
echo $DPND_DB_NM
echo $DPND_SCHEMA_NM
echo $DPND_TABLE_NM
echo $DPND_PRCS_NM
echo $SRC_SCHEMA_NM
echo $SRC_TABLE_NM
echo $LAST_FRESHNESS_DTTM
echo $FLAG_FORCE_RUN

#********************************************************************************************
# Function Name        : data_ref_dt
# Function Description : To check refreshed date of each table before run TRU_DPNDNCY process
# Parameter            : 1.PRCS_NM
#                        2.DPND_DB_NM
#                        3.DPND_SCHEMA_NM
#                        4.DPND_TABLE_NM
#                        5.DPND_PRCS_NM
#                        6.SRC_SCHEMA_NM
#                        7.SRC_TABLE_NM
#********************************************************************************************

data_ref_dt() {
  if [ "$DPND_DB_NM" == "TDMDBPR" ] && [ "$DPND_SCHEMA_NM" == "COMMONAPPO" ]; then
    query="
        SELECT
          TO_CHAR(LAST_FRESHNESS, 'YYYYMMDD HH24:MI:SS') AS REFRESH_DT
        FROM
          $DPND_SCHEMA_NM.$DPND_TABLE_NM
        WHERE
          SCHEMA_NM = '$SRC_SCHEMA_NM'
          AND TABLE_NM = '$SRC_TABLE_NM';
        "
    echo $query
    refreshed_timestamp=$(echo "${query}" | sqlplus -s ${ORACOM_USER}/${ORACOM_PASSWORD}@${ORACOM_HOST}:${ORACOM_PORT}/${ORACOM_DATABASE} | sed -n '4s/^[[:space:]]*//p')
    if [ $? -ne 0 ]; then
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Prevalidate with sqlplus Failed"
      exit 1
    else
      refreshed_date=$(echo $refreshed_timestamp | awk '{print $1}')
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: sqlplus submitted!!"
      echo $refreshed_timestamp
      echo $refreshed_date
    fi
  elif [ "$DPND_DB_NM" == "TDWPRD" ] && [ "$DPND_SCHEMA_NM" == "TEDWAUXAPPO" ] && [ "$DPND_TABLE_NM" == "AUX_DELTA" ]; then
    query="
        SELECT
          TO_CHAR(UPD_TM, 'YYYYMMDD HH24:MI:SS') AS REFRESH_DT
        FROM
          $DPND_SCHEMA_NM.$DPND_TABLE_NM
        WHERE
          WORKFLOW_NM = '$DPND_PRCS_NM';
        "
    echo $query
    refreshed_timestamp=$(echo "${query}" | sqlplus -s ${ORAACS_USER}/${ORAACS_PASSWORD}@${ORAACS_HOST}:${ORAACS_PORT}/${ORAACS_DATABASE} | sed -n '4s/^[[:space:]]*//p')
    if [ $? -ne 0 ]; then
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Prevalidate with sqlplus Failed"
      exit 1
    else
      refreshed_date=$(echo $refreshed_timestamp | awk '{print $1}')
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: sqlplus submitted!!"
      echo $refreshed_timestamp
      echo $refreshed_date
    fi
  elif [ "$DPND_DB_NM" == "TDWPRD" ] && [ "$DPND_SCHEMA_NM" == "TEDWAUXAPPO" ] && [ "$DPND_TABLE_NM" == "HDPCTL_PROCESS_LOG_V" ]; then
    query="
        SELECT
          TO_CHAR(END_DT, 'YYYYMMDD HH24:MI:SS') AS REFRESH_DT
        FROM
          $DPND_SCHEMA_NM.$DPND_TABLE_NM
        WHERE
          PROCESS_ID = '$DPND_PRCS_NM'
          AND TARGET_ROW_COUNT > 0
          AND TARGET_PARTITION = '$DATA_DATE'
        ORDER BY
          END_DT DESC
        FETCH FIRST
          1 ROWS ONLY;
        "
    echo $query
    refreshed_timestamp=$(echo "${query}" | sqlplus -s ${ORAACS_USER}/${ORAACS_PASSWORD}@${ORAACS_HOST}:${ORAACS_PORT}/${ORAACS_DATABASE} | sed -n '4s/^[[:space:]]*//p')
    if [ $? -ne 0 ]; then
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Prevalidate with sqlplus Failed"
      exit 1
    else
      refreshed_date=$(echo $refreshed_timestamp | awk '{print $1}')
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: sqlplus submitted!!"
      echo $refreshed_timestamp
      echo $refreshed_date
    fi
  else
    refreshed_timestamp="Error!!! Table does not exists."
    echo "$refreshed_timestamp"
  fi

  if [ "$refreshed_timestamp" == "Error!!! Table does not exists." ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Finished with failed status - Table does not exists"
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Last updated of $SRC_SCHEMA_NM.$SRC_TABLE_NM : $refreshed_timestamp"
  fi
  export refreshed_date=$refreshed_date
  export refreshed_timestamp=$refreshed_timestamp
}

#********************************************************************************************
# Function Name        : Func_check_dependency
# Function Description : To check dependency whether the table is refreshed or not
# Parameter            : 1.PRCS_NM
#                        2.DPND_DB_NM
#                        3.DPND_SCHEMA_NM
#                        4.DPND_TABLE_NM
#                        5.DPND_PRCS_NM
#                        6.SRC_SCHEMA_NM
#                        7.SRC_TABLE_NM
#                        8.refreshed_date
#                        9.DATA_DATE
#********************************************************************************************

Func_check_dependency() {
   PRCS_NM=$3
   DPND_DB_NM=$4
   DPND_SCHEMA_NM=$5
   DPND_TABLE_NM=$6
   DPND_PRCS_NM=$7
   SRC_SCHEMA_NM=$1
   SRC_TABLE_NM=$2
   LAST_FRESHNESS_DTTM=$8
   FLAG_FORCE_RUN=$9

   for ((i = 0; i < 8; i++)); do
      if [ "$FLAG_FORCE_RUN" == "F" ]; then
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Finished with force run : Skipped DEPENDENCY check."
         export FLAG_STATUS="Y"
         break
      fi
      data_ref_dt $SRC_SCHEMA_NM $SRC_TABLE_NM $PRCS_NM $DPND_DB_NM $DPND_SCHEMA_NM $DPND_TABLE_NM $DPND_PRCS_NM
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Status from grep YARN LOG file : $refreshed_timestamp"
      if [ "$refreshed_timestamp" == "Error!!! Table does not exists." ]; then
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Finished with failed status : Table does not exists."
         break
      elif [ "$DATA_DATE" -lt "$refreshed_date" ]; then
         if [ "$LAST_FRESHNESS_DTTM" == "$refreshed_timestamp" ]; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Data as of '$LAST_FRESHNESS_DTTM' is already updated! "
            export FLAG_STATUS="X" ## this flag means no need to run both Func_Run_Validate_ORA2VCDM and Func_Insert_Vsql_Hist
            break
         fi
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Data as of '$LAST_FRESHNESS_DTTM' is not updated yet! "
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Passed!!! Running TRU_DPNDNCY Process"
         export FLAG_STATUS="Y"
         break
      elif [ $i == 7 ]; then
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Finished with failed status : data is not updated within 2 hours, check data source"
         break
      else
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Wait 15 Minutes to run again (This is round $i)"
         sleep 900
         echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Run_refreshed_table"
      fi
   done
}

#*****************************************************************************************
# Function Name        : Func_Run_Validate_ORA2VCDM
# Function Description : To check preValidate flag and call script for validate process/data
# Parameter            : 1. area
#                        2. process_name
#                        3. step
#                        4. flag
#                        5. bd_date
#*****************************************************************************************

Func_Run_Validate_ORA2VCDM() {
  area=$1
  process_name=$2
  step=$3
  flag=$4
  bd_date=$5

  logfile="/gfs_landing1/dtac/OLAP/log/ORA2VCDM/logPRE/${step}Validate_OLAP_${area}_${process_name}_${bd_date}_`date '+%Y%m%d'`.log"

  case ${step} in
  "Process") id=70 ;;
  "Pre") id=80 ;;
  "Post") id=90 ;;
  esac

  export VALD_EXECUTION_ID=${id}$(date +%Y%m%d%H%M%S%3N)

  set -o pipefail

  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================" | tee -a ${logfile}
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Log File: ${logfile}" | tee -a ${logfile}
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================" | tee -a ${logfile}

  if [ "${flag}" == "Y" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ${step} Validate Flag = ${flag}" | tee -a ${logfile}
    . /gfs_landing1/dtac/OLAP/spark_engine/SPARK_Master_Control.ksh ${PROCESS_NAME}.cfg "${DATA_DATE}" | tee -a ${logfile}
    if [ $? -ne 0 ]; then
      echo "EXECUTION_ID|${VALD_EXECUTION_ID}| SPARK_Master_Control Failed"
      exit ${id}
    else
      echo "EXECUTION_ID|${VALD_EXECUTION_ID}|${step} Validate|0|"
    fi
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ${step} Validate Flag = ${flag} ... skipped" | tee -a ${logfile}
  fi

  set +o pipefail
}

#********************************************************************************************
# Function Name        : Func_Running_Hist_mysql
# Function Description : To update or insert execution status as Running when process is running
# Parameter            : 1.PRCS_NM
#                        2.BUSINESS_DATE
#********************************************************************************************

Func_Running_Hist_mysql() {
  ## Get parameter
  PRCS_NM=$1
  BUSINESS_DATE=$2 ##DATA_DATE

  ## Query to check does the process as of business_date exist or not
  sql_input="
            SELECT  COALESCE(execution_type,'NA')
            FROM aepprod.ctlfw_tru_cfg_prcs_hist
            WHERE prcs_nm = '${PRCS_NM}'
            AND business_date = '${BUSINESS_DATE}'
            ORDER BY upd_tm DESC
            LIMIT 1;
        "
  echo $sql_input

  ## =================================================
  ## Update exe type as status running
  ## =================================================

  export execution_status="Running"

  query_result=$(mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${sql_input}" -B -N)
  execution_type=$(echo -e "$query_result" | cut -f1)
  execution_type=${execution_type:-NA}

  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  echo "Latest execution type of process $PRCS_NM : $execution_type"

  if [[ "$execution_type" == "NA" ]]; then
    export execution_type="Regular"

  else
    export execution_type="Reprocess"

  fi
  echo "Current execution type of process $PRCS_NM : $execution_type"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"

  ## =================================================
  ## Insert history log
  ## =================================================

  query_insert_hist="
                INSERT INTO aepprod.ctlfw_tru_cfg_prcs_hist 
                (
                    prcs_nm,
                    src_schema_nm,
                    src_table_nm,
                    last_freshness,
                    sla,
                    business_date,
                    execution_type,
                    execution_status,
                    error_message,
                    upd_tm
                )
                SELECT
                    prcs_nm,
                    src_schema_nm,
                    src_table_nm,
                    last_freshness,
                    sla,
                    '${BUSINESS_DATE}' AS business_date,
                    '${execution_type}' AS execution_type,
                    '${execution_status}' AS execution_status,
                    NULL AS error_message,
                    CURRENT_TIMESTAMP AS UPD_TM
                FROM aepprod.ctlfw_tru_cfg_prcs 
                WHERE PRCS_NM = '${PRCS_NM}';
                "

  echo $query_insert_hist

  mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_insert_hist}"

}

#********************************************************************************************
# Function Name        : Func_Update_Hist_mysql
# Function Description : To update or insert history log in ctlfw_tru_cfg_prcs & ctlfw_tru_cfg_prcs_hist
# Parameter            : 1.PRCS_NM
#                        2.BUSINESS_DATE
#                        3.refreshed_timestamp
#                        4.FLAG_STATUS
#********************************************************************************************

Func_Update_Hist_mysql() {
  PRCS_NM=$1
  BUSINESS_DATE=$2 ##DATA_DATE
  refreshed_timestamp=$3
  FLAG_STATUS=$4
  FLAG_FORCE_RUN=$5
  FLAG_FORCE_RUN_MSG=""
  error_message=""

  ## Check flag status
  if [[ "$FLAG_STATUS" == "Y" ]]; then

    export execution_status="Succeeded"

    ## Update last freshness in cfg table
    query_updCfg_lastfreshness="
                UPDATE aepprod.ctlfw_tru_cfg_prcs
                SET last_freshness = STR_TO_DATE(NULLIF(NULLIF('${refreshed_timestamp}','NULL'),''),'%Y%m%d %H:%i:%s')
                WHERE prcs_nm = '${PRCS_NM}';
                "
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: UPDATE LAST_FRESHNESS IN ctlfw_tru_cfg_prcs"
    echo "$query_updCfg_lastfreshness"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
    mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_updCfg_lastfreshness}"

    ## Update last freshness in hist table
    query_updHist_lastfreshness="
                UPDATE aepprod.ctlfw_tru_cfg_prcs_hist
                SET last_freshness = STR_TO_DATE(NULLIF(NULLIF('${refreshed_timestamp}','NULL'),''),'%Y%m%d %H:%i:%s')
                WHERE prcs_nm = '${PRCS_NM}'
                AND business_date = '${BUSINESS_DATE}'
                AND execution_status = 'Running' ;
                "
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: UPDATE LAST_FRESHNESS IN ctlfw_tru_cfg_prcs_hist"
    echo "$query_updHist_lastfreshness"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
    mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_updHist_lastfreshness}"

  elif [[ "$FLAG_STATUS" == "X" ]]; then
    export execution_status="Skipped"
    export error_message="Skipped: data as of current business_date are already updated."

  else
    export execution_status="Failed"
    export error_message="Failed: process failed."

  fi

  ## Check flag force run
  if [[ "$FLAG_FORCE_RUN" == "F" ]]; then
    export FLAG_FORCE_RUN_MSG="Force run (no dependency checked)"
    export error_message="${FLAG_FORCE_RUN_MSG} ${error_message}"
  fi

  ## Update execution status & err message
  query_upd_exeStatus="
            UPDATE aepprod.ctlfw_tru_cfg_prcs_hist
            SET execution_status = '${execution_status}',
                error_message = NULLIF('${error_message}',''),
                upd_tm = CURRENT_TIMESTAMP
            WHERE prcs_nm = '${PRCS_NM}'
            AND execution_status='Running'
            AND business_date='${BUSINESS_DATE}';
            "

  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: UPDATE execution status IN ctlfw_tru_cfg_prcs_hist"
  echo "$query_upd_exeStatus"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_upd_exeStatus}"

}

#*****************************************************************************************
# Function Name        : Func_Run_ORA2VCDM
# Function Description : To Run Oracle to Vertica Datamart.
#*****************************************************************************************

Func_Run_Pre_Validate() {
  if [[ "${FLAG_FORCE_RUN}" != "F" ]]; then
    Func_check_dependency "${SRC_SCHEMA_NM}" "${SRC_TABLE_NM}" "${PRCS_NM}" "${DPND_DB_NM}" "${DPND_SCHEMA_NM}" "${DPND_TABLE_NM}" "${DPND_PRCS_NM}" "${LAST_FRESHNESS_DTTM}" "${FLAG_FORCE_RUN}"
    echo $refreshed_timestamp

    if [[ "${FLAG_STATUS}" == "N" ]]; then
      Func_Update_Insert_Hist_mysql "${PROCESS_NAME}" "${DATA_DATE}" "${refreshed_timestamp}" "${FLAG_STATUS}" "${FLAG_FORCE_RUN}"
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Exception: NOT RUN| Finished with failed status, check Error please."
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Check dependency of ${SRC_SCHEMA_NM}.${SRC_TABLE_NM} failed."
      exit 80
    elif [[ "${FLAG_STATUS}" == "X" ]]; then
      Func_Update_Insert_Hist_mysql "${PROCESS_NAME}" "${DATA_DATE}" "${refreshed_timestamp}" "${FLAG_STATUS}" "${FLAG_FORCE_RUN}"
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: SPARK_Master_Control will be skipped."
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: END OF PROCESS $PROCESS_NAME..."
    else
      Func_Update_Insert_Hist_mysql "${PROCESS_NAME}" "${DATA_DATE}" "${refreshed_timestamp}" "${FLAG_STATUS}" "${FLAG_FORCE_RUN}"
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: END OF CHECK DEPENDENCY PROCESS OF $PROCESS_NAME..."
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: SPARK_Master_Control will be running."
    fi

  else
    Func_Update_Insert_Hist_mysql "${PROCESS_NAME}" "${DATA_DATE}" "${refreshed_timestamp}" "${FLAG_STATUS}" "${FLAG_FORCE_RUN}"
    export FLAG_STATUS="Y"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]: Skipped Dependency and Run SPARK_Master_Control"
  fi
}

#********************************************************************************************
# Function Name        : Func_Update_Insert_Hist_mysql
# Function Description : To update or insert history log in ctlfw_tru_cfg_prcs & ctlfw_tru_cfg_prcs_hist
# Parameter            : 1.PRCS_NM
#                        2.BUSINESS_DATE
#                        3.refreshed_timestamp
#                        4.FLAG_STATUS
#                        4.FLAG_FORCE_RUN
#********************************************************************************************

Func_Update_Insert_Hist_mysql() {
  PRCS_NM=$1
  BUSINESS_DATE=$2 ##DATA_DATE
  refreshed_timestamp=$3
  FLAG_STATUS=$4
  FLAG_FORCE_RUN=$5
  FLAG_FORCE_RUN_MSG=""
  error_message=""

  ## Check flag status
  if [[ "$FLAG_STATUS" == "Y" ]]; then

    export execution_status="Succeeded"

    ## Update last freshness in cfg table **** when not force run only ****
    if [[ "$FLAG_FORCE_RUN" != "F" ]]; then     
      query_updCfg_lastfreshness="
                  UPDATE aepprod.ctlfw_tru_cfg_prcs
                  SET last_freshness = STR_TO_DATE(NULLIF(NULLIF('${refreshed_timestamp}','NULL'),''),'%Y%m%d %H:%i:%s')
                  WHERE prcs_nm = '${PRCS_NM}';
                  "
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: UPDATE LAST_FRESHNESS IN ctlfw_tru_cfg_prcs"
      echo "$query_updCfg_lastfreshness"
      echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
      mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_updCfg_lastfreshness}"
    fi

  elif [[ "$FLAG_STATUS" == "X" ]]; then
    export execution_status="Skipped"
    export error_message="Skipped: data as of current business_date are already updated."

  else
    export execution_status="Failed"
    export error_message="Failed: process failed."

  fi

  ## Check flag force run
  if [[ "$FLAG_FORCE_RUN" == "F" ]]; then
    export FLAG_FORCE_RUN_MSG="Force run (no dependency checked)"
    export error_message="${FLAG_FORCE_RUN_MSG} ${error_message}"
  fi


  ## Query to check does the process as of business_date exist or not
  sql_input="
            SELECT  COALESCE(execution_type,'NA')
            FROM aepprod.ctlfw_tru_cfg_prcs_hist
            WHERE prcs_nm = '${PRCS_NM}'
            AND business_date = '${BUSINESS_DATE}'
            ORDER BY upd_tm DESC
            LIMIT 1;
        "
  echo $sql_input

  ## Check execution type
  query_result=$(mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${sql_input}" -B -N)
  execution_type=$(echo -e "$query_result" | cut -f1)
  execution_type=${execution_type:-NA}
  
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  echo "Latest execution type of process $PRCS_NM : $execution_type"
  
  if [[ "$execution_type" == "NA" ]]; then
      export execution_type="Regular"
  
  else
      export execution_type="Reprocess"
  
  fi
  echo "Current execution type of process $PRCS_NM : $execution_type"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"

  ## Update execution status & err message

  query_insert_hist="
                INSERT INTO aepprod.ctlfw_tru_cfg_prcs_hist 
                (
                    prcs_nm,
                    src_schema_nm,
                    src_table_nm,
                    last_freshness,
                    sla,
                    business_date,
                    execution_type,
                    execution_status,
                    error_message,
                    upd_tm
                )
                SELECT
                    prcs_nm,
                    src_schema_nm,
                    src_table_nm,
                    last_freshness,
                    sla,
                    '${BUSINESS_DATE}' AS business_date,
                    '${execution_type}' AS execution_type,
                    '${execution_status}' AS execution_status,
                    NULLIF('${error_message}','') AS error_message,
                    CURRENT_TIMESTAMP AS UPD_TM
                FROM aepprod.ctlfw_tru_cfg_prcs 
                WHERE PRCS_NM = '${PRCS_NM}';
                "


  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INSERT execution status IN ctlfw_tru_cfg_prcs_hist"
  echo "$query_insert_hist"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: ========================================================================================"
  mysql -h $MYSQL_HOST -u $MYSQL_USER -p$MYSQL_PASSWORD -D $MYSQL_DATABASE -e "${query_insert_hist}"

}