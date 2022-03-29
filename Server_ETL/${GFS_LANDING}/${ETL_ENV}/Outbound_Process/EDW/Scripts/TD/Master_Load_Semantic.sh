#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Master_Load_Semantic.sh
# DESCRIPTION      :
# AUTHOR           : Panitan Patrayunyong
# CREATED DATE     : 19/06/2007
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 20/08/2007
# Add functions    : Get business from control framework.
# Add functions    : Check if processes from tier2 are done.
# Add functions    : Add -pn and -bd option for input arguments
# Change date format from 'YYYYMMDD' to 'YYYY-MM-DD'
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 15/10/2007
# Add functions    : Add -ck option for input arguments
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 18/12/2007
# Modify           : Modify for support new concept of SQL scripts
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 16/05/2008
# Modify           : Add parameter -ur -pw.
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 09/04/2009
# Modify           : Add variable -CYCLE_MNTH -CYCLE_YEAR
#
# UPDATED BY       : Chapchai P.
# UPDATED DATE     : 09/09/2009
# Modify           : Change Login to DB to CTLFWUSER. for manage workload.
#
# UPDATED BY       : Sompol S.
# UPDATED DATE     : 21/09/2010
# Modify           : Add Call Validate Process monthly and Bypass By Use Parameter -bp (Y/N).
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 29/09/2010
# Modify           : Add variable TFCA_QWDB-traffica quick win database.
#                    Add variable TFCA_BUSSDATE-traffica table date.
#
# UPDATED BY       : Paradee L.
# UPDATED DATE     : 14/02/2011
# Modify           : Add -md option for input arguments (mod result number [0-9])
#
# UPDATED BY       :  Naruebet H.
# UPDATED DATE     : 2011-08-26
# Modify           : Remove Fix User Name and Password when call Master_Bteq#
#
# UPDATED BY       :  Naruebet H.
# UPDATED DATE     : 2011-11-17
# Modify           : Add parameter -ep Explainable query before execute(Only Create, Update and Insert Command)
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 2012-03-14
# Modify           : Change 
#
# UPDATED BY       : Apidet P.
# UPDATED DATE     : 2012-05-08
# Modify           : Add TOTAL_ROWS_INPUT,TOTAL_ROWS_MERGE 
#
# UPDATED BY       : Thanapol P.
# UPDATED DATE     : 2013-01-01
# Modify           : Add Func_Complete. 
#
# UPDATED BY       : Thanapol P.
# UPDATED DATE     : 2013-07-01
# Modify           : Add PROCESS_NAME Main_Collectstat_Daily.sh 
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 2013-07-30
# Modify           : Add variable CMPVRDB
#
# UPDATED BY       : Chokchai Th.
# UPDATED DATE     : 2014-08-20
# Modify           : Add variable EDWVMDB
#
# UPDATED BY       : Surapol W.
# UPDATED DATE     : 2014-11-04
# Modify           : Add variable CLTVRDB
#
# UPDATED BY       : Chutipon M.
# UPDATED DATE     : 2014-11-10
# Modify           : Add new parameter PREV_G_MNTH and PREV_G_YEAR at cycle process.
#
# UPDATED BY       : Wachiraporn S. 
# UPDATED DATE     : 2015-03-13 :
# Modify           : Modfify rm -rf to rm -f and verify variable must not / or //
#
# UPDATED BY       : SumetS. 
# UPDATED DATE     : 2015-06-19 :
# Modify           : Add parameter DASVRDB for PDUVRDAS
#
# UPDATED BY       : Thanapol P.
# UPDATED DATE     : 2016-01-04
# Modify           : Rollback to collect step for PREV_G_MNTH
#
# UPDATED BY       : Sunisa N.
# UPDATED DATE     : 2017-02-27
# Modify           : Disable TFCA_BUSSINESSDATE.
#
# UPDATED BY       : Sunisa N.
# UPDATED DATE     : 2018-09-19
# Modify           : Add variable ODSVRDB 
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

## ======= Define Variables ======= ##
PROCESS_NAME=$1

PROGNAME=`basename $0`

export TOTAL_ROWS_INSERT=0
export TOTAL_ROWS_UPDATE=0
export TOTAL_ROWS_DELETE=0


## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Master_Load_Semantic.sh -pn <process_name> [-bd <business_date> -ck 0]"
  echo "option:"
  echo "   -pn : Process Name      REQUIRED"
  echo "   -bd : Business Date     FORMAT  : YYYYMMDD"
  echo "                           Default : Get from control framework"
  echo "   -ck : Check Load Status of Source PDM?     0             : No"
  echo "                                              Another value : Yes"
  echo "                                              Default       : Yes"
  echo "   -ur : Database User name (Optional)"
  echo "   -pw : Database Password  (Optional)"
  echo "   -bp : Bypass Validate Process (Y/N)"
  echo "   -md : mod result [0-9]   (Optional)"
  echo "   -ep : Explainable Query Before execute (Optional) (Y/N) Default Y"
}

ChkParam()
{

  Explainable="N"

  if [ $# -gt 0 ]
  then
    index=1
    while [ ${index} -le $# ]
    do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-pn" ) eval "PROCESS_NAME=\${$index}"  ; let index=index+1 ;;
        "-bd" ) eval "BUSINESS_DATE=\${$index}" ; let index=index+1 ;;
        "-ur" ) eval "SEUSER=\${$index}"        ; let index=index+1 ;;
        "-pw" ) eval "SEPWD=\${$index}"         ; let index=index+1 ;;
        "-ck" ) eval "C_FLAG=\${$index}"        ; let index=index+1 ;;
        "-bp" ) eval "BYPASS_VAL=\${$index}"    ; let index=index+1 ;;
        "-md" ) eval "MOD_RESULT=\${$index}"    ; let index=index+1 ;;
        "-ep" ) eval "Explainable=\${$index}"    ; let index=index+1 ;;
            * ) Usage                           ; Func_ErrorExit 3001 ;;
      esac
    done

    if ! [ ${PROCESS_NAME} ]
    then
      echo "ERR: Process name is missing."
      Func_ErrorExit 3002
    fi

    if ! [ ${C_FLAG} ]
    then
      C_FLAG=1
    fi
  else
    Usage
    Func_ErrorExit 3001
  fi
}

#********************************************************************************
# Function Name       : Func_Load_Semantic
# Function Description: Load Data To Semantic Layer Table
# Parameter           : No
#********************************************************************************
Func_Load_Semantic()
{
  iecho "INF: Start Loading Semantic (${TABLE_NAME})." | tee -a ${LOGFILE}

  iecho "INF: See Log File (${LoadSemanticLogPath}/Load_${TABLE_NAME}${MOD_RESULT}.log)" | tee -a ${LOGFILE}

  # 2008-05-16 : Heineken modify parameter user
  if ! [ ${SEUSER} ] && ! [ ${SEPWD} ]
  then
#    . ${MasterBteq} -tb ${TABLE_NAME} -md runfile -rf ${LoadSemanticPath}/Load_${TABLE_NAME}.sql -lf ${LoadSemanticLogPath}/Load_${TABLE_NAME}${MOD_RESULT}.log  -ur ${EDWT3USER} -pw ${EDWT3PWD}
    . ${MasterBteq} -tb ${TABLE_NAME} -md runfile -rf ${LoadSemanticPath}/Load_${TABLE_NAME}.sql -lf ${LoadSemanticLogPath}/Load_${TABLE_NAME}${MOD_RESULT}.log -ep ${Explainable}
  else
    . ${MasterBteq} -tb ${TABLE_NAME} -md runfile -rf ${LoadSemanticPath}/Load_${TABLE_NAME}.sql -lf ${LoadSemanticLogPath}/Load_${TABLE_NAME}${MOD_RESULT}.log -ur ${SEUSER} -pw ${SEPWD} -ep ${Explainable}
  fi

  RETURN_CODE=$?
  TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
}

#********************************************************************************
# Function Name        : Func_Display_Header
# Function Description : Display header of process and show input parameter.
# Parameter            : No
#********************************************************************************
Func_Display_Header()
{
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "+                              M A I N                                    +" | tee -a ${LOGFILE}
  iecho "+                       Master_Load_Semantic.sh                           +" | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "Parameter                                                                  " | tee -a ${LOGFILE}
  iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Loading_Display_Summary
# Function Description : Loading display summary.
# Parameter            : No
#********************************************************************************
Func_Loading_Display_Summary()
{
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "SUMMARY    "                                                                 | tee -a ${LOGFILE}
  iecho "Total Rows Insert     : ${TOTAL_ROWS_INSERT}"                                | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Check_PDM
# Function Description : Check if PDM is loaded or not.
# Parameter            : No
#********************************************************************************
Func_Check_PDM()
{
  FileTemp="${LogFilePath}/Semantic_PDM_${TABLE_NAME}${MOD_RESULT}.tmp"

#  . ${MasterBteq} -db "${DB}" -md "command" -cm "EXEC ${CTLMCDB}.CTLFW_AllLoadedFor_Semantic('${Tmp_Var}',date'${BUSINESS_DATE}');" -ef "${FileTemp}" -lf "${TempDBLog}" -ur ${CTLFWUSER} -pw ${CTLFWPWD}
  . ${MasterBteq} -db "${DB}" -md "command" -cm "EXEC ${CTLMCDB}.CTLFW_AllLoadedFor_Semantic('${Tmp_Var}',date'${BUSINESS_DATE}');" -ef "${FileTemp}" -lf "${TempDBLog}"
  sleep 1

  if [ $? -eq 0 ]
  then
    Result=`fgrep ${Tmp_Var} ${FileTemp} | awk '{print $1}'`

    if [ ${Result} ]
    then
      rm -f ${FileTemp}
    else
      iecho "ERR: Source file status is not loaded. (${Tmp_Var})" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      NoLoad=`expr ${NoLoad} + 1`
    fi
  else
    iecho "ERR: Checking load status of PDM failed.                                     " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
    rm -f ${FileTemp}
    Func_ErrorExit 3005
  fi
}

#********************************************************************************
# Function Name        : Func_Check_Semantic
# Function Description : Read dependency and execute check script.
# Parameter            : No
#********************************************************************************
Func_Check_Semantic()
{
  NoLoad=0
  FileTempA="${LogFilePath}/Semantic_Check_${TABLE_NAME}${MOD_RESULT}.tmp"

  cat ${ConfigPath}/Semantic_Configuration.cfg | grep "${TABLE_NAME}" |
  while read var1
  do
    ChkAll=`echo ${var1} |cut -f2 -d'|'`
    ChkSpec=`echo ${var1} |cut -f3 -d'|'`

    if [ ${ChkSpec} ]
    then
      Tmp_Var=${ChkSpec}
      Func_Check_PDM
    else
#     . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT DISTINCT process_name AS '' from ${CTLVWDB}.ctlfw_process where t_tblname = '${ChkAll}' and process_name not like '%INI';" -ef "${FileTempA}" -lf "${TempDBLog}" -ur ${CTLFWUSER} -pw ${CTLFWPWD}
      . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT DISTINCT process_name AS '' from ${CTLVWDB}.ctlfw_process where t_tblname = '${ChkAll}' and process_name not like '%INI';" -ef "${FileTempA}" -lf "${TempDBLog}"

      sleep 1
      cat ${FileTempA}|
      while read var1
      do
        Tmp_Var=${var1}
        Func_Check_PDM
      done
      rm -f ${FileTempA}
    fi
  done

  if [ ${NoLoad} -ne 0 ]
  then
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
    Func_ErrorExit 3004
  fi
}

#********************************************************************************
# Function Name        : Func_LoadSemantic_Complete
# Function Description : Update semantic status is complete.
# Parameter            : No
#********************************************************************************
Func_LoadSemantic_Complete()
{
  iecho "INF: Register update process status done." | tee -a ${LOGFILE}

#  . ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Transform_Complete('${PROCESS_NAME}',${PROCESS_ID},Session,'${TABLE_NAME}','${TXVDB}',${TOTAL_ROWS_INSERT},${TOTAL_ROWS_UPDATE},${TOTAL_ROWS_DELETE},date,time,1);" -lf "${LogTemp}" -ur ${CTLFWUSER} -pw ${CTLFWPWD}
  . ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Transform_Complete('${PROCESS_NAME}',${PROCESS_ID},Session,'${TABLE_NAME}','${TXVDB}',${TOTAL_ROWS_INPUT},${TOTAL_ROWS_INSERT},${TOTAL_ROWS_UPDATE},${TOTAL_ROWS_DELETE},${TOTAL_ROWS_MERGE},date,time,1);" -lf "${LogTemp}"
  RETURN_CODE=$?

  if [ ${RETURN_CODE} -ne 0 ]
  then
    iecho "INF: Update process status done fail." | tee -a ${LOGFILE}
    Func_ErrorExit 2007
  fi

  return ${RETURN_CODE}
}

#=========================================Main Program=========================================

ChkParam $@ # -- Check input parameter

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LogTemp="${LogFilePath}/Semantic_${PROCESS_NAME}.tmp"
TempDBLog="${LogFilePath}/Semantic_bteq_log_${PROCESS_NAME}.tmp"

Func_Display_Header

Func_Get_TableName_Step "${PROCESS_NAME}"
if [ $? -ne 0 ]
then
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3008
fi

FileTempA="${LogFilePath}/Semantic_BD_${TABLE_NAME}${MOD_RESULT}.tmp"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT BUSINESSDATE(TITLE '') FROM ${CTLVWDB}.CTLFW_BUSINESSDATE WHERE BUSINESSDATEKEY = (SELECT BUSINESSDATEKEY FROM ${CTLVWDB}.CTLFW_PROCESS_ID WHERE PROCESS_NAME = '${PROCESS_NAME}');" -ef "${FileTempA}" -lf "${LogTemp}" -ur ${CTLFWUSER} -pw ${CTLFWPWD}
. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT BUSINESSDATE(TITLE '') FROM ${CTLVWDB}.CTLFW_BUSINESSDATE WHERE BUSINESSDATEKEY = (SELECT BUSINESSDATEKEY FROM ${CTLVWDB}.CTLFW_PROCESS_ID WHERE PROCESS_NAME = '${PROCESS_NAME}');" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
  Func_ErrorExit 3003
fi

CURRRENT_BD=`cat ${FileTempA} | awk '{print $1}'`
rm -f ${FileTempA}

if ! [ ${BUSINESS_DATE} ]
then
  Func_Set_Process_ID "${PROCESS_NAME}"
  if [ $? -ne 0 ]
  then
    Func_ErrorExit 3003
  fi
else
  Func_Set_Process_ID_Repair
fi

year=`echo ${BUSINESS_DATE} | cut -c1-4`
mnth=`echo ${BUSINESS_DATE} | cut -c5-6`
day=`echo ${BUSINESS_DATE} | cut -c7-8`
BUS_YYYYMMDD=${BUSINESS_DATE}
BUSINESS_DATE="${year}-${mnth}-${day}"

# 2010-09-29 : Beer Add variable traffica quick win database.
TFCAQWDB=`Func_Get_Database_Name "qwtfca" "TARGETDB"`
#TFCA_BUSSINESSDATE=`Func_ShiftDate ${BUSINESS_DATE} "-1" "YYYYMMDD"`
MN_TGTVDB=`Func_Get_Database_Name "mining" "VIEWDB"`
CMNVMDB=`Func_Get_Database_Name "comnse" "VIEWLOADDB"`      #View Maintainance Common.
CMNVRDB=`Func_Get_Database_Name "comnse" "VIEWDB"`          #View Read Common.
OLPDB=`Func_Get_Database_Name "olapse" "VIEWDB"`            #View Read Common.
CMPVRDB=`Func_Get_Database_Name "cmpse" "VIEWDB"`           #View Read Common.

# 2014-08-20 : Chokchai Th.
EDWVMDB=`Func_Get_Database_Name "edw" "VIEWLOADDB"`      #View Maintainance.

# 2014-11-04 : Surapol W.
CLTVRDB=`Func_Get_Database_Name "cltse" "VIEWDB"`      #View Read Common.

IMGVRDB=`Func_Get_Database_Name "gcfr_img" "VIEWDB"` #View Read ODS Image.

DASVRDB=`Func_Get_Database_Name "dasse" "VIEWDB"` #View Read ODS Image.

# 2018-09-19 : Sunisa N.
ODSVRDB=`Func_Get_Database_Name "edw" "ODSDB"` #View Read ODS EDW

num=`echo ${PROCESS_NAME} | wc -c`
num=`expr ${num} - 1`
num=`echo ${PROCESS_NAME} | cut -c${num}`

if test $num = M
then
  FileTempA="${LogFilePath}/Semantic_Check_${TABLE_NAME}${MOD_RESULT}.tmp"

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID - 1) AS '', ((GREG_MTH_ID - 1) MOD 100) AS '',(GREG_MTH_ID - 2) AS '', ((GREG_MTH_ID - 2) MOD 100) AS '', CAST(CAST(GREG_MTH_ID||'' AS DATE FORMAT 'YYYYMM') + INTERVAL '1' MONTH AS DATE FORMAT 'YYYYMM')||'' AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"

  G_MNTH=`cat ${FileTempA} | awk '{print $1}'`
  mnth=`cat ${FileTempA} | awk '{print $2}'`
  PREV_G_MNTH=`cat ${FileTempA} | awk '{print $3}'`
  prev_mnth=`cat ${FileTempA} | awk '{print $4}'`
  NEXT_G_MNTH=`cat ${FileTempA} | awk '{print $5}'`

  rm -f ${FileTempA}

  if [ ${mnth} -eq 0 ]
  then
    G_MNTH=`expr ${G_MNTH} - 88`
    PREV_G_MNTH=`expr ${PREV_G_MNTH} - 88`
  fi

 if [ ${prev_mnth} -eq 0 ]
  then
    PREV_G_MNTH=`expr ${PREV_G_MNTH} - 88`
  fi

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"

  BUSINESS_DATE=`cat ${FileTempA} | awk '{print $1}'`
  rm -f ${FileTempA}

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${PREV_G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"

  PREV_BUSINESSDATE=`cat ${FileTempA} | awk '{print $1}'`
  rm -f ${FileTempA}

  Byear=`echo ${BUSINESS_DATE} | cut -c1-4`
  Bmnth=`echo ${BUSINESS_DATE} | cut -c6-7`

  num_mnth=`expr ${Bmnth} + 0`

  case $num_mnth in
    1|3|5|7|8|10|12) END_OF_MONTH=31;;
    4|6|9|11) END_OF_MONTH=30;;
    2) if [ `expr $Byear % 4` -eq 0 ]
       then
         END_OF_MONTH=29
       else
         END_OF_MONTH=28
       fi
    ;;
  esac

  START_OF_MONTH=01
  END_OF_MONTH=${Byear}-${Bmnth}-${END_OF_MONTH}
  START_OF_MONTH=${Byear}-${Bmnth}-${START_OF_MONTH}
fi

if test $num = W
then
  FileTempA="${LogFilePath}/Semantic_Check_${TABLE_NAME}${MOD_RESULT}.tmp"

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_WK_ID - 1) AS '', ((GREG_WK_ID - 1) MOD 100) AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"

  G_WEEK=`cat ${FileTempA} | awk '{print $1}'`
  week=`cat ${FileTempA} | awk '{print $2}'`
  rm -f ${FileTempA}

  if [ ${week} -eq 0 ]
  then
    G_WEEK=`expr ${G_WEEK} - 47`
  fi

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"

  BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
  rm -f ${FileTempA}

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"

  BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
  rm -f ${FileTempA}

  if ! [ ${BUSINESS_DATE_W2} ]
  then
    G_WEEK=`expr ${G_WEEK} - 1`

    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"

    BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"

    BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}
  fi

  if ! [ ${BUSINESS_DATE_W1} ]
  then
    G_WEEK=`expr ${G_WEEK} - 48`

    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"

    BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}
  fi

  BUSINESS_DATE=${BUSINESS_DATE_W2}
fi

G_MNTH=`echo ${BUSINESS_DATE} | cut -c1-4,6-7`
G_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`

if test $num = C
then

  FileTempA="${LogFilePath}/Semantic_Check_${TABLE_NAME}${MOD_RESULT}.tmp"

  . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID - 1) AS '', ((GREG_MTH_ID - 1) MOD 100) AS '', (GREG_YR_ID) AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}';" -ef "${FileTempA}" -lf "${LogTemp}"

  PREV_G_MNTH=`cat ${FileTempA} | awk '{print $1}'`
  prev_mnth=`cat ${FileTempA} | awk '{print $2}'`
  PREV_G_YEAR=`cat ${FileTempA} | awk '{print $3}'`

  
  rm -f ${FileTempA}

  if [ ${prev_mnth} -eq 0 ]
  then
    PREV_G_MNTH=`expr ${PREV_G_MNTH} - 88`
    PREV_G_YEAR=`expr ${PREV_G_YEAR} - 1`
  fi

  CYCLE_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
  CYCLE_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
  case `echo ${BUSINESS_DATE} | cut -c9-10` in
    "04" ) CYCLE_NO=1 ;;
    "08" ) CYCLE_NO=2 ;;
    "12" ) CYCLE_NO=3 ;;
    "16" ) CYCLE_NO=4 ;;
    "20" ) CYCLE_NO=5 ;;
    "24" ) CYCLE_NO=6 ;;
    "28" ) CYCLE_NO=7 ;;
       * ) CYCLE_NO=0 ;;
  esac
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
iecho "Get Parameter                                                              " | tee -a ${LOGFILE}
iecho "Database Name     : ${DB}                                                  " | tee -a ${LOGFILE}
iecho "Table Name        : ${TABLE_NAME}                                          " | tee -a ${LOGFILE}
iecho "Business Date     : ${BUSINESS_DATE}                                       " | tee -a ${LOGFILE}
iecho "Business YYYYMMDD : ${BUS_YYYYMMDD}                                        " | tee -a ${LOGFILE}
iecho "Process_id        : ${PROCESS_ID}                                          " | tee -a ${LOGFILE}
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

if test ${C_FLAG} = 0
then
  iecho "INF: Skip checking loaded source files status.                     " | tee -a ${LOGFILE}
else
  iecho "INF: Checking loaded source files status.                          " | tee -a ${LOGFILE}
  #Func_Check_Semantic
  iecho "INF: All source files had been loaded.                             " | tee -a ${LOGFILE}
fi

BYPASS_VAL=${BYPASS_VAL:-"N"}

if [ ${BYPASS_VAL} = "N" ]
then
  if test $num = M
  then
    . ${ScriptPath}/ValidateProcess.sh ${PROCESS_NAME} ${END_OF_MONTH}
    chkvalerr=$?
    if [ ${chkvalerr} -eq 1 ]
    then
      iecho "ERR: Return Code ${chkvalerr} " | tee -a ${LOGFILE}
      return 1
    fi
  fi
fi

BUSINESSDATE=${BUSINESS_DATE}
Func_Load_Semantic

rm -f ${TempDBLog}

if [ ${RETURN_CODE} -eq 0 ]
then
  iecho "INF: Loading Semantic (${TABLE_NAME}) Successful." | tee -a ${LOGFILE}
  #Func_Collect_Statistic ${DB} ${TABLE_NAME}

  if ! [ ${TABLE_NAME} = "OB_RA_PRP_W" ]
  then
    . ${ScriptPath}/CollectStat/Daily/Main_CollectStat_Daily.sh ${TABLE_NAME} ${TGDB} ${PROCESS_NAME}
    if [ $? -ne 0 ]
    then
      iecho "ERR: CollectStat Table ${TABLE_NAME} Fail." | tee -a ${LOGFILE}
      return 1
    fi
  fi
else
  iecho "ERR: Loading Semantic (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3006
fi

Func_Loading_Display_Summary

  if [ `echo ${PROCESS_NAME} | cut -c1-5` = "P_MN_" ]

  then
     Func_Complete
  fi

Func_LoadSemantic_Complete

if [ $? -ne 0 ]
then
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3007
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
rm -f ${LogTemp}
return ${RETURN_CODE}
