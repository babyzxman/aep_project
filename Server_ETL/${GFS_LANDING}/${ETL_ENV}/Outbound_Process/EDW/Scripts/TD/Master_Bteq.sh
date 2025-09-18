#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  : untility for connect to teradata by bteq.
# AUTHOR       : Wichean Supotchalermkhwan.
# CREATED DATE : 2007-xx-xx
# USAGE        : Master_Bteq.sh [database] [Execute Mode] [Command Line] [Script] [Run file path] [Import file path] [Export file path] [Log file path]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# Wichean Supotchalermkhwan : First creation
# 2007-11-20 : Soonthorn V. - Add Parameter User and Password.
# 2010-08-31 : Soonthorn V. - Add function set session for user. (USER_BTQSESSIONS)
# 2011-08-08 : Naruebet H. - Add function CheckExeType.
# 2011-11-16 : Naruebet H. - Add function AddExplainQuery.
#                            Add Parameter ep <Explainable Query Before Execute>
# 2011-11-24 : Naruebet H. - Modify function CheckExeType while loop for ignor read comment line
# 2011-11-xx : Soonthorn V. - Add function load data using bteq. 
# 2012-01-19 : Soonthorn V. - Add Query Band.      
# 2012-10-13 : Soonthorn V. - Add diagnostic for fix error TD 14.
# 2014-05-07 : Kanjana J  - Modify Function Func_Bteq() Modify set width from 500 to 1000;
# 2014-11-19 : Korawit P  - Remove \n from echo command to support execution on Linux system
# 2015-02-11 : SumetS.  - Change "rm -rf" to "rm -f" and check input parameter isn't '/'
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TblName=""
ExecMode=""
Cmdline=""
Script=""
RunFile=""
ImportFile=""
ExportFile=""
LogFileName=""
ErrFilePath=""
SqlCmd=""
SGenOutput=""
EGenOutput=""
Delimiter=""
HeaderCondition="N"
ExplainableQuery="N"

#VSQL_PATH="/opt/vertica/bin/vsql -U aepuser -k vertica -K rs-aep-edw-201 -h rs-aep-edw-201"
#VSQL_PATH="vsql"

# Split connect bewteen AEP or VC
# by G-Able
# Suebsakul.A
iecho "INFO: Check Variable DB : ${DB}"
if [ "${DB}" = "EDMVDB" ]; then
  VSQL_PATH_AEP="/opt/vertica/bin/vsql -U aepuser -k vertica -K rs-aep-edw-201 -h rs-aep-edw-201"	
  VSQL_PATH="${VSQL_PATH_VC}"
else
  VSQL_PATH_AEP="/opt/vertica/bin/vsql -U aepuser -k vertica -K rs-aep-edw-201 -h rs-aep-edw-201"	
  VSQL_PATH="${VSQL_PATH_AEP}"
fi


Usage()
{
  echo "usage: ${PROGNAME} -db [database] -md [Mode] -cm [Command] -rf [Run File] -ef [Export File] -if [Import File] -lf [Log File] -ur [User Name] -pw [Password] -wd [Work Load Config] -dm [delimiter] -hd [Header Flag] -ep [Explainable Query]"
  echo "option:"
  echo "   -db : database"
  echo "   -md : Run Mode (runfile or command)"
  echo "   -cm : SQL Command"
  echo "   -rf : Run File"
  echo "   -ef : Export File Name"
  echo "   -if : Import File Name"
  echo "   -lf : Log File Name"
  echo "   -ur : TD User Name"
  echo "   -pw : TD Password"
  echo "   -wd : Work load Configuration Name"
  echo "   -dm : delimiter default '|' (optional)."
  echo "   -hd : First Line is Header (Y/N-default) (optional)."
  echo "   -ep : Explainable Query Before Execute (Y/N-default) (optional)."
  echo " NOTE: arguments to ${PROGNAME} are order independent."
}

################# Execute BTEQ #################
Func_Bteq_MySQL_command()
{

  # G-Able Debug
  # Start
  Func_Debug_Step "Function" "Func_Bteq_MySQL_command"
  Func_Debug_Step "\${STGVWDB}" "${STGVWDB}"
  Func_Debug_Step "\${SqlCmd}" "${SqlCmd}"
  Func_Debug_Step "\${LogFileName}" "${LogFileName}"
  Func_Debug_Step "\${ExportFile}" "${ExportFile}"
  # End


  # if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -eq 2 ]; then
  #   SqlCmd=$(echo "${SqlCmd}" | sed 's/_A_[a-zA-Z]*_A\./\./g')
  # fi

  #Replace label of Query
  SqlCmd_LABEL=$(echo "${SqlCmd}" | sed -e 's/select /SELECT \/*\+label(outbound_script)*\/ /ig' -e 's/select$/SELECT \/*\+label(outbound_script)*\//ig')

  RETURN_CODE=$?

  if [ ${RETURN_CODE} -eq 0 ]
  then
    SqlCmd=${SqlCmd_LABEL}
  fi


  # This setting prevents errors in a pipeline from being masked
  set -o pipefail

  echo "command SQLcmd : ${Cmdline}" >>${LogFileName}
  # mysql -u ${MYSQL_USER} -p${MYSQL_PASSWORD} -D ${MYSQL_DATABASE} -N -e "${Cmdline}" >${ExportFile} 2>>${LogFileName}

  if [ ! -z "${DB}" ] && [ "${ExecMode}" == "command" ]; then

    if [ ! -z ${ExportFile} ]; then
      #echo "Vertica....."
      $VSQL_PATH -Atqa -o ${ExportFile} << EOF > ${LogFileName} 2>&1
      \set ON_ERROR_STOP ON
      \pset fieldsep ' '
      ${Cmdline}
      \q  
EOF

    else
      # Support .IF ACTIVITYCOUNT of Teradata
      $VSQL_PATH -Atqa -o ${tmpoutFile} << EOF > ${LogFileName} 2>&1
      \set ON_ERROR_STOP ON
      ${SqlCmd}
      \q  
EOF
    # End

    fi


  elif [ -z ${ExportFile} ]; then
  	mysql -u ${MYSQL_USER} -p${MYSQL_PASSWORD} -D ${MYSQL_DATABASE} -N -e "${Cmdline}"                2>>${LogFileName}
  else
  	mysql -u ${MYSQL_USER} -p${MYSQL_PASSWORD} -D ${MYSQL_DATABASE} -N -e "${Cmdline}" >${ExportFile} 2>>${LogFileName}
  fi


  RETURN_CODE=$?

  # remove prevents errors in a pipeline from being masked
  set +o pipefail

  Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"

  if [ -f ${LogFileName} -a ${RETURN_CODE} -ne 0 ];then
    cat ${LogFileName}
  fi 

  if [ ${ExecMode} = runfile ]; then
      rm -f ${SedFile}
      rm -f ${TmpExplainSqlScripts}
  fi

  Func_Debug_Step "ExportFile" "${ExportFile}"


  # G-Able Customize mode .IF ACTIVITYCOUNT of Teradata
  # 2020-01-14
  if [[ ${SqlCmd} =~ ".IF ACTIVITYCOUNT" ]] && [ ${RETURN_CODE} -eq 0 ]; then

    msg_filter=""
    iecho "INF: Mode check .IF ACTIVITYCOUNT"

    # Get number of record from file
    if [ -f ${tmpoutFile} -a ${RETURN_CODE} -eq 0 ];then
      ACTIVITYCOUNT=$(wc -l ${tmpoutFile} | awk '{print $1}')
    else
      ACTIVITYCOUNT=0
    fi
    rm -f ${tmpoutFile}

    if [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT > 1 THEN .remark 'Failure 9999" ]];then    
      #Support message .IF ACTIVITYCOUNT = 0 THEN .remark 'Failure 9999 : .. .QUIT 8
      msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
      iecho "INF: ${msg_filter}"
      if [ $ACTIVITYCOUNT -gt 1 ];then
        iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
        RETURN_CODE=8
      else
        iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      fi

    elif [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT <> 0 THEN .QUIT 8" ]];then
      #Support message .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
      msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
      iecho "INF: ${msg_filter}"
      if [ $ACTIVITYCOUNT -ne 0 ];then
        iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
        RETURN_CODE=8
      else
        iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      fi
      
    elif [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT = 0 THEN .QUIT 8" ]];then
      #Support message .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
      msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
      iecho "INF: ${msg_filter}"
      if [ $ACTIVITYCOUNT -eq 0 ];then
        iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
        RETURN_CODE=8
      else
        iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      fi
    fi
  fi  

  #if [ ${RETURN_CODE} -ne 0 ] && [ ${LogFileName} ]; then
  if [ ${LogFileName} ]; then
    Func_Grep_Error_From_Log_File ${LogFileName}
  fi

  # G-Able Debug
  # Start
  Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
  # End

  return ${RETURN_CODE}
}

# rename Func_Bteq -> Func_Bteq_MySQL_runfile
Func_Bteq_MySQL_runfile()
{

# G-Able Debug
# Start
Func_Debug_Step "Function" "Func_Bteq_MySQL_runfile"
Func_Debug_Step "\${STGVWDB}" "${STGVWDB}"
Func_Debug_Step "\${SqlCmd}" "${SqlCmd}"
Func_Debug_Step "\${LogFileName}" "${LogFileName}"
Func_Debug_Step "\${ExportFile}" "${ExportFile}"
# End

# bteq << EOFL >> ${LogFileName} 2>&1
# .set width 1000;
# .set sessions ${USER_BTQSESSIONS:-${BTQSESSIONS}};
# .logon ${TPID}/${TDUSER},${TDPWD};


# SET QUERY_BAND='JobID=''${PROCESS_NAME:-N/A}'';JobSeq=${PROCESS_ID:-0};Businessdate=''${BUSINESSDATE:-N/A}'';' FOR SESSION;

# database ${STGVWDB};

# ${SqlCmd}
# .logoff
# .exit
# EOFL

#Split sql statement '.export file='  to new variable

 if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -gt 0 ]; then
    #Verify Query
    echo "${SqlCmd}" > ${TempPath}/Verify_Query.sql  
    ls -l ${TempPath}/Verify_Query.sql
    python3 /gfs_landing1/dtac/Outbound_Process/UTIL/FWK/util_verify_sql.py -f "Verify_Query.sql" -oldDB "${DB}"
    sleep 5
  fi

#Replace flag schema
# Add by G-Able
# 2020-10-15
# investigate find area of table
# where's tier? (tier1, tier2, tier3)
if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -eq 2 ]; then
  SqlCmd=$(echo "${SqlCmd}" | sed 's/_A_[a-zA-Z]*_A\./\./g')
fi

SqlCmd_LABEL=$(echo "${SqlCmd}" | sed -e 's/select /SELECT \/*\+label(outbound_script)*\/ /ig' -e 's/select$/SELECT \/*\+label(outbound_script)*\//ig')

RETURN_CODE=$?

if [ ${RETURN_CODE} -eq 0 ]
then
  SqlCmd=${SqlCmd_LABEL}
fi

# $VSQL_PATH -Atqa -o ${tmpoutFile} << EOF > ${LogFileName} 2>&1
# \set ON_ERROR_STOP ON
# ${SqlCmd}
# \q  
# EOF

mysql -u ${MYSQL_USER} -p${MYSQL_PASSWORD} -D ${MYSQL_DATABASE} -N <${TmpExplainSqlScripts}


RETURN_CODE=$?

Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"

if [ -f ${LogFileName} -a ${RETURN_CODE} -ne 0 ];then
  cat ${LogFileName}
fi 

if [ ${ExecMode} = runfile ]; then
    rm -f ${SedFile}
    rm -f ${TmpExplainSqlScripts}
fi

# G-Able Debug
# Start
Func_Debug_Step "ExportFile" "${ExportFile}"
# ls -l ${ExportFile}
# if ! [ -z ${ExportFile} ]; then
#   cat ${ExportFile}
# fi

# G-Able Customize mode .IF ACTIVITYCOUNT of Teradata
# 2020-01-14
if [[ ${SqlCmd} =~ ".IF ACTIVITYCOUNT" ]] && [ ${RETURN_CODE} -eq 0 ]; then

  msg_filter=""
  iecho "INF: Mode check .IF ACTIVITYCOUNT"

  # Get number of record from file
  if [ -f ${tmpoutFile} -a ${RETURN_CODE} -eq 0 ];then
    ACTIVITYCOUNT=$(wc -l ${tmpoutFile} | awk '{print $1}')
  else
    ACTIVITYCOUNT=0
  fi
  rm -f ${tmpoutFile}

  if [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT > 1 THEN .remark 'Failure 9999" ]];then    
    #Support message .IF ACTIVITYCOUNT = 0 THEN .remark 'Failure 9999 : .. .QUIT 8
    msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
    iecho "INF: ${msg_filter}"
    if [ $ACTIVITYCOUNT -gt 1 ];then
      iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      RETURN_CODE=8
    else
      iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
    fi

  elif [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT <> 0 THEN .QUIT 8" ]];then
    #Support message .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
    msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
    iecho "INF: ${msg_filter}"
    if [ $ACTIVITYCOUNT -ne 0 ];then
      iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      RETURN_CODE=8
    else
      iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
    fi
    
  elif [[ "${SqlCmd}" =~ ".IF ACTIVITYCOUNT = 0 THEN .QUIT 8" ]];then
    #Support message .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
    msg_filter=$(echo "${SqlCmd}" | grep '.IF ACTIVITYCOUNT')
    iecho "INF: ${msg_filter}"
    if [ $ACTIVITYCOUNT -eq 0 ];then
      iecho "ERR: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
      RETURN_CODE=8
    else
      iecho "INF: Result ACTIVITYCOUNT = $ACTIVITYCOUNT"
    fi
  fi
fi


Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
# End

#if [ ${RETURN_CODE} -ne 0 ] && [ ${LogFileName} ]; then
if [ ${LogFileName} ]; then
  Func_Grep_Error_From_Log_File ${LogFileName}
fi

# G-Able Debug
# Start
Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
# End

return ${RETURN_CODE}
#[ $RETURN_CODE -eq 0 ] && rm -f ${SedFile}.tmp
}

# #######################################################################################
# User selects the type of query or input parameter.
# if:
# Input Command Param is "exec ${CTLMCDB}.CTLFW_CHK_LOADTRANSFORMCOMPL('${PROCESS_NAME}');
# Then select CTLFWUSER.
# Input Command Param is -db ${DB} -tb ${Table_Name} -md command -cm "DELETE FROM ${STGVWDB}.${Table_Name} ALL;" -lf "${MloadLogPath}/Load_Staging_${Table_Name}_020.log"
# Then select EDWT1
# Example:
# CheckExeType <all input parameter of this scripts>
# --------------------------------------------
# Authen by Naruebet Hanrak 2011-08-08
# =======================================================================================
CheckExeType()
{
# set -x
  AllPam="$@"

  if [ -f ${TDENV}/EDW/CONF/TD/WorkLoad${WKLDName}.cfg ]
  then
    WKLDCONF=${TDENV}/EDW/CONF/TD/WorkLoad${WKLDName}.cfg
  else
    echo "Warning: (${TDENV}/EDW/CONF/TD/WorkLoad${WKLDName}.cfg) Work Load Config doesn't exist."
    WKLDCONF=${TDENV}/EDW/CONF/TD/WorkLoad.cfg
  fi

  TmpConf="${TempPath}/MstBtq_TempCong.`date +%Y%m%d%H%M%S`.$$.$RANDOM"
  cat ${WKLDCONF} | sed '/^#/d' > ${TmpConf}

#  i=1   # not read first line.
  while read obj
  do
#    if [ ${i} -gt 1 ]
#    then
      ExeTyp=$(echo ${obj} | awk -F',' '{print $1}')
      Elmnt=$(echo ${obj} | awk -F',' '{print $2}')

      if [ "$(echo ${AllPam} | grep -i ${ExeTyp})" != "" ]
      then
#       echo "Execute Type is ${ExeTyp} from ${AllPam} grep ${ExeTyp}" >> ${TDENV}/EDW/Scripts/NBT/LOG/${ExeTyp}_${DB}_$(basename ${LogFileName})
        eval "TDUSER=\${${Elmnt}USER:-${TDUSER}}"
        eval "TDPWD=\${${Elmnt}PWD:-${TDPWD}}"
        break
      fi
#    fi
#    i=$(expr ${i} + 1)
  done < ${TmpConf}
  rm -f ${TmpConf}
}

# #######################################################################################
# Add Explain part of Query Create Insert and Update Query before Execute.
# Example:
# AddExplainQuery <Input file>
# --------------------------------------------
# Authen by Naruebet Hanrak 2011-11-16
# =======================================================================================
AddExplainQuery()
{
  Inputfile=$1
  TmpSqlScripts="${TempPath}/MstBtq_TempSqlScripts.`date +%Y%m%d%H%M%S`.$$.$RANDOM"
  rm -f ${TmpExplainSqlScripts}
  rm -f ${TmpSqlScripts}

  # Add Header Scripts
# sed -n -e '/^\/\*/,/\*\//p' -e '/^ *--/p' ${Inputfile} >> ${TmpExplainSqlScripts}
# awk 'NR<='$(head -300 ${Inputfile} | grep -n '^$' | head -1 | awk -F':' '{print $1}') ${Inputfile} >> ${TmpExplainSqlScripts}
  # Add command get Recommeded statistic from TD
  echo "diagnostic helpstats on for session;" >> ${TmpExplainSqlScripts}
  # Remove all comment on scripts
# sed -e '/^\/\*/,/\*\//d' -e '/^ *--/d' ${Inputfile} >> ${TmpSqlScripts}
# cat ${Inputfile} | sed 's/\/\*.*\*\///g' | sed '/^\/\*/,/ *\*\//d' | sed -e '/^ *--/d' | sed 's/--.*$//g' >> ${TmpSqlScripts}
# cat ${Inputfile} | sed 's/\/\*.*\*\///g' | sed '/^\/\*/,/ *\*\//d' | sed -e '/^ *--/d' | sed 's/\;--/\; --/g' | sed "s/[^'-]--.*//g" >> ${TmpSqlScripts}
  cat ${Inputfile} | sed 's/\/\*.*\*\///g' | sed '/^\/\*/,/ *\*\//d' | sed -e '/^ *--/d' | sed 's/\;--/\; --/g' | sed "s/\([^'-]\)--.*/\1/g" >> ${TmpSqlScripts}
# cat ${Inputfile} >> ${TmpSqlScripts}

  # Find line number (require command) for explain
# set -A ArryLnNm $(echo $(egrep -in "^ *create|^ *insert|^ *update" ${TmpSqlScripts} | awk -F':' '{print $1}')
  set -A ArryLnNm $(egrep -in "^ *create.*table|^ *insert .*|^ *update .*" ${TmpSqlScripts} | awk -F':' '{print $1}')

  LnStrt=1
  i=0
  LstLn=$(wc -l ${TmpSqlScripts} | awk '{print $1+1}')

  for LineNumb in "${ArryLnNm[@]}"
  do
    # cut from non require command to before require command  to temp
    nawk 'NR>='${LnStrt}'&&NR<'${LineNumb} ${TmpSqlScripts} >> ${TmpExplainSqlScripts}

    # cut require command  to temp
    NextLn=$(nawk 'NR>='${LineNumb}'&&NR<'${ArryLnNm[$(expr ${i} + 1)]:-${LstLn}} ${TmpSqlScripts} | sed -n -e '/^ *[Cc][Rr][Ee][Aa][Tt][Ee].*[Tt][Aa][Bb][Ll][Ee]/,/;.*$/p' -e '/^ *[Ii][Nn][Ss][Ee][Rr][Tt] .*/,/;.*$/p' -e '/^ *[Uu][Pp][Dd][Aa][Tt][Ee] .*/,/;.*$/p'| wc -l | awk '{ if($1>1) { print $1-1} else {print 1 }}')
#echo "${LineNumb}, : ${ArryLnNm[$(expr ${i} + 1)]} , ${NextLn} , Last: ${LstLn}"
    NextLn=$(expr ${LineNumb} + ${NextLn})
    echo "EXPLAIN" >> ${TmpExplainSqlScripts}
  # echo "" >> ${TmpExplainSqlScripts}
    nawk 'NR>='${LineNumb}'&&NR<='${NextLn} ${TmpSqlScripts} >> ${TmpExplainSqlScripts}
    echo "" >> ${TmpExplainSqlScripts}
    nawk 'NR>='${LineNumb}'&&NR<='${NextLn} ${TmpSqlScripts} >> ${TmpExplainSqlScripts}
    LnStrt=$(expr ${NextLn} + 1)
    i=$(expr ${i} + 1)
  done

  # Cut last command to temp
  nawk 'NR>='${LnStrt} ${TmpSqlScripts} >> ${TmpExplainSqlScripts}
  rm -f ${TmpSqlScripts}
}

#TblName=`echo ${TblName} | tr '[:lower:]' '[:upper:]'`

############################## Main Program ################################

if [ $# -gt 0 ] ; then
  index=1
  while [ ${index} -le $# ]
  do
    eval "CMD=\${$index}"
    let index=index+1
    case ${CMD} in
      "-db" ) eval "DB=\${$index}"             ; let index=index+1 ;;
      "-tb" ) eval "TblName=\${$index}"        ; let index=index+1 ;;
      "-md" ) eval "ExecMode=\${$index}"       ; let index=index+1 ;;
      "-cm" ) eval "Cmdline=\${$index}"        ; let index=index+1 ;;
      "-rf" ) eval "RunFile=\${$index}"        ; let index=index+1 ;;
      "-if" ) eval "ImportFile=\${$index}"     ; let index=index+1 ;;
      "-ef" ) eval "ExportFile=\${$index}"     ; let index=index+1 ;;
      "-lf" ) eval "LogFileName=\${$index}"    ; let index=index+1 ;;
      "-ur" ) eval "TDUSER=\${$index}"         ; let index=index+1 ;;
      "-pw" ) eval "TDPWD=\${$index}"          ; let index=index+1 ;;
      "-wd" ) eval "WKLDName=\${$index}"       ; let index=index+1 ;;
      "-dm" ) eval "Delimiter=\${$index}"        ; let index=index+1 ;;
      "-hd" ) eval "HeaderCondition=\${$index}"  ; let index=index+1 ;;
      "-ep" ) eval "ExplainableQuery=\${$index}"  ; let index=index+1 ;;
    esac
  done
else
  Usage
  Func_ErrorExit 1029
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

# Split connect bewteen AEP or VC
# by G-Able
# Suebsakul.A
iecho "INFO: Check Variable DB : ${DB}"
if [ "${DB}" = "edmvdb" ]; then
  VSQL_PATH="${VSQL_PATH_VC}"
else
  VSQL_PATH="${VSQL_PATH_AEP}"
fi

#### check: if input parameter containing -ur xxx paramenter ignor CheckExeType function ###
if [ "$(echo $@ | grep -i '\-ur[ ][ ]*[a-z]')" == "" ]
then
  CheckExeType $@
#else
# echo "Fix user Name ${TDUSER} ${TDPWD}"
fi

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# G-Able Debug
# Start
Func_Debug_Step "DB" "${DB}"
Func_Debug_Step "STGVWDB" "${STGVWDB}"
# End

if ! [ ${STGVWDB} ]; then
  echo "ERR: Not found database name (${DB})."
  return 9
fi

##### Check Parameter #####
if ! [ ${ExecMode} ]; then
  iecho "ERR: Exexute mode is missing."
  exit 1
else
  case ${ExecMode} in
    runfile|command|mysql_command ) ;;
    * ) iecho "ERR: Exexute mode must be runfile or command."
        exit 1 ;;
  esac
fi

if [ ${Delimiter} ]; then
  Delimiter="'${Delimiter}'"
fi

if [ ${HeaderCondition} = "Y" ]; then
  START_CONDITION=", skip = 1"
else
  START_CONDITION=""
fi

tmpoutFile="${TempPath}/TempOutFile.`date +%Y%m%d%H%M%S`.$$.$RANDOM"

# Case export file
if [[ ${ExportFile} != "" ]];then
   if [ ${ExportFile} == "/" ] || [ $(echo "${ExportFile}"|grep '//'|wc -l | awk '{print $1}') -eq 1 ];then
      iecho "ERR: You can't delete file: ${ExportFile}."
      exit 1
   else 
      rm -f ${ExportFile}

      # export of teradata
      # SGenOutput=".export file=${ExportFile};"
      # EGenOutput=".export reset;"

      
      if [ ${ExecMode} = runfile ]; then
        # export of vertica
        SGenOutput="\o ${ExportFile}"
        EGenOutput="\o"
      elif [ ${ExecMode} = command ]; then
        # export of MySQL
        SGenOutput=""
        EGenOutput=""
      fi

   fi
fi

# Case import file
if [[ ${ImportFile} != "" ]];then
  SGenOutput=".import vartext ${Delimiter} file = ${ImportFile} ${START_CONDITION};
              .quiet on
              .repeat *"
  EGenOutput=""
fi

if [ ${ExecMode} = runfile ]; then
  ### Run File Mode ###

  # G-Able Debug
  # Start
  Func_Debug_Step "ExecMode" "${ExecMode}"
  Func_Debug_Step "RunFile" "${RunFile}"
  # End

  if [[ ${RunFile} != "" ]]; then
    Func_Check_File_Exists "${RunFile}"
    if [ ${RETURN_CODE} -ne 0 ]; then
      return ${RETURN_CODE}
    else
      SedFile="${TempPath}/TempFile.`date +%Y%m%d%H%M%S`.$$.$RANDOM"
      TmpExplainSqlScripts="${TempPath}/MstBtq_TempExplainCmdFile.`date +%Y%m%d%H%M%S`.$$.$RANDOM"
#      Func_Sed_SQL_Variable "${RunFile}"
      Func_xcat ${RunFile} > ${SedFile}
      if [ "${ExplainableQuery}" == "Y" ]
      then
            AddExplainQuery ${SedFile}
      else
           cat ${SedFile} > ${TmpExplainSqlScripts}
      fi
    #EDIT BY G-ABLE TEAM Vertica not support .run Change .run to \i 
    #   SqlCmd=`echo "${SGenOutput} 
	  
    #   .run file = ${TmpExplainSqlScripts}; 
	  
    #   ${EGenOutput} 
	  # "`

    SqlCmd=`echo "${SGenOutput} 
      \pset fieldsep '|'
      \pset format unaligned      
      \i ${TmpExplainSqlScripts}; 

      ${EGenOutput} 
	  "`

      # CR Migrate control table to MySQL
      # 2022-03-20 Suebsakul.A
      # Func_Bteq

      Func_Bteq_MySQL_runfile
    fi
  else
    iecho "ERR: Runfile mode require run file parameter."
    RETURN_CODE=9
  fi
elif [ ${ExecMode} = command ] || [ ${ExecMode} = mysql_command ]; then
    
  # G-Able Debug
  # Start
  Func_Debug_Step "ExecMode" "${ExecMode}"
  Func_Debug_Step "Cmdline"  "${Cmdline}"

  ### Command Mode ###
  if [[ ${Cmdline} != "" ]]; then



    # # Change exec to Vertica
    # if [[ "${Cmdline}" =~ ^"exec DTDVTL.CTLFW_Log_Error("* ]];
    # then

    #   old_Cmdline=${Cmdline}
    #   new_Cmdline=$(echo ${Cmdline}     | sed -e 's/^exec [A-Za-z_]*\.[A-Za-z_]*//' | sed 's/(DATE.*,.*FORMAT.*.YYYYMMDD.)//')
    #   new_Cmdline=$(echo ${new_Cmdline} | sed -e 's/date/CURRENT_DATE/' -e 's/time/CURRENT_TIME/' -e 's/session/current_session()/' )
    #   insert_values=$(echo ${new_Cmdline} | sed -e 's/,,/,0,/' -e 's/,);$/,0);/')
      

    #   Func_Debug_Step "old_Cmdline" "${old_Cmdline}"
    #   Func_Debug_Step "new_Cmdline" "${insert_values}"
    #   # exit 1

    #   Cmdline="
    #             INSERT INTO DTDVTL.CTLFW_ERROR_LOG
    #                 ( BUSINESSDATE   ,
    #                     RUNDATE      ,
    #                     RUNTIME      ,
    #                     TXF_PROC_NAME,
    #                     TXF_BATCHID  ,
    #                     TD_SESSION_ID,
    #                     TRG_DBNAME   ,
    #                     TXF_STEP_NAME,
    #                     ERROR_CODE   ,
    #                     TRANSFORMTYPE
    #                 ) VALUES ${insert_values}
                 
    #             COMMIT;"


    # elif [[ "${Cmdline}" =~ ^"SELECT "* ]];
    # then

    #   Cmdline=${Cmdline}

    # else
    #   echo "Error Unknow command"

    #   # Cmdline="select s.schema_name, s.schema_name, s.schema_name, s.schema_name 
    #   #         from v_catalog.schemata s 
    #   #         where not s.is_system_schema and s.schema_name like 'D%'
    #   #         order by 1 limit 1;"      

    #   exit 1
    # fi


    # End

    SqlCmd=`echo "
    ${SGenOutput} 
	
    ${Cmdline} 
	
    ${EGenOutput} 
	"`

    # CR Migrate control table to MySQL
    # 2022-03-20 Suebsakul.A
    # Func_Bteq

    Func_Bteq_MySQL_command

  else
    iecho "ERR: Command mode require SQL command parameter."
    RETURN_CODE=9
  fi
fi
