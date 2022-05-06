#!/bin/ksh

# DEBUG_STEP=0

################################################################
# Define Global Function
################################################################

iecho()
{
  echo "`date +[%Y-%m-%d][%H:%M:%S]`: $@"
}


########################################################################################
## FUNCTION NAME        : Func_Sed_SQL_Variable
## FUNCTION DESCRIPTION : Replace values in variable and cat to temp file (.tmp)
## USAGE                : Func_Sed_SQL_Variable [Sql File]
########################################################################################
#Func_Sed_SQL_Variable() {
#
#  SedFile=${TempPath}/TempFile.`date +%Y%m%d%H%M%S`.$$.$RANDOM
#  #cat ${1}      | sed s/\$\{UTLDB\}/${UTLDB}/g | sed s/\$\{STGVTDB\}/${STGVTDB}/g | sed s/\$\{STGVWDB\}/${STGVWDB}/g | sed s/\$\{STGDB\}/${STGDB}/g | sed s/\$\{TGTVWDB\}/${TGTVWDB}/g | sed s/\$\{TRFVWDB\}/${TRFVWDB}/g > ${SedFile}.tmp1
#  #cat ${SedFile}.tmp1 | sed s/\$\{BATCH_ID\}/${BATCH_ID}/g | sed s/\$\{TABNAME\}/${TABNAME}/g | sed s/\$\{Trf_Table\}/${Trf_Table}/g | sed s/\$\{PROCESS_NAME\}/${PROCESS_NAME}/g> ${SedFile}
#  #sed s/\$\{BATCH_ID\}/${BATCH_ID}/g
#  cat ${1}            | sed s/\$\{UTLDB\}/${UTLDB}/g | sed s/\$\{TGTVDB\}/${TGTVDB}/g | sed s/\$\{STGVTDB\}/${STGVTDB}/g | sed s/\$\{STGVWDB\}/${STGVWDB}/g | sed s/\$\{STGDB\}/${STGDB}/g | sed s/\$\{TGTVWDB\}/${TGTVWDB}/g | sed s/\$\{TRFVWDB\}/${TRFVWDB}/g | sed s/\$\{ODSVWDB\}/${ODSVWDB}/g > ${SedFile}.tmp1
#  cat ${SedFile}.tmp1 | sed s/\$\{TABNAME\}/${TABNAME}/g | sed s/\$\{TRF_TABLE\}/${TRF_TABLE}/g | sed s/\$\{PROCESS_NAME\}/${PROCESS_NAME}/g | sed s/\$\{MAX_TIMESTAMP\}/"${MAX_TIMESTAMP}"/g | sed s/\$\{ETL_TIMESTAMP\}/"${ETL_TIMESTAMP}"/g > ${SedFile}
#  cat ${SedFile}      | sed s/\$\{PROCESS_ID\}/${PROCESS_ID}/g | sed s/\$\{BUSINESSDATEKEY\}/${BUSINESS_DATEKEY}/g | sed s/\$\{BUSINESS_DATE\}/"${BUSINESS_DATE}"/g | sed s/\$\{TABLE_NAME\}/${TABLE_NAME}/g | sed s/\$\{TRAFFICA_VWDB\}/"${TRAFFICA_VWDB}"/g> ${SedFile}.tmp1
#
#  ### Variable For Surrogate Key
#  cat ${SedFile}.tmp1 | sed s/\$\{TransformView\}/${TransformView}/g | sed s/\$\{SurrogateTable\}/${SurrogateTable}/g | sed s/\$\{SurrogateDB\}/${SurrogateDB}/g | sed s/\$\{TXVDB\}/${TXVDB}/g | sed s/\$\{CTLVWDB\}/${CTLVWDB}/g> ${SedFile}
#
#  rm -rf ${SedFile}.tmp1
#}


#######################################################################################
# FUNCTION NAME        : Func_xcat
# FUNCTION DESCRIPTION : cat file and convert variable values.
#                      : Variable with ${variable} Pattern ***
# USAGE                : Func_xcat [Data File]
#######################################################################################
Func_xcat()
{
xcat_file_name=${1:-NOT_FOUND_FILE}
if ! [ -f ${xcat_file_name} ]
then
    echo "Not found file!!"
else
    xcat_var_file=${TempPath}/tempXcatFile.`date '+%Y%m%d%H%M%S'`.$$.$RANDOM.tmp
    cat ${xcat_file_name} | sed 's/^[^(${)]*/ /g' | sed 's/[^}]*$/ /g' | sed 's/[^}]*[$]/\
$/g' | sort | grep "^[\$]" > ${xcat_var_file}

    xcat_pattern=""
    while read xcat_line
    do
        xcat_new_str=`echo ${xcat_line}|sed 's/[}|{|$]//g'`
        xcat_new_str=`set | grep ^${xcat_new_str}= | cut -d'=' -f2`
        #xcat_new_str=`echo ' -e s/'"${xcat_line}"'/'"${xcat_new_str}"'/g \c'`
        xcat_new_str=`echo ' -e s/'"${xcat_line}"'/'"${xcat_new_str}"'/g'`
        xcat_pattern="${xcat_pattern} ${xcat_new_str}"
    done < ${xcat_var_file}
    rm -f ${xcat_var_file}
    xcat_pattern=${xcat_pattern:-NO_PATTERN}
    if [ "${xcat_pattern}" = "NO_PATTERN" ]
    then
        cat ${xcat_file_name}
    else
        cat ${xcat_file_name} | sed ${xcat_pattern}
    fi
fi
}


#******************************************************************************
# Function Name        : Func_ErrorExit
# Function Description : Exit from process and return code 8.
# Parameter            : 1. Error Code
#******************************************************************************
Func_ErrorExit()
{

  # G-Able Debug
  # Start  
  Func_Debug_Step "1" "${1}"
  Func_Debug_Step "PROCESS_NAME" "${PROCESS_NAME}"
  Func_Debug_Step "LOGFILE" "${LOGFILE}"
  # End

  if [ ${1} ]; then
    ERROR_CODE=${1}
  else
    ERROR_CODE=9999
  fi

  if [ "z${PROCESS_NAME}" != "z" ]; then
    echo "Debug by G-Able on if"

    vol_last_run=0
    BODY=${TempPath}/Bodymailerr_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    ls ${LOGFILE} > /dev/null 2>&1

    echo "Debug by G-Able before if"

    if [ $? -eq 0 ]; then
      vol_last_run=`cat -n ${LOGFILE}|grep "M A I N"|awk '{print $1}'|tail -1`
      vol_last_run=${vol_last_run:-0}
      numline=`wc -l ${LOGFILE} |awk '{print $1}'`
      numlinenew=`echo ${numline} - ${vol_last_run} + 2 |bc`
      tail -${numlinenew} ${LOGFILE} > ${BODY}
    fi

    typeset Host=`hostname |cut -d. -f1`
    MailHedrfail="[EDW] Abort on Process ${PROCESS_NAME}"

    HedrFileerr=${TempPath}/Heardermailerr_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    echo "From:" "${Host}"   > ${HedrFileerr}
    echo "To:" "${ERR_EMAIL_TO}" >> ${HedrFileerr}
    echo "Cc:" "${ERR_EMAIL_CC}"   >> ${HedrFileerr}
    echo "Subject:" ${MailHedrfail} >> ${HedrFileerr}

    # G-Able Debug
    # Start bz develop
    echo "Debug by G-Able"  
    echo "Skip command mutt"  
    # if variable ERR_EMAIL_TO have value send mail.
    #if [ ${ERR_EMAIL_TO} ]; then
    #  mutt -H ${HedrFileerr}  < ${BODY}
    #fi
    # End

    if [ `echo ${PROCESS_NAME} | cut -c1-5` = "P_MN_" ] && [ "z${ERR_MOBLIST_BI}" != "z" ]; then
      Messagefailed="[Failed][${PROCESS_NAME}][${G_MNTH}]"
      echo ${ERR_MOBLIST_BI} | nawk 'BEGIN{line=1}{text="";for (i=1; i<=NF; i++) {print $i"|""'"${MSG_GW}"'""|""'"${Messagefailed}"'""|""'"${ERR_MSG_FROM}"'"};}' > ${PathSMSGateway}/failed_process.txt
    fi

    rm -f ${HedrFileerr}
    rm -f ${BODY}
  fi

  ## if BUSINESS_DATE not have value auto assign current date to BUSINESS_DATE
  if ! [ ${BUSINESS_DATE} ]; then
    BUSINESS_DATE="`date +%Y%m%d`"
  fi

  ## Add 2012-03-29 by Apidet P.
  ## Error code condition alert

  ## G-Able change commad to vertica by Suebsakul A.
  # Change exec to vertica 
  #. ${MasterBteq} -md "command" -cm "exec ${CTLMCDB}.CTLFW_Log_Error('${BUSINESS_DATE}' (DATE, FORMAT 'YYYYMMDD'),date,time,'${PROCESS_NAME}',${PROCESS_ID},session,'${DB}','${TABLE_NAME}',${ERROR_CODE},${TRANSFORM_TYPE});" -lf "/dev/null"

  if [ -z ${PROCESS_ID} ];then
    PROCESS_ID=0
  fi

  if [ -z ${TRANSFORM_TYPE} ];then
    TRANSFORM_TYPE=0
  fi  

  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
  # . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


  CmdExec=${SQL_EXEC_CTLFW_Log_Error}

  . ${MasterBteq} -md "mysql_command" -cm "${CmdExec}" -lf "/dev/null"

  echo "Debug by G-Able"  
  echo "After call MasterBteq"  

  case ${ERROR_CODE} in
    1014) exit 1;;
    1009) exit 2;;
    1015) exit 4;;
    1003) exit 40;;
    *) exit 8;;
  esac

}

#******************************************************************************
# Function Name        : Func_Collect_Statistic
# Function Description : Collect Statistic Table.
# Parameter            : 1. Database name.
#                        2. Table name.
#******************************************************************************
Func_Collect_Statistic() {

  iecho "INF: Start Collect Statistic on table ${2}." | tee -a ${LOGFILE}

  . ${CollectStat} "${1}" "${2}"
  RETURN_CODE=$?

  return ${RETURN_CODE}
}

#********************************************************************************
# Function Name        : Func_Grep_Error_From_Log_File
# Function Description : Get result and error message from log file.
# Parameter            : 1. Log file.
#********************************************************************************
Func_Grep_Error_From_Log_File() {

  if [ ${RETURN_CODE} -eq 0 ]; then

    ChkType=`grep 'Help information' ${1} | wc -l`

    if [ ${ChkType} -eq 1 ]; then
      #grep for help stats log
      ACTIVITY_COUNT=`grep 'row\.' ${1} |tail -1 | grep '^ \*\*\*' | nawk '{print $(NF-1)}' | sed s/one/1/ | sed s/One/1/ | sed s/no/0/ | sed s/No/0/ | tail -1 | bc`
    else
      if [ $(grep 'import vartext' ${1}|wc -l) -ge 1 ]; then
        #grep for import file from bteq.
        ACTIVITY_COUNT=`grep 'Accepted' ${1} | tail -1 | grep '^ \*\*\*'| nawk '{print $(NF-3)}' | sed s/\,//`
      else
        #grep for general log
        ACTIVITY_COUNT=`grep 'row' ${1} |tail -1 | grep '^ \*\*\*' | nawk '{print $(NF-2)}' | sed s/one/1/ | sed s/One/1/ | sed s/no/0/ | sed s/No/0/ | tail -1 | bc`
      fi
    fi

  else
   #ERROR_MSG=`tail -20 ${1} | grep 'Failure'| sed s/\'//g | sed s/\*//g`
   ERROR_MSG=`grep 'Failure' ${1} | tail -1 | sed s/\'//g | sed s/\*//g`
   if [[ ${ERROR_MSG} != "" ]]; then
   		CheckCollect=`echo ${ERROR_MSG} |awk '{print $2}'`
   		if [ ${CheckCollect} -ne 3624 ]; then
      	iecho "ERR: Error message ($ERROR_MSG)" | tee -a ${LOGFILE}
      	iecho "ERR: See log error in file (${1})" | tee -a ${LOGFILE}
      fi
      RETURN_CODE=9
      return
   fi

   #ERROR_MSG=`tail -20 ${1} | grep 'RDBMS error'| sed s/\'//g`
   ERROR_MSG=`grep 'RDBMS error' ${1} | tail -1 | sed s/\'//g`

   if [[ ${ERROR_MSG} != "" ]]; then

      RETURN_CODE=9
      return
   fi
  fi
}

#********************************************************************************
# Function Name        : Func_Check_File_Exists
# Function Description : Check File Exists
# Parameter            : 1. File Name.
# Return               : 1.
#********************************************************************************
Func_Check_File_Exists() {

#  FileList=`nohup ls ${1} | grep -v 'No such file or directory'`
#  if ! [ ${FileList} ]; then
#        ERROR_MSG="File not found ${1}"
#        RETURN_CODE=9
#        return
#  fi

  if ! test -r ${1} ; then
    iecho "ERR: Cannot find file (${1})." | tee -a ${LOGFILE}
    RETURN_CODE=9
    return ${RETURN_CODE}
  fi

}

#********************************************************************************
# Function Name        : Func_Count_Rows
# Function Description : Call BTEQ script count row.
# Parameter            : 1. Database name.
#                        2. Table name.
# Return               : 1. TOTAL_ROWS_COUNT
#********************************************************************************
Func_Count_Rows() {

TOTAL_ROWS_COUNT=0
CountTmp=${TempPath}/Count${2}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

. ${MasterBteq} -db "${1}" -md mysql_command -cm "select count(*) as tmp_count from ${2};" -ef "${CountTmp}" -lf "${LogTemp}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -eq 0 ]; then

   TOTAL_ROWS_COUNT=`tail -1 ${CountTmp} | awk '{print $1}'`
fi

rm -rf ${CountTmp}
rm -rf ${LogTemp}
return ${RETURN_CODE}
}

#******************************************************************************
# Function Name        : Func_Fixed_Length_Table_Name
# Function Description : Eliminate table name which longer than 25 chars.
# Parameter            : 1. Flat file pattern.
#                        2. Suffix extension name.
#******************************************************************************
Func_Fixed_Length_Table_Name() {

    TEMP_PATTERN_FLAT_FILE=${1}
    if [ ${#TEMP_PATTERN_FLAT_FILE} > 20 ]; then
       FIXED_LENGTH_TABLE_NAME=`echo ${TEMP_PATTERN_FLAT_FILE} | cut -c1-20`
    else
       FIXED_LENGTH_TABLE_NAME=${TEMP_PATTERN_FLAT_FILE}
    fi

    if [[ ${2} != "" ]]; then
       FIXED_LENGTH_TABLE_NAME=${FIXED_LENGTH_TABLE_NAME}_${2}
    fi
}

#********************************************************************************
# Function Name        : Func_Set_Process_ID
# Function Description : Set Process ID before start run Process.
# Parameter            : 1. Process Name
# Return               : 1. PROCESS_ID
#                        2. BUSINESS_DATEKEY
#                        3. BUSINESS_DATE
#********************************************************************************
Func_Set_Process_ID()
{


  if [ ${1} ]; then
    PROCESS_NAME=${1}
    TMP_SetProcID=${TempPath}/SetProcID${1}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

    # G-Able Debug
    # Start
    Func_Debug_Step "1" "${1}"
    Func_Debug_Step "TMP_SetProcID" "${TMP_SetProcID}"
    # End    

#    . ${MasterBteq} -md mysql_command -cm "exec ${CTLMCDB}.TEST_SET_PROCESS_ID('${1}');" -ef "${TMP_SetProcID}" -lf "${LogTemp}"

    ## G-Able change commad to vertica by Suebsakul A.
    # Change exec to vertica 
    # . ${MasterBteq} -md mysql_command -cm "exec ${CTLMCDB}.CTLFW_SET_PROCESS_ID('${1}');" -ef "${TMP_SetProcID}" -lf "${LogTemp}"

  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
#  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    CmdExec=${SQL_EXEC_CTLFW_SET_PROCESS_ID}

    . ${MasterBteq} -md mysql_command -cm "${CmdExec}" -ef "${TMP_SetProcID}" -lf "${LogTemp}"

    RETURN_CODE=$?

    Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"

    if [ ${RETURN_CODE} -eq 0 ]; then

#      Result=`cat ${Temp_Proc}`
#      BUSINESS_DATE=`echo ${Result} |awk '{print $19}'`
#     BUSINESS_DATEKEY=`echo ${Result} |awk '{print $20}'`
#     # Get Process ID and Business Date from Control Framework
#      PROCESS_ID=`echo ${Result} |awk '{print $21}'`
#      Tmp_Process_Name=`echo ${Result} |awk '{print $22}'`
#      BYEAR=`echo ${BUSINESS_DATE}|cut -c1-4`
#      BMONTH=`echo ${BUSINESS_DATE}|cut -c5-6`
#      BDATE=`echo ${BUSINESS_DATE}|cut -c7-8`
#      BUSINESSDATE="${BYEAR}-${BMONTH}-${BDATE}"

        BUSINESS_DATE=`tail -1 ${TMP_SetProcID} |awk '{print $1}'`
        BUSINESS_DATEKEY=`tail -1 ${TMP_SetProcID} |awk '{print $2}'`

        # Get Process ID and Business Date from Control Framework
        PROCESS_ID=`tail -1 ${TMP_SetProcID} |awk '{print $3}'`
        TMP_PROCESS_NAME=`tail -1 ${TMP_SetProcID} |awk '{print $4}'`
        ROUND=`tail -1 ${TMP_SetProcID} |awk '{print $7}'`

        Func_Debug_Step "BUSINESS_DATE" "${BUSINESS_DATE}"

        BYEAR=`echo ${BUSINESS_DATE}|cut -c1-4`
        BMONTH=`echo ${BUSINESS_DATE}|cut -c5-6`
        BDATE=`echo ${BUSINESS_DATE}|cut -c7-8`
        BUSINESSDATE="${BYEAR}-${BMONTH}-${BDATE}"


      rm -rf ${Temp_Proc}
      rm -rf ${LogTemp}
      rm -rf ${SetProcID}

      # G-Able Debug
      # Start
      Func_Debug_Step "PROCESS_NAME" "${PROCESS_NAME}"
      Func_Debug_Step "TMP_PROCESS_NAME" "${TMP_PROCESS_NAME}"
      # End   

      #### Check Result after Complete
      if [[ ${PROCESS_NAME} = ${TMP_PROCESS_NAME} ]]; then
        return 0
      else
        iecho "ERR: Control framework can not set process id (${PROCESS_NAME})." | tee -a ${LOGFILE}
        return 8
        #Func_ErrorExit
      fi
    else
      return ${RETURN_CODE}
      #Func_ErrorExit
    fi
  else
    iecho "ERR: Function require process name." | tee -a ${LOGFILE}
    return 8
    #Func_ErrorExit
  fi
}

#********************************************************************************
# Function Name        : Func_Set_Process_ID_Repair
# Function Description : Reset process_state in control framework.
# Parameter            : No
#********************************************************************************
Func_Set_Process_ID_Repair()
{
    Temp_Proc=${TempPath}/SetProcID${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

  # . ${MasterBteq} -db "${DB}" -md "command" -cm "exec ${CTLMCDB}.CTLFW_Set_Process_Id_Repair('${PROCESS_NAME}','${BUSINESS_DATE}');" -ef "${Temp_Proc}" -lf "${LogTemp}"

  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

  # require variable ${PROCESS_NAME}
  # require variable ${BUSINESS_DATE}
  CmdExec=${SQL_EXEC_CTLFW_SET_PROCESS_ID_REPAIR}

  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${CmdExec}" -ef "${Temp_Proc}" -lf "${LogTemp}"

    # G-Able Debug
    # Start
    Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
    Func_Debug_Step "LogTemp" "${LogTemp}"
    Func_Debug_Step "Temp_Proc" "${Temp_Proc}"
    # cat ${Temp_Proc}

    # End     

  if [ ${RETURN_CODE} -eq 0 ]
  then
    Result=`cat ${Temp_Proc} | grep ^P`

    # BUSINESS_DATEKEY=`echo ${Result} |awk '{print $22}'`
    # PROCESS_ID=`echo ${Result} |awk '{print $23}'`
    # Tmp_Process_Name=`echo ${Result} |awk '{print $24}'`

    BUSINESS_DATEKEY=`echo ${Result} |awk '{print $4}'`
    PROCESS_ID=`echo ${Result} |awk '{print $2}'`
    Tmp_Process_Name=`echo ${Result} |awk '{print $1}'`


    Func_Debug_Step "BUSINESS_DATEKEY" "${BUSINESS_DATEKEY}"
    Func_Debug_Step "PROCESS_ID" "${PROCESS_ID}"
    Func_Debug_Step "Tmp_Process_Name" "${Tmp_Process_Name}"
    # exit 1    

    rm -rf ${Temp_Proc}

    #### Check Result after Complete
    if ! [[ ${PROCESS_NAME} = ${Tmp_Process_Name} ]]
    then
      iecho "ERR: Control framework can not set process id (${Process_Name}).           " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      Func_ErrorExit 3003
    fi
  else
    iecho "ERR: Control framework can not set process id (${Process_Name}).           " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
    Func_ErrorExit 3003
  fi
}

#********************************************************************************
# Function Name        : Func_Process_Done
# Function Description : Set process status is done.
# Parameter            : 1. Process Name
#********************************************************************************
Func_Process_Done()
{
  if [ ${1} ]; then
    PROCESS_NAME=${1}

    . ${MasterBteq} -md mysql_command -cm "exec ${CTLMCDB}.CTLFW_Process_Done('${1}');" -lf "${LogTemp}"

    RETURN_CODE=$?
    if [ ${RETURN_CODE} -eq 0 ]; then
      iecho "INF: Set status process ${PROCESS_NAME} is done..." | tee -a ${LOGFILE}
    else
      return ${RETURN_CODE}
      #Func_ErrorExit
    fi
  else
    iecho "ERR: Function require process name." | tee -a ${LOGFILE}
    return 8
    #Func_ErrorExit
  fi
}


#********************************************************************************
# Function Name        : Func_Get_CTLFW_Database(
# Function Description : Get Control framework database name.
# Parameter            :
#********************************************************************************
Func_Get_CTLFW_Database()
{
  CONFIG_PATH=${HOME_PATH}/EDW/CONF/TD
  CONFIG_NAME="Database_Configuration.cfg"

  CTLMCDB=`grep ^ctlfw\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`
  CTLVRDB=`grep ^ctlfw\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f3 -d'|'`
  CTLVWDB=`grep ^ctlfw\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f4 -d'|'`
}


#********************************************************************************
# Function Name        : Func_Get_Database_Name(
# Function Description : Get Database Name.
# Parameter            : 1. Database Name
#                        2. Database Type [WORKDB|TARGETDB|UTLDB]
#********************************************************************************
Func_Get_Database_Name()
{

DB=$1
DBTYPE=$2

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

CONFIG_PATH=${HOME_PATH}/EDW/CONF/TD
CONFIG_NAME="Database_Configuration.cfg"

case ${DBTYPE} in
        "WORKDB")     Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f5 -d'|'`;;
        "TARGETDB")   Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`;;
        "UTLDB")      Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f4 -d'|'`;;
        "ODSDB")      Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f11 -d'|'`;;
        "VIEWDB")     Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f7 -d'|'`;;
        "VIEWLOADDB") Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f6 -d'|'`;;
        "TRANSFORMDB") Result=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f10 -d'|'`;;
        *) Result="";;
esac

echo ${Result}
}

#********************************************************************************
# Function Name        : Func_Get_TableName_Step
# Function Description : Get TableName Form ProcessName.
# Parameter            : 1. Process Name
#********************************************************************************
Func_Get_TableName_Step()
{
  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


  PROCESS_NAME=$1
  TargetTable=${TempPath}/GetTargetTable_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

  # SCRIPT=`echo "Select T_Dbname (Title ''), T_Tblname (Title ''),Transform_Type (Title ''),S_Tblname (Title '')
  #            From  ${CTLVWDB}.CTLFW_Process
  #            Where Process_Name = '${PROCESS_NAME}';"`

  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


  SCRIPT=${SQL_Get_TableName_Step}

  . ${MasterBteq} -md mysql_command -cm "${SCRIPT}" -ef "${TargetTable}" -lf "${LogTemp}"

  RETURN_CODE=$?

  if [ ${RETURN_CODE} -ne 0 ]; then
    iecho "ERR: Get staging table in ${PROCESS_NAME} Fail(${RETURN_CODE})." | tee -a ${LOGFILE}
    rm -rf ${TargetTable}
    return ${RETURN_CODE}
    #Func_ErrorExit
  else

    # G-Able Debug
    # Start
    Func_Debug_Step "TargetTable" ${TargetTable}
    # End

    Result=`cat ${TargetTable}`
    if ! [ "${Result}" ]; then
      iecho "ERR: Not found process name in control framework (${PROCESS_NAME})." | tee -a ${LOGFILE}
      rm -rf ${TargetTable}
      return 8
      #Func_ErrorExit
    else
      DB=`echo ${Result} | awk '{print $1}'`
      TABLE_NAME=`echo ${Result} | awk '{print $2}'`
      TRANSFORM_TYPE=`echo ${Result} | awk '{print $3}'`
      VIEW_NAME=`echo ${Result} | awk '{print $4}'`

      TABLE_NAME=`echo ${TABLE_NAME} | tr '[:lower:]' '[:upper:]'`
      VIEW_NAME=`echo ${VIEW_NAME} | tr '[:lower:]' '[:upper:]'`
      TRF_TABLE=`echo ${VIEW_NAME} | cut -c3-`
      TRNF_TABLE=`echo ${VIEW_NAME} | awk '{print $1}'`

      CTLTemp=${TempPath}/GetCtlID.`date +%Y%m%d%H%M%S`.$$.$RANDOM

      # G-Able Debug
      # Start
      Func_Debug_Step "Result" ${Result}
      # DB='edw'
      # End      

      # . ${MasterBteq} -md mysql_command -cm "SELECT CTL_ID,FILE_ID FROM ${CTLVWDB}.CTLFW_File_Process Where Process_Name = '${PROCESS_NAME}' LIMIT 1;" -ef "${CTLTemp}" -lf "${LogTemp}"

      # G-Able by Suebsakul.A 2020-08-30 
      # Load variable for dynamic sql
      #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

      ##### Get Configuration for MySQL
      . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


      SQLcmd=${SQL_Get_CTL_ID_and_FILE_ID}

      . ${MasterBteq} -md mysql_command -cm "${SQLcmd}" -ef "${CTLTemp}" -lf "${LogTemp}"

      # G-Able Debug
      # Start
      Func_Debug_Step "Result" ${Result}
      # End   

      Result=`cat ${CTLTemp}`

      # G-Able Suebsakul.A
      # Commment by not sure why split spring on columns 5 and 6
      # CTL_ID=`echo ${Result} | awk '{print $5}'`
      # FILE_ID=`echo ${Result} | awk '{print $6}'`

      # new modify columns 1 and 2 reference from SQL Statment
      CTL_ID=`echo ${Result} | awk '{print $1}'`
      FILE_ID=`echo ${Result} | awk '{print $2}'`      

      Func_Debug_Step "Result" "${Result}"
      Func_Debug_Step "CTL_ID" "${CTL_ID}"
      Func_Debug_Step "FILE_ID" "${FILE_ID}"
      # exit 1


      rm -rf ${CTLTemp}
      rm -rf ${TargetTable}
    fi
  fi
}

#********************************************************************************
# Function Name        : Func_Create_Log_Path
# Function Description : Create Path for all log.
# Parameter            :
#********************************************************************************

Func_Create_Log_Path()
{
mkdir -p -m 2775 ${ProcessLogPath}
#mkdir -p -m 2775 ${MloadLogPath}
#mkdir -p -m 2775 ${ReconcileLogPath}
#mkdir -p -m 2775 ${TransformLogPath}
#mkdir -p -m 2775 ${CheckRILogPath}
#mkdir -p -m 2775 ${LoadTargetLogPath}
#mkdir -p -m 2775 ${LoadSemanticLogPath}
#mkdir -p -m 2775 ${SurrogateKeyLogPath}
#mkdir -p -m 2775 ${AuditLogPath}
#mkdir -p -m 2775 ${MiningLogPath}
#mkdir -p -m 2775 ${PurgeLogPath}
#mkdir -p -m 2775 ${UnloadLogPath}
mkdir -p -m 2775 ${OutboundLogPath}
#mkdir -p -m 2775 ${XMLLogPath}
#mkdir -p -m 2775 ${ODILogPath_T1}
#mkdir -p -m 2775 ${ODILogPath_T2}
#mkdir -p -m 2775 ${ODILogPath_T3}
#mkdir -p -m 2775 ${ODILogPath_AD}
#mkdir -p -m 2775 ${ODILogPath_OB}
#mkdir -p -m 2775 ${LoadTPTLogPath}
#mkdir -p -m 2775 ${TPTErrLogPath}
}

#********************************************************************************
# Function Name        : Func_LastDayOfMonth
# Function Description : Calculate last date of month.
# Parameter            :
#********************************************************************************
Func_LastDayOfMonth()
{
  typeset year=$1
  typeset month=$2

  if [ ${month} -lt 1 ] || [ ${month} -gt 12 ]
  then
    echo "ERR: invalid month"
    exit 1
  fi

  if [ ${month} -eq 1 ] || [ ${month} -eq 3 ]  || [ ${month} -eq 5 ] || [ ${month} -eq 7 ] || \
     [ ${month} -eq 8 ] || [ ${month} -eq 10 ] || [ ${month} -eq 12 ]
  then
    last_day=31
  else
    if [ ${month} -eq 2 ]
    then
      X=`expr ${year} % 4`
      if [ ${X} -eq 0 ]
      then
        last_day=29
      else
        last_day=28
      fi
    else
      last_day=30
    fi
  fi
  echo ${last_day}
}

#********************************************************************************
# Function Name        : Func_ShiftDate
# Function Description : Calculate date.
# Parameter            : 1. Standard date
#                        2. Plus/Minus date (+/-)
#********************************************************************************
Func_ShiftDate()
{
  OldDate=`echo $1|tr -d '-'`
  NumOfDay=${2:-0}
  DateFormat=${3:-"YYYY-MM-DD"}

  Year=`echo ${OldDate} | cut  -c1-4 |bc`
  Month=`echo ${OldDate} | cut  -c5-6|bc`
  Day=`echo ${OldDate} | cut  -c7-8|bc`
  newYear=${Year}
  newMonth=${Month}
  newDay=`echo ${NumOfDay}+${Day}|bc`
  LastDay=`Func_LastDayOfMonth  ${newYear} ${newMonth}`

  if [ ${NumOfDay} -gt 0 ]
  then
      while [ ${LastDay} -lt ${newDay} ]
      do
          if [ ${newMonth} -ne 12 ]
          then
              let newMonth=${newMonth}+1
          else
              let newMonth=1
              let newYear=${newYear}+1
          fi
          let newDay=${newDay}-${LastDay}
          LastDay=`Func_LastDayOfMonth  ${newYear} ${newMonth}`
      done
  elif [ ${NumOfDay} -le 0 ]
  then
    while [ ${newDay} -le 0 ]
    do
        if [ ${newMonth} -ne 1 ]
        then
            let newMonth=${newMonth}-1
        else
            let newMonth=12
            let newYear=${newYear}-1
        fi
        LastDay=`Func_LastDayOfMonth  ${newYear} ${newMonth}`
        let newDay=${newDay}+${LastDay}
    done
    newDay1=`echo ${LastDay}-${newDay}|bc`
    newDay=`echo ${LastDay}-${newDay1}|bc`
  fi


  if [ ${DateFormat} == "YYYY-MM-DD" ]; then
    printf "%04d-%02d-%02d"  "${newYear}" "${newMonth}" "${newDay}"
  elif [ ${DateFormat} == "YYYYMMDD" ]; then
    printf "%04d%02d%02d"  "${newYear}" "${newMonth}" "${newDay}"
  fi
}

#********************************************************************************
# Function Name        : Func_Check_Error_ODI
# Function Description : Check error infrom ODI step.
# Parameter            : 1. Log file from ODI.
#********************************************************************************
Func_Check_Error_ODI()
{

       SESSION_ODI=`grep 'Status message is : Session Failed :' ${LogINFOODI}|awk -F':' '{print $3}'|sed 's/ //g'|tail -1`

       . ${ScriptPath}/Get_SessionError.sh "${SESSION_ODI}" > /dev/null 2>&1

       if [ ${RETURN_CODE} -eq 2 ]
       then
           iecho "ERR: Execute command session error failed." | tee -a ${LOGFILE}
       fi

       SESStatus=${TmpPath}/GetSession_"${SESSION_ODI}".ERR
       SESSNO=`cat "${SESStatus}"|awk -F'|' '{print $1}'`
       ERRGRP=`cat "${SESStatus}"|awk -F'|' '{print $2}'`
       DESCERROR=`cat "${SESStatus}"|awk -F'|' '{print $3}'`
       DESCERROR_TD=`cat "${SESStatus}"|awk -F'|' '{print $4}'`
       TOGRP=`cat "${SESStatus}"|awk -F'|' '{print $5}'`

       if [ "${TOGRP}" == "BI" ] || [ "z${TOGRP}" == "z" ]
       then
          ContactTo="${ERR_EMAIL_BI} (${MOBILELIST_BI})"

       elif [ "${TOGRP}" == "DBA" ]
       then
         ContactTo="${ERR_EMAIL_DBA} (${MOBILELIST_DBA})"
       fi
       ## Check session number in group ##

          iecho "ERR: SCENARIO: ${SCNName} Fail." | tee -a ${LOGFILE}
          iecho "ERR: Session Number: ${SESSNO}  " | tee -a ${LOGFILE}
          iecho "ERR: Error Group Code:  ${ERRGRP} " | tee -a ${LOGFILE}
          iecho "ERR: Error Group Description: ${DESCERROR} " | tee -a ${LOGFILE}
          iecho "ERR: Error Code Description: ${DESCERROR_TD} " | tee -a ${LOGFILE}
          iecho "ERR: Contact To: ${TOGRP} (${ContactTo})" | tee -a ${LOGFILE}
          iecho "ERR: See Log File (${LogINFOODI})" | tee -a ${LOGFILE}
          Func_ErrorExit ${ERRGRP}

}

#********************************************************************************
# Function Name        : Func_Get_Record
# Function Description : Select table SNP_STEP_REPORT.
# Parameter            : Process name
#********************************************************************************
Func_Get_Record()
{
        PROCESS_NAME=$1

        ## Define value to parameter ##
        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT:-0}
        TOTAL_ROWS_INSERT=${TOTAL_ROWS_INSERT:-0}
        TOTAL_ROWS_UPDATE=${TOTAL_ROWS_UPDATE:-0}
        TOTAL_ROWS_DELETE=${TOTAL_ROWS_DELETE:-0}
        TOTAL_ROWS_MERGE=${TOTAL_ROWS_MERGE:-0}
        ROWS_CONSIDERED=${ROWS_CONSIDERED:-0}
        ROWS_NOT_CONSIDERED=${ROWS_NOT_CONSIDERED:-0}
        ROWS_REJECTED=${ROWS_REJECTED:-0}
        ROWSSTET1=${ROWSSTET1:-0}
        ROWSSTET2=${ROWSSTET2:-0}

        ## Get Session id ##
        SESSION_ODI=`grep 'ended with status' ${LogINFOODI}|awk -F' ' '{print $(NF-5)}'|tail -1`
        Prefixproc=`echo "${PROCESS_NAME}"|cut -d'_' -f1-2|awk '{print $1}'`

  if [ "z${SESSION_ODI}" == "z" ]
  then
                iecho "ERR:  Session number is null"                         | tee -a ${LOGFILE}
                Func_ErrorExit 1010
  fi
        ## Type database ##
        #DBType=`Func_Get_Database_Name ${DB} "VIEWLOADDB"`
        if [ "${Prefixproc}" == "P_TO" ]
        then
                if [ "$(grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f9 -d'|')" == "N/A" ]
                then
                        DBType=$(grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f6 -d'|')
                elif [ "z$(grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f9 -d'|')" != "z" ]
                then
                        DBType=$(grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f9 -d'|')
                fi
        else
                DBType=`Func_Get_Database_Name ${DB} "VIEWLOADDB"`
        fi
        . ${ScriptPath}/Scripts_snprecord.sh "${SESSION_ODI}" "${DBType}" "${TABLE_NAME}"> /dev/null 2>&1

        ## SESS_NO|SESS_NAME|SCHEMA_NAME|TABLE_NAME|NB_ROW|NB_INS|NB_UPD|NB_HISTORY|FLAG_MERGE_INS|FLAG_MERGE_UPD|NB_DEL|NB_ERR|SESS_BEG
        ## 5|6|7|8|9|10|11|12|13
        ## 10571005|SCN_LD_BIS_TRNS_REQ_D|DESVLCRM|BIS_TRNS_REQ|70|70|0|0|0|0|70|24-AUG-12

        TOTAL_ROWS_INPUT=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $5}'`
        TOTAL_ROWS_INSERT=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $6}'`
        TOTAL_ROWS_UPDATE=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $7}'`
        TOTAL_ROWS_HISTORY=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $8}'`

        ## Flag Condition Merge : Flag = 1 ==> Mergw condtion ,Flag = 0 ==> Not Merge Condtion ##
        FLAG_MERGE_INS=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $9}'`
        FLAG_MERGE_UPD=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $10}'`
        TOTAL_ROWS_DELETE=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $11}'`
        TOTAL_ROWS_ERROR=`head -1 "${TempPath}/LOG_${SESSION_ODI}_${DBType}_${TABLE_NAME}.log"|awk -F'|' '{print $12}'`


        if [ "${Prefixproc}" == "P_LD" ]
        then
                if [ ${TOTAL_ROWS_INPUT} -ne 0 ]
                then
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                else
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INSERT}
                fi
                TOTAL_ROWS_INSERT=${TOTAL_ROWS_INSERT}
                TOTAL_ROWS_UPDATE=0
                TOTAL_ROWS_DELETE=0

        elif [ "${Prefixproc}" == "P_TO" ] || [ "${Prefixproc}" == "P_SE" ]
        then
                if [ "${FLAG_MERGE_INS}" == "1" ] ## Insert only
                then
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_INSERT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_UPDATE=0
                        TOTAL_ROWS_DELETE=0
                        TOTAL_ROWS_MERGE=0

                elif [ "${FLAG_MERGE_UPD}" == "1" ] ## Update only
                then
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_INSERT=0
                        TOTAL_ROWS_UPDATE=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_DELETE=0
                        TOTAL_ROWS_MERGE=0
                else
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_INSERT=0
                        TOTAL_ROWS_UPDATE=0
                        TOTAL_ROWS_DELETE=0
                        TOTAL_ROWS_MERGE=${TOTAL_ROWS_INPUT}
                fi

        elif [ "${Prefixproc}" == "P_TL" ]
        then
                if [ ${TRANSFORM_TYPE} -eq 6 ] ## Transfrom type 6 --> Delete flag
                then
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_INSERT=0
                        TOTAL_ROWS_DELETE=${TOTAL_ROWS_UPDATE}
                        TOTAL_ROWS_UPDATE=0
                        TOTAL_ROWS_MERGE=0

                elif [ ${TRANSFORM_TYPE} -eq 7 ]  ## Transfrom type 7 --> Upsert
                then
                        if [ "${FLAG_MERGE_INS}" == "1" ] ## Insert only
                        then
                                TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_INSERT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_UPDATE=0
                                TOTAL_ROWS_DELETE=0
                                TOTAL_ROWS_MERGE=0

                        elif [ "${FLAG_MERGE_UPD}" == "1" ] ## Update only
                        then
                                TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_INSERT=0
                                TOTAL_ROWS_UPDATE=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_DELETE=0
                                TOTAL_ROWS_MERGE=0
                        else
                                TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_INSERT=0
                                TOTAL_ROWS_UPDATE=0
                                TOTAL_ROWS_DELETE=0
                                TOTAL_ROWS_MERGE=${TOTAL_ROWS_INPUT}
                        fi

                elif [ ${TRANSFORM_TYPE} -eq 8 ]  ## Transfrom type 8 --> insert only
                then
                        if [ "${FLAG_MERGE_INS}" == "1" ]
                        then
                                TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_INSERT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_UPDATE=0
                                TOTAL_ROWS_DELETE=0
                                TOTAL_ROWS_MERGE=0
                        else
                                TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                                TOTAL_ROWS_INSERT=0
                                TOTAL_ROWS_UPDATE=0
                                TOTAL_ROWS_DELETE=0
                                TOTAL_ROWS_MERGE=${TOTAL_ROWS_INPUT}
                        fi

                elif [ ${TRANSFORM_TYPE} -eq 1 ]  ## Transfrom type 1 --> History
                then
                        TOTAL_ROWS_INPUT=${TOTAL_ROWS_INPUT}
                        TOTAL_ROWS_INSERT=${TOTAL_ROWS_INSERT}
                        TOTAL_ROWS_UPDATE=${TOTAL_ROWS_UPDATE}
                        TOTAL_ROWS_DELETE=0
                        TOTAL_ROWS_MERGE=0
                fi
      fi

}

#******************************************************************************
# Function Name        : Func_Complete
# Function Description : Send Email or Msg when run success.
#******************************************************************************
Func_Complete()
{
  if [ "z${PROCESS_NAME}" != "z" ]; then
    vol_last_run=0
    BODY=${TempPath}/Bodymailerr_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    ls ${LOGFILE} > /dev/null 2>&1
    if [ $? -eq 0 ]; then
      vol_last_run=`cat -n ${LOGFILE}|grep "M A I N"|awk '{print $1}'|tail -1`
      vol_last_run=${vol_last_run:-0}
      numline=`wc -l ${LOGFILE} |awk '{print $1}'`
      numlinenew=`echo ${numline} - ${vol_last_run} + 2 |bc`
      tail -${numlinenew} ${LOGFILE} > ${BODY}
    fi

    typeset Host=`hostname |cut -d. -f1`
    MailHedrsuccess="[EDW] Successed on Process ${PROCESS_NAME}"

    HedrFilesuccess=${TempPath}/Heardermailerr_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    echo "From:" "${Host}"   > ${HedrFilesuccess}
    echo "To:" "${SUC_EMAIL_TO}" >> ${HedrFilesuccess}
    echo "Cc:" "${SUC_EMAIL_CC}"   >> ${HedrFilesuccess}
    echo "Subject:" ${MailHedrsuccess} >> ${HedrFilesuccess}

    # if variable SUC_EMAIL_TO have value send mail.
    if [ ${SUC_EMAIL_TO} ]; then
      mutt -H ${HedrFilesuccess}  < ${BODY}
    fi

    if [ "z${SUC_MOBLIST_BI}" != "z" ]; then
      Messagesuccess="[Success][${PROCESS_NAME}][${G_MNTH}]"
      echo ${SUC_MOBLIST_BI} | nawk 'BEGIN{line=1}{text="";for (i=1; i<=NF; i++) {print $i"|""'"${MSG_GW}"'""|""'"${Messagesuccess}"'""|""'"${SUC_MSG_FROM}"'"};}' > ${PathSMSGateway}/success_process.txt
    fi

    #rm -f ${HedrFilesuccess}
    #rm -f ${BODY}
  fi

}


#********************************************************************************
# Function Name        : Func_Get_CTLFW_Database(
# Function Description : Get Control framework database name.
# Parameter            :
#********************************************************************************
Func_Get_BKey_Database()
{
  CONFIG_PATH=${HOME_PATH}/EDW/CONF/TD
  CONFIG_NAME="Database_Configuration.cfg"

  BKEYDB=`grep ^bkey\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`
  BKEYVRDB=`grep ^bkey\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f3 -d'|'`
  BKEYVMDB=`grep ^bkey\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f4 -d'|'`
}

#******************************************************************************
# Function Name        : Func_Get_Workload_User
# Function Description : Get Workload TD Username and Password.
# Function Author      : Teradata.
# Function Created Date: 2013-03-26
#******************************************************************************
Func_Get_Workload_User()
{
# set -x
  AllPam="$@"

  if [ -f ${ConfigPath}/WorkLoad${WKLDName}.cfg ]
  then
    WKLDCONF=${ConfigPath}/WorkLoad${WKLDName}.cfg
  else
    echo "Warning: (${ConfigPath}/WorkLoad${WKLDName}.cfg) Work Load Config doesn't exist."
    WKLDCONF=${ConfigPath}/WorkLoad.cfg
  fi

  i=1   # not read first line.
  while read obj
  do
    if [ ${i} -gt 1 ]
    then
      ExeTyp=$(echo ${obj} | awk -F',' '{print $1}')
      Elmnt=$(echo ${obj} | awk -F',' '{print $2}')
      TDACCSTR=$(echo ${obj} | awk -F',' '{print $3}')

      if [ "$(echo ${AllPam} | grep -i "${ExeTyp}")" != "" ]
      then
        eval "TDUSER=\${${Elmnt}USER:-${TDUSER}}"
        eval "TDPWD=\${${Elmnt}PWD:-${TDPWD}}"
        break
      fi
    fi
    i=$(expr ${i} + 1)
  done < ${WKLDCONF}
}

#******************************************************************************
# Function Name        : Func_STDErrorExit
# Function Description : Exit from process and return code to CTL-M.
# Function Author      : Teradata.
# Function Created Date: 2013-04-01
#******************************************************************************
Func_STDErrorExit()
{
  if [ ${1} ]; then
    STD_ERROR_CODE=${1}
  else
    STD_ERROR_CODE=9999
  fi

  case ${STD_ERROR_CODE} in
  1) exit 1;;
  2) exit 2;;
  4) exit 4;;
  30) exit 30;;
  31) exit 31;;
  32) exit 32;;
  40) exit 40;;
  50) exit 50;;
  60) exit 60;;
  *) exit 8;;
  esac

}

#********************************************************************************
# Function Name        : Func_Get_ODI_Error
# Function Description : Check error infrom ODI step.
# Function Author      : Teradata.
# Function Created Date: 2013-03-28
#********************************************************************************
Func_Get_ODI_Error()
{
  PROCESS_NAME=$1
  LogINFOODI=$2
  SCNName=$3
  SESS_NO_F=`grep 'Status message is : Session Failed :' ${LogINFOODI}|awk -F':' '{print $3}'|sed 's/ //g'|tail -1`
  SESS_NO_S=`grep 'ended with status' ${LogINFOODI}|awk -F' ' '{print $(NF-5)}'|tail -1`
  SESS_NO_T=`grep 'NOTIFICATION ODI-1019: Session' ${LogINFOODI}|awk -F':' '{print $4}' |awk -F ' ' '{print $2}'|tail -1`
  SESSION_ODI=${SESS_NO_F:-${SESS_NO_S:-${SESS_NO_T}}}

  sqlErrCode=`grep -w "SQLCODE=" "$LogINFOODI" | tail -1 |awk -F'SQLCODE=' '{print $2}' |awk -F',' '{print $1}' | sed 's/ //g'`
  if [ "${sqlErrCode}" ]
  then
    stdErrCode=`grep -w "${sqlErrCode}" "${STD_ErrorConfigFile}"|cut -d "|" -f 1`
  fi

  if [ "${stdErrCode}" ]
  then
    ERRKEYWORD=${stdErrCode}
  else
    Prefixproc=`echo "${PROCESS_NAME}"|cut -d'_' -f1-2|awk '{print $1}'`
    ### Extraction Error Group
    if [ "${Prefixproc}" == "P_EX" ]
    then
      if [ `fgrep "ERROR: Can Not Find Data File" "$LogINFOODI" | tail -1 | sort | uniq | wc -l 2>/dev/null` -eq 1 ]
      then
        ERRKEYWORD="TPT: File does not exist"
      elif [ `fgrep "ERROR: Row Count Not Match" "$LogINFOODI" | tail -1 | sort | uniq | wc -l 2>/dev/null` -eq 1 ]
      then
        ERRKEYWORD="AuditData"
      elif [ `fgrep "ERROR: MD5Sum Not Match" "$LogINFOODI" | tail -1 | sort | uniq | wc -l 2>/dev/null` -eq 1 ]
      then
        ERRKEYWORD="AuditData"
      else
        ERRKEYWORD="DATA SET AVAL"
      fi
    ### TPT Error Group
    elif [ "${Prefixproc}" == "P_LD" ]
    then
      LoadStatFile=${LoadTPTLogPath}/${PROCESS_NAME}.stats
      if [ -r "${LoadStatFile}" ]
      then
        badDataRow=`sed -n '1p' "$LoadStatFile" | awk -F '|' '{print $10}'`
        if [ ${badDataRow:-0} -gt 0 ]
        then
          ERRKEYWORD="TPT: File invalid format"
        fi
      elif [ `fgrep "TPT: File does not exist" "$LogINFOODI" | tail -1 | sort | uniq | wc -l 2>/dev/null` -eq 1 ]
      then
        ERRKEYWORD="TPT: File does not exist"
      fi ##end if [ -r "${LoadStatFile}" ]
    elif [ "${Prefixproc}" == "P_AD" ]
    then
      if [ `fgrep "Audit Script Failed" "$LogINFOODI" | tail -1 | sort | uniq | wc -l 2>/dev/null` -eq 1 ]
      then
        ERRKEYWORD="AuditData"
      fi
    fi ##end if [ "${Prefixproc}" ]
  fi ##end if [ "${stdErrCode}" == "" ]

  if [ "${ERRKEYWORD}" == "" ]
  then
    ERRKEYWORD="Other"
  fi

  STDERRGRP=`grep "${ERRKEYWORD}" "${STD_ErrorConfigFile}"|cut -d "|" -f 2`
  STDERRDESC=`grep "${ERRKEYWORD}" "${STD_ErrorConfigFile}"|cut -d "|" -f 3`
  OWNERGRP=`grep "${ERRKEYWORD}" "${STD_ErrorConfigFile}"|cut -d "|" -f 4`

  if [ "${OWNERGRP}" == "BI" ] || [ "z${OWNERGRP}" == "z" ]
  then
     ContactTo="${ERR_EMAIL_BI} (${MOBILELIST_BI})"
  elif [ "${OWNERGRP}" == "DBA" ]
  then
    ContactTo="${ERR_EMAIL_DBA} (${MOBILELIST_DBA})"
  fi

  # Check session number in group ##
  DESCERROR_TD=`fgrep "RuntimeError:" ${LogINFOODI} |tail -1`

  ## Other Error ##
  if ! [ "${DESCERROR_TD}" ]
  then
    ## For ERROR Error ##
    DESCERROR_TD=`fgrep "ERROR:" ${LogINFOODI} |tail -1`
    if ! [ "${DESCERROR_TD}" ]
    then
      ## For SyntaxError Error ##
      DESCERROR_TD=`fgrep "SyntaxError:" ${LogINFOODI} |tail -1`
      if ! [ "${DESCERROR_TD}" ]
      then
        ### For TD Error ####
        DESCERROR_TD=`fgrep "JDBCException:" ${LogINFOODI} |tail -1`
        if ! [ "${DESCERROR_TD}" ]
        then
          ## For TypeError Error ##
          DESCERROR_TD=`fgrep "TypeError:" ${LogINFOODI} |tail -1`
          if ! [ "${DESCERROR_TD}" ]
          then
            ## For NameError Error ##
            DESCERROR_TD=`fgrep "NameError:" ${LogINFOODI} |tail -1`
            if ! [ "${DESCERROR_TD}" ]
            then
              ## For IOError Error ##
              DESCERROR_TD=`fgrep "IOError:" ${LogINFOODI} |tail -1`
              if ! [ "${DESCERROR_TD}" ]
              then
                ## For UnicodeDecode Error ##
                DESCERROR_TD=`fgrep "UnicodeDecodeError:" ${LogINFOODI} |tail -1`
                if ! [ "${DESCERROR_TD}" ]
                then
                  ## For Attribute Error ##
                  DESCERROR_TD=`fgrep "AttributeError:" ${LogINFOODI} |tail -1`
                  if ! [ "${DESCERROR_TD}" ]
                  then
                    ## For Value Error ##
                    DESCERROR_TD=`fgrep "ValueError:" ${LogINFOODI} |tail -1`
                    if ! [ "${DESCERROR_TD}" ]
                    then
                      ### For ODI Standard Error ####
                      DESCERROR_TD=`fgrep "Caused By:" ${LogINFOODI} |tail -1`
                      if ! [ "${DESCERROR_TD}" ]
                      then
                        DESCERROR_TD="ODI-"`fgrep "Status message is : Session Failed :" ${LogINFOODI}|tail -1 |awk -F'ODI-' '{print $2}'`
                        if [ "${DESCERROR_TD}" == "ODI-" ]
                        then
                          DESCERROR_TD="ODI-"`fgrep "Status message is :" ${LogINFOODI}|tail -1 |awk -F'ODI-' '{print $2}'`
                        fi # For ODI Standard Error #
                      fi # For ODI Standard Error with session#
                    fi # For ValueError Error #
                  fi # For AttributeError Error #
                fi # For UnicodeDecode Error #
              fi # For IOError Error #
            fi # For NameError Error #
          fi # For TypeError Error #
        fi # For TD Error #
      fi # For SyntaxError Error #
    fi # For ERROR Error #
  fi # Other Error #

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "ERR: Scenario: ${SCNName} Session number: ${SESSION_ODI} Failed." | tee -a ${LOGFILE}
  iecho "ERR: Error Group Code: ${STDERRGRP} " | tee -a ${LOGFILE}
  iecho "ERR: Error Group Description: ${STDERRDESC} " | tee -a ${LOGFILE}
  iecho "ERR: Error Description: ${DESCERROR_TD} " | tee -a ${LOGFILE}
  iecho "ERR: Contact To: ${OWNERGRP} (${ContactTo})" | tee -a ${LOGFILE}
  iecho "ERR: See ODI Log File (${LogINFOODI})" | tee -a ${LOGFILE}
  return ${STDERRGRP}
}

#********************************************************************************
# Function Name         : Func_Display_Log_DI_Tool
# Function Description  : Display Log DI Tool.
# Function Author       : Teradata.
# Function Created Date : 2013-03-28
# Parameter             : Yes
#********************************************************************************
Func_Display_Log_DI_Tool()
{
  LOGFILE=$1
  getStartLineNum=`grep -n "INF: Version" "${LOGFILE}" | tail -1 | awk -F':' '{print $1}'`
  getEndLineNum=`grep -n . "${LOGFILE}" | tail -1 | awk -F':' '{print $1}'`
  RowDisplay=$((${getEndLineNum:-0}-(${getStartLineNum:-0}+1)))
  if [ ${RowDisplay:-0} -gt 0 ]
  then
    tail -$RowDisplay ${LOGFILE}
  fi
}

#********************************************************************************
# Function Name         : Func_ExecTimeUasge
# Function Description  : Calculate Time usage
# Function Author       : Teradata
# Function Created Date : 2013-08-29
# Parameter             : Yes
#********************************************************************************
Func_ExecTimeUasge ()
{
ExecTimeUasge=$(awk -v start_time=$1 -v end_time=$2 'BEGIN {
if ( start_time !~ /^[0-9]/ || end_time !~ /^[0-9]/ )
usage(start_time,end_time)
split(start_time,T2,":")
split(end_time,T1,":")
if( T1[1] < T2[1] )
{
start_time1=start_time
end_time1="23:59:59"
split(start_time1,T2,":")
split(end_time1,T1,":")
start_seconds1=T1[1]*60*60+T1[2]*60
end_seconds1=T2[1]*60*60+T2[2]*60+T2[3]
if ( start_seconds1 > 86401 || end_seconds1 > 86401)
usage("out_off_range","")
elapsed_seconds1=start_seconds1-end_seconds1
start_time2="00:00:00"
end_time2=end_time
split(start_time2,T2,":")
split(end_time2,T1,":")
start_seconds2=T1[1]*60*60+T1[2]*60
end_seconds2=T2[1]*60*60+T2[2]*60+T2[3]
if ( start_seconds2 > 86401 || end_seconds2 > 86401)
usage("out_off_range","")
elapsed_seconds2=start_seconds2-end_seconds2
elapsed_seconds=elapsed_seconds1+elapsed_seconds2+60
}
else
{
start_seconds=T1[1]*60*60+T1[2]*60+T1[3]
end_seconds=T2[1]*60*60+T2[2]*60+T2[3]
if ( start_seconds > 86401 || end_seconds > 86401)
usage("out_off_range","")
elapsed_seconds=start_seconds-end_seconds
}
if( elapsed_seconds < 0 )
{elapsed_seconds=elapsed_seconds*-1
calculate(end_time,start_time,elapsed_seconds)
}
else
calculate(start_time,end_time,elapsed_seconds)
}
function calculate(start_time,end_time,elapsed_seconds){
HH=elapsed_seconds / 3600
MM=(elapsed_seconds % 3600) / 60
SS=elapsed_seconds % 60
printf "%02d:%02d:%02d\n",HH,MM,SS}
function usage(start_time,end_time){
if( start_time=="out_off_range" )
printf "TIME OUT OFF RANGE\n"
else
printf "INVALID TIME FORMAT "start_time" "end_time""
printf "USAGE : Func_ExecTimeUasge <HH:MM[:SS]> <HH:MM[:SS]>\n"
exit}')
}

#******************************************************************************
# Function Name        : Func_Get_Debug_Level
# Function Description : Get store procedure debug level per process type.
# Function Author      : Teradata.
# Function Created Date: 2013-09-06
# Parameter            : Yes
#******************************************************************************
Func_Get_Debug_Level()
{
  ProcType=`echo "${1}"|cut -d'_' -f2|awk '{print $1}'`
  eval "SPDEBUGLEVEL=\${${ProcType}SPDEBUGLEVEL:-${SPDEBUGLEVEL}}"
}

#********************************************************************************
# Function Name         : Func_Sent_SMS
# Function Description  : Send SMS
# Function Author       : Teradata
# Function Created Date : 2013-08-28
# Parameter             : Yes
#********************************************************************************
Func_Sent_SMS()
{
  StatusProcess="${1}"
  ProcDesc="${2}"
  SenderName="${3}"
  StatSent="${4}"
  SendMobNum="${5}"

  StatusProcess=`echo ${StatusProcess} | tr '[:lower:]' '[:upper:]'`
  StatSent=`echo ${StatSent} | tr '[:lower:]' '[:upper:]'`
  SMSlist=`grep ^${PROCESS_NAME} ${ConfigPath}/Edw_Audit.cfg | awk -F'|' '{print $5}'`
  SMSFileName=${LogFilePath}/Temp_SentSMS_${PROCESS_NAME}.txt
  rm -f ${SMSFileName}

  if [ "${SMSlist}" ] || [ "${SendMobNum}" ]
  then
          if [ "${SendMobNum}" ]; then
            SMSMobNum=${SendMobNum}
          else
            SMSMobNum=`grep ^${SMSlist} ${ConfigPath}/Group_User.cfg|awk -F'=' '{print $2}'`
          fi
          if [ "${SMSMobNum}" ]; then
            cat /dev/null > ${SMSFileName}
            for SMSMobNumline in $(echo ${SMSMobNum} | sed -n 1'p' | tr ',' '\n')
            do
               case ${StatSent} in
               "SUCCESS" ) if [ "${StatusProcess}" = "TRUE" ]
                           then
                               echo "${SMSMobNumline}|E033|SUCCESS : Process = ${PROCESS_NAME}, ${ProcDesc}|${SenderName}" >> ${SMSFileName}
                           fi;;
               "FAIL" )    if [ "${StatusProcess}" = "FALSE" ]
                           then
                               echo "${SMSMobNumline}|E033|FAIL : Process = ${PROCESS_NAME}, ${ProcDesc}|${SenderName}" >> ${SMSFileName}
                           fi;;
               "ALL" )     if [ "${StatusProcess}" = "TRUE" ]
                           then
                               echo "${SMSMobNumline}|E033|SUCCESS : Process = ${PROCESS_NAME}, ${ProcDesc}|${SenderName}" >> ${SMSFileName}
                           else
                               echo "${SMSMobNumline}|E033|FAIL : Process = ${PROCESS_NAME}, ${ProcDesc}|${SenderName}" >> ${SMSFileName}
                           fi;;
               esac
            done
          fi
  else
          iecho "WRN: Not list SMS in Configuration (${ConfigPath}/Edw_Audit.cfg)." | tee -a ${LOGFILE}
  fi

  if ! [ "${SMSMobNum}" ]; then
      iecho "WRN: Not Found Mobile Number to send SMS." | tee -a ${LOGFILE}
  else
      cp ${SMSFileName} ${PathSMSGateway}
      iecho "INF: Sent SMS Successfully." | tee -a ${LOGFILE}
  fi
}

#********************************************************************************
# Function Name        : Func_SendMail
# Function Description : Func Send Mail.
# Parameter            : Yes
#********************************************************************************
Func_SendMail()
{

  PROCESS_NAME=${1}
  LOGFILE=${2}
  spoolfile=${3}
  StatusProcess=${4}

  ##Description parameter ##
  ##${PROCESS_NAME}|${ProcDesc}|${MailGroup}|${StatSent}|${SMSlist}|${AttachFlag}|${AttachFile}|${Bypass}
  AuditCfg=${ConfigPath}/Edw_Audit.cfg
  nPcess=`grep ^${PROCESS_NAME}\| ${AuditCfg} |wc -l`
  ProcDesc=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $2}'`
  ##Find group mail ##
  MailGroup_Title=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $3}'`
  MailGroup=`grep ^${MailGroup_Title} ${ConfigPath}/Group_User.cfg |awk -F'=' '{print $2}'`
  StatSent=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $4}'`
  AttachFlag=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $6}'`
  AttachChk=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $7}'`
  AttachChk=`echo ${AttachChk:-"NO"} | tr '[:lower:]' '[:upper:]'`
  Bypass=`grep ^${PROCESS_NAME} ${AuditCfg} |awk -F'|' '{print $8}'`
  Bypass=`echo ${Bypass:-"NO"} | tr '[:lower:]' '[:upper:]'`

  if [ ${AttachChk} = "YES" ] && [ $spoolfile ]
  then
    chkrecatt=`wc -l ${spoolfile}|awk '{print $1}'`
    if [ ${chkrecatt} -eq 0 ]
    then
      #iecho "WRN: Check Record Attach File ${spoolfile} is ${chkrecatt}"  | tee -a ${LOGFILE}
      #StatSent="NotSend"
      AttachFlag="NO"
    fi
  fi

  if [ ${nPcess} -eq 0 ]; then
     iecho "ERR: Process name ${PROCESS_NAME} does not exist in ${AuditCfg}." | tee -a ${LOGFILE}
     exit 1
  fi

  if [ ${Bypass} = "YES" ]
  then
    ReturnCodeAbort=0
  else
    ReturnCodeAbort=1
  fi

  MailHedrcom="Complete on Process ${ProcDesc}"
  MailHedrfail="Incomplete on Process ${ProcDesc}"

  Prefixproc=`echo "${PROCESS_NAME}"|cut -d'_' -f1-2|awk '{print $1}'`
  if [ "${Prefixproc}" == "P_BM" ]
  then
      MailHedrcom="Warning! : BMAP Process completed with Unknown value"
  fi

  typeset Host=`hostname |cut -d. -f1`
  StatSent=`echo ${StatSent:-"ALL"} | tr '[:lower:]' '[:upper:]'`
  AttachFlag=`echo ${AttachFlag:-"NON"} | tr  '[:lower:]' '[:upper:]'`
  Passtepaudit=`echo ${Passtepaudit:-"NO"} | tr  '[:lower:]' '[:upper:]'`
  StatusProcess=`echo ${StatusProcess} | tr  '[:lower:]' '[:upper:]'`

  HedrFile=${TempPath}/Heardermailcom_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
  echo "From:" "${Host}"   > ${HedrFile}
  echo "To:" "${MailGroup}" >> ${HedrFile}
  echo "Cc:" ""   >> ${HedrFile}
  echo "Subject:" ${MailHedrcom} >> ${HedrFile}
  HedrFileerr=${TempPath}/Heardermailerr_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
  echo "From:" "${Host}"   > ${HedrFileerr}
  echo "To:" "${MailGroup}" >> ${HedrFileerr}
  echo "Cc:" ""   >> ${HedrFileerr}
  echo "Subject:" ${MailHedrfail} >> ${HedrFileerr}

  if [ "z${MailGroup}" != "z"  ]
  then
    case ${StatSent} in
     "SUCCESS" )  if [ "${StatusProcess}" = "TRUE" ]
                  then
                     if [  ${AttachFlag} = "YES" ];then
                        mutt -H ${HedrFile} -a ${spoolfile} < ${LOGFILE}
                      else
                        mutt -H ${HedrFile} < ${LOGFILE}
                     fi
                  fi         ;;
     "FAIL" )   if [ "${StatusProcess}" = "FALSE" ]
                then
                  if [  ${AttachFlag} = "YES" ];then
                     mutt -H ${HedrFileerr} -a ${spoolfile} < ${LOGFILE}
                  else
                     mutt -H ${HedrFileerr}  < ${LOGFILE}
                  fi
                fi         ;;
     "ALL" ) if [ "${StatusProcess}" = "TRUE" ]
             then
                if [  ${AttachFlag} = "YES" ];then
                  mutt -H ${HedrFile} -a ${spoolfile} < ${LOGFILE}
                else
                  mutt -H ${HedrFile} < ${LOGFILE}
                fi
             else
                if [  ${AttachFlag} = "YES" ];then
                  mutt -H ${HedrFileerr} -a ${spoolfile} < ${LOGFILE}
                else
                  mutt -H ${HedrFileerr}  < ${LOGFILE}
                fi
              fi     ;;
       * )  iecho "WRN: Don't Send Mail." >> ${LOGFILE} ;;
    esac
  fi
  rm -f ${HedrFile}
  rm -f ${HedrFileerr}
}

#********************************************************************************
# Function Name        : Func_SendMail_Audit
# Function Description : Simple email function currently used for audit jobs
# Parameter            : Yes
#********************************************************************************
Func_SendMail_Audit()
{

   index=1
   HTML_FLAG='N'
   while [ ${index} -le $# ]
   do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-pn"       ) eval "PROCESS_NAME=\${$index}"  ; let index=index+1 ;;
        "-subj"     ) eval "MSG_SUBJECT=\${$index}"   ; let index=index+1 ;;
        "-msgfile"  ) eval "MSG_FILE=\${$index}"      ; let index=index+1 ;;
        "-logfile"  ) eval "LOGFILE=\${$index}"       ; let index=index+1 ;;
        "-attlist"  ) eval "ATTLIST=\${$index}"     ; let index=index+1 ;;
        "-statsent" ) eval "STATSENT=\${$index}"      ; let index=index+1 ;;
        "-mailgrp"  ) eval "MAILGROUP=\${$index}"     ; let index=index+1 ;;
        "-html"     ) eval "HTML_FLAG='Y'"          ;;
      esac
   done
   
   if [ "z${MAILGROUP}" != "z"  ]
   then
      MAILGROUP=`grep ^${MAILGROUP} ${ConfigPath}/Group_User.cfg |awk -F'=' '{print $2}'`
      if [ "z${MAILGROUP}" != "z"  ]
      then
         (echo "to: ${MAILGROUP}"
          echo "subject: ${MSG_SUBJECT}"
          echo "mime-version: 1.0"
          echo "content-type: multipart/related; boundary=msg_boundary"
          echo
          echo "--msg_boundary"
          if [ "${HTML_FLAG}" == "Y" ]
          then
             echo "content-type: text/html"
          else
             echo "content-type: text/plain"
          fi
          echo
          cat "${MSG_FILE}"
          echo
      
          if [ ! -z "${ATTLIST}" ]
          then
             if [ -e "${ATTLIST}" ]
             then
                while read obj
                do
                   echo
                   echo "--msg_boundary"
                   echo "content-type: image/gif; name=`basename ${obj}`"
                   echo "content-transfer-encoding: base64"
                   echo
                   openssl base64 < ${obj}
                done < ${ATTLIST}
             fi
          fi) | sendmail -t -i
      fi
   fi
  
}

#********************************************************************************
# Function Name        : Func_Debug_Step
# Function Description : function for debug all step by G-ABle
# Parameter            : Yes
#********************************************************************************
Func_Debug_Step()
{
  Variable_NAME=${1}
  Variable_VALUE=${2}

  if [ ${DEBUG_STEP} -eq 1 ];then
    echo "Debug by G-Able : ${Variable_NAME} = [${Variable_VALUE}]"
    sleep 0.5
  fi

}