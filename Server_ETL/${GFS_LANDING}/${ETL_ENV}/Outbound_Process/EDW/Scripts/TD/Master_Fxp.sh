#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       : Soonthorn V.
# CREATED DATE :
# USAGE        : Master_Fxp.sh -db [database] -md [Mode] -cm [Command] -rf [Run File] -ef [Export File] -lf [Log File]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2012-02-13 : SumetS. - Add Parameter User and Password
#                      - Add workload management step by get information from WorkLoad.cfg
#
# 2017-02-06 : Thanapol P. - Modify script for complatible 2 platforms both solaris (Sunos) and linux readhat.
#                          - define "/dev/null" to LogFileName.
#                          - define dlmtvchar if run on linux platform it call dlmtvchar version linux.
#                          - change command from echo to printf and remove "\n".
# 2025-02-06 : Suebsakul A.- Add condition connect vertica between AEP and VC
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc



# Support connect vertica mutiple end-point
# VSQL_PATH="vsql"
VSQL_PATH="N/A"
#VSQL_PATH_AEP="vsql -h rs-aep-edw-201"
#VSQL_PATH_VC="vsql -h rs-aep-edw-202"
VSQL_PATH_AEP="/opt/vertica/bin/vsql -U aepuser -k vertica -K rs-aep-edw-201 -h rs-aep-edw-201"
VSQL_PATH_VC="/opt/vertica/bin/vsql -U aepuser -k vertica -K rs-aep-edw-201 -h rs-aep-edw-202"


ExecMode=""
Cmdline=""
RunFile=""
ExportFile=""
LogFileName="/dev/null"
SGenOutput=""
EGenOutput=""

Usage()
{
  echo "usage: ${PROGNAME} -tb [table] -db [database] -md [Mode] -cm [Command] -rf [Run File] -ef [Export File] -lf [Log File]"
  echo "require:"
  echo "   -db : database"
  echo "   -tb : table"
  echo "   -md : Run Mode (runfile or command)"
  echo "   -ef : Export File Name"
  echo "option:"
  echo "   -cm : SQL Command"
  echo "   -rf : Run File"
  echo "   -lf : Log File Name"
  echo " NOTE: arguments to ${PROGNAME} are order independent."
}

################# Execute Check Jvm #################
Func_Check_Jvm(){

    LOOP_Check=0
    LOOP_Sleep=60

    while [ $LOOP_Check -lt 10 ]
    do

        #remove new line
        cmdSql=$(echo "${SQL_MONITOR_JVM_POOL}" | sed -z 's/\n/ /g')
        # SQL_CHECK_JVM=`$VSQL_PATH -At -c "select count(*) from V_MONITOR.sessions WHERE external_memory_kb > 0"`
        SQL_CHECK_JVM=`$VSQL_PATH -At -c "${cmdSql}"`
        CURRENT_POOL=$(echo ${SQL_CHECK_JVM} | awk -F'|' '{print $2}')
        Flag_Verify=$(echo ${SQL_CHECK_JVM} | awk -F'|' '{print $3}')

        # Allow only flag = 't'
        if [ ${Flag_Verify} == 'f' ]
        then
            iecho "Warning: Don't Run Script Because Number Package JVM ${CURRENT_POOL} GB Over limit."
            let LOOP_Check=LOOP_Check+1
            sleep ${LOOP_Sleep}
        else
            return 0
        fi
    done

    # Over retry loop
    return 9
}

################# Execute Fxp #################
Func_Fxp()
{

# fexp -c ascii << EOFL >> ${LogFileName} 2>&1
# .logtable ${UTLDB}.LG_${TblName};
# .logon ${TPID}/${TDUSER},${TDPWD};

# SET QUERY_BAND='JobID=''${PROCESS_NAME:-N/A}'';JobSeq=${PROCESS_ID:-0};Businessdate=''${BUSINESSDATE:-N/A}'';' FOR SESSION;

# database ${STGVWDB};

# .begin export sessions ${MAXFEXPSESSIONS} ${MINFEXPSESSION};

# ${SqlCmd}

# .logoff;
# EOFL

# Debug by G-Able
Func_Debug_Step "STGVWDB" "${STGVWDB}"
Func_Debug_Step "UTLDB"   "${UTLDB}"
Func_Debug_Step "TblName" "${TblName}"
Func_Debug_Step "SqlCmd"  "${SqlCmd}"
Func_Debug_Step "RunFile" "${RunFile}"
Func_Debug_Step "ExportFile" "${ExportFile}"
Func_Debug_Step "TempPath" "${TempPath}"


# Split connect bewteen AEP or VC
# by G-Able
# Suebsakul.A
iecho "INFO: Check Variable DB : ${DB}"
if [ "${DB}" = "EDMVDB" ]; then
  VSQL_PATH="${VSQL_PATH_VC}"
else
  VSQL_PATH="${VSQL_PATH_AEP}"
fi

# G-Able
# Migration export
if [ ! -z ${SedFile} ];
then
  File_SQL=${SedFile}

  if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -gt 0 ]; then
    #Verify Query
    cp ${File_SQL} ${TempPath}/Verify_Query.sql
    ls -l ${TempPath}/Verify_Query.sql
    python3 /gfs_landing1/dtac/Outbound_Process/UTIL/FWK/util_verify_sql.py -f "Verify_Query.sql" -oldDB "${DB}"
    sleep 5
  fi

  #Replace flag schema
  # Add by G-Able
  # 2020-10-15
  # investigate find area of table
  # where's tier? (tier1, tier2, tier2)
  if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -eq 2 ]; then
    sed 's/_A_[a-zA-Z]*_A\./\./g' < ${File_SQL} > ${File_SQL}_TTT
    mv ${File_SQL}_TTT ${File_SQL}
  fi

  # Replace label to SQL Statement
  # sed -e 's/select /SELECT \/*\+label(outbound_script)*\/ /ig' -e 's/select\t/SELECT\t \/*\+label(outbound_script)*\/ /ig' -e 's/select$/SELECT \/*\+label(outbound_script)*\//ig' < ${File_SQL} > ${File_SQL}_LABEL
  # change label to table name
  sed -e 's/select /SELECT \/*\+label(outbound_script_'${TblName}')*\/ /ig' -e 's/select\t/SELECT\t \/*\+label(outbound_script_'${TblName}')*\/ /ig' -e 's/select$/SELECT \/*\+label(outbound_script_'${TblName}')*\//ig' < ${File_SQL} > ${File_SQL}_LABEL



  RETURN_CODE=$?

  if [ ${RETURN_CODE} -eq 0 ]
  then
    mv ${File_SQL}_LABEL ${File_SQL}
  fi

  Check_Privacy=`grep -i "DTPVTB.SECUREACCESS" ${File_SQL} | wc -l`

  if [ $Check_Privacy -gt 0 ]
  then
      Func_Check_Jvm
  fi

  RETURN_CODE=$?

  if [ $RETURN_CODE -gt 0 ]
  then
      iecho "ERR: Don't Run Script Because Number Package JVM Over limit."
      return 9
  fi

  #$VSQL_PATH << EOF >> ${LogFileName} 2>&1
  $VSQL_PATH --echo-queries << EOF >> ${LogFileName} 2>&1

\set ON_ERROR_STOP ON
\a
\t
\pset fieldsep '|'

SELECT RELEASE_JVM_MEMORY();
\o ${ExportFile}
\i ${File_SQL}
\o

\q
EOF

else
# if [ ! -z ${SedFile} ];

  File_SQL=${Cmdline}

  if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -gt 0 ]; then
    #Verify Query
    echo "${File_SQL}" > ${TempPath}/Verify_Query.sql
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
    File_SQL=$(echo "${File_SQL}" | sed 's/_A_[a-zA-Z]*_A\./\./g')
  fi

  # Replace label to SQL Statement
  File_S_LABEL=$(echo "${File_SQL}" | sed -e 's/select /SELECT \/*\+label(outbound_script)*\/ /ig' -e 's/select\t/SELECT\t \/*\+label(outbound_script)*\/ /ig' -e 's/select$/SELECT \/*\+label(outbound_script)*\//ig')

  RETURN_CODE=$?

  if [ ${RETURN_CODE} -eq 0 ]
  then
    File_SQL=${File_S_LABEL}
  fi

  Check_Privacy=$(echo "${File_SQL}" | grep -i "DTPVTB.SECUREACCESS" | wc -l)

  if [ $Check_Privacy -gt 0 ]
  then
      Func_Check_Jvm
  fi

  RETURN_CODE=$?

  if [ $RETURN_CODE -gt 0 ]
  then
      iecho "ERR: Don't Run Script Because Number Package JVM Over limit."
      return 9
  fi

  #$VSQL_PATH << EOF >> ${LogFileName} 2>&1
  $VSQL_PATH --echo-queries << EOF >> ${LogFileName} 2>&1

\set ON_ERROR_STOP ON
\a
\t
\pset fieldsep '|'

SELECT RELEASE_JVM_MEMORY();
\o ${ExportFile}
${File_SQL}
\o

\q
EOF

fi


RETURN_CODE=$?

#G-Able iconv
#Convert uft-8 to iso-8859-11 follow as exists requirement
#2020-12-29
if [ ${RETURN_CODE} -eq 0 ]
then
  FILE_ENCODE=$(file ${ExportFile} | awk '{print $2}')

  if [ ${FILE_ENCODE} == "UTF-8" ]
  then
  #add -sc ignore character
    iconv -f utf-8 -sc -t iso-8859-11 ${ExportFile} > ${ExportFile}_iconv
    RETURN_CODE=$?

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Convert encoding from utf-8 to iso-8859-11 by command : iconv : [${RETURN_CODE}]"
      return 9
    else
      mv ${ExportFile}_iconv ${ExportFile}
    fi

  fi
fi

#G-Able Debug
Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
if [ ${RETURN_CODE} -ne 0 ]; then
  # if [ ! -z ${LogFileName} ]; then
  #   echo "cat File_SQL  : ${LogFileName}"
  #   cat ${LogFileName}
  # fi

  echo "cat LogFileName : ${LogFileName}"
  cat ${LogFileName}
fi

#End G-Able Debug

if [ ${ExecMode} = runfile ]; then
    rm -f ${SedFile}
fi

if [ ${LogFileName} ]; then
	ACTIVITY_COUNT=`grep "total records" ${LogFileName} |tail -1 |awk '{print $4}'`
fi

# Support in case log not have wording total records xxx
if [ -z ${ACTIVITY_COUNT} ] && [ ${ExportFile} ];
then
	ACTIVITY_COUNT=$(wc -l ${ExportFile} | awk '{print $1}')
fi

# Support in case ACTIVITY_COUNT's blank
if [ -z ${ACTIVITY_COUNT} ];
then
  ACTIVITY_COUNT=0
fi

export ACTIVITY_COUNT=${ACTIVITY_COUNT}

return ${RETURN_CODE}
}

############################## Main Program ################################

if [ $# -gt 0 ] ; then
  index=1
  while [ ${index} -le $# ]
  do
    eval "CMD=\${$index}"
    let index=index+1
    case ${CMD} in
      "-db" ) eval "DB=\${$index}"          ; let index=index+1 ;;
      "-tb" ) eval "TblName=\${$index}"     ; let index=index+1 ;;
      "-md" ) eval "ExecMode=\${$index}"    ; let index=index+1 ;;
      "-cm" ) eval "Cmdline=\${$index}"     ; let index=index+1 ;;
      "-rf" ) eval "RunFile=\${$index}"     ; let index=index+1 ;;
      "-ef" ) eval "ExportFile=\${$index}"  ; let index=index+1 ;;
      "-lf" ) eval "LogFileName=\${$index}" ; let index=index+1 ;;
    esac
  done
else
  Usage
  Func_ErrorExit 1029
fi

if ! [ ${DB} ]; then
  echo "ERR: Not found parameter database name."
  return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`


##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Database_Component.inc

if ! [ ${STGVWDB} ]; then
  echo "ERR: Not found database name (${DB})."
  return 9
fi

if ! [ ${TblName} ]; then
  echo "ERR: Not found parameter table name."
  return 9
fi

# G-Able
# Mutiple connect VC
# Seubsakul.a
if [ -z "${VSQL_PATH_AEP}" ]; then
  echo "ERR: Not found parameter connect vertica aep."
  return 9
fi

# G-Able
# Mutiple connect VC
# Seubsakul.a
if [ -z "${VSQL_PATH_VC}" ]; then
  echo "ERR: Not found parameter connect vertica vc."
  return 9
fi

##### Check Parameter #####
if ! [ ${ExecMode} ]; then
  iecho "ERR: Exexute mode is missing."
  exit 1
else
  case ${ExecMode} in
    runfile|command ) ;;
    * ) iecho "ERR: Exexute mode must be runfile or command."
        exit 1 ;;
  esac
fi

if [ `uname` == "Linux" ]; then
      dlmtvchar=${dlmtvcharlinux}
fi

#==== export scripts request export file path.
if ! [ ${ExportFile} ]; then
  iecho "ERR: Not found export file name."
  exit 1
else
  if [ ${ExportFile} == "/" ] || [ $(echo "${ExportFile}"|grep '//'|wc -l | awk '{print $1}') -eq 1 ];then
      iecho "ERR: You can't delete file: ${ExportFile}."
      exit 1
  else
  rm -f ${ExportFile}
  SGenOutput=".export outfile ${ExportFile} outmod ${dlmtvchar} format text mode record;"
  EGenOutput=".end export;"
  fi
fi

if [ ${ExecMode} = runfile ]; then
  ### Run File Mode ###
  if [[ ${RunFile} != "" ]]; then
    Func_Check_File_Exists "${RunFile}"
    if [ ${RETURN_CODE} -ne 0 ]; then
      return ${RETURN_CODE}
    else
      SedFile="${TempPath}/TempFile.`date +%Y%m%d%H%M%S`.$$.$RANDOM"

      Func_xcat ${RunFile} > ${SedFile}
      #EDIT BY G-ABLE TEAM Vertica not support .run Change .run to \i
      # SqlCmd=`printf "${SGenOutput}
      # .run file ${SedFile};
      # ${EGenOutput}"`

      #SqlCmd=`printf "\i file ${SedFile};"`
      Func_Fxp
    fi
  else
    iecho "ERR: Runfile mode require run file parameter."
    RETURN_CODE=9
  fi

elif [ ${ExecMode} = command ]; then
  ### Command Mode ###
  if [[ ${Cmdline} != "" ]]; then
    #SqlCmd=`printf "${Cmdline}"`
    Func_Fxp
  else
    iecho "ERR: Command mode require SQL command parameter."
    RETURN_CODE=9
  fi
fi
