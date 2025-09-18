#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Main_Ftp.sh
# DESCRIPTION      :
# AUTHOR           : Naruebet Hanrak
# CREATED DATE     : 08/06/2009
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY : Nuttapol Triratanakulcharas
# 2015-03-10 : Wachiraporn S. - Modfify rm -rf to rm -f and verify variable must not / or //
# 2016-09-05 : Sunisa N. - Add step to check outbound registration and outbound expire before execute
# 2020-07-06 : Watcharin KO. - Add function replace [xX][xX] to * in ListFullFileName
# 2020-12-01 : Suebsakul A. - Migration to Vertica Database
# 2020-12-11 : Suebsakul A. - Change to SFTP and Transfer to 2 Destinations (Nickel4, Other SFTP)
# 2021-04-17 : Watcharin KO. - Modify path FTP , Remove Function Func_Export_Outbound
# 2021-04-20 : Watcharin KO. - Add "_sftp" to LOGFILE="${ProcessLogPath}/${PROCESS_NAME}_sftp.log"
# 2021-04-26 : Naruebej H,   - Fix issue scripts hard code /LOG
# 2021-10-14 : Watcharin Ko. - Add export VSQL_USER=${LOGNAME}
# 2021-11-21 : Naruebej H.   - Add transfer file to target by temporary name then rename back to real file name after successfully transfer.
#                              Effect only Transfer File Mode: Other
# 2022-01-05 : Watcharin Ko. - Modify Function get BUSINESS_DATE_W1 and BUSINESS_DATE_W2
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

# new assign temp path for user:aepsrv1
TempPath=/gfs_landing1/dtac/OUTBOUND_FTP

## ======= Define Variables ======= ##
PROCESS_NAME=$1

PROGNAME=`basename $0`

export TOTAL_ROWS_INSERT=0
export TOTAL_ROWS_UPDATE=0
export TOTAL_ROWS_DELETE=0
export DEBUG_STEP=0
export VSQL_USER=${LOGNAME}

# define database prod
CTLFWDB="aepprod"

umask 002
## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Main_Ftp.sh -pn <process_name> [-bd <business_date> -ck 0]"
  echo "option:"
  echo "   -pn  : Process Name      REQUIRED"
  echo "   -bd  : Business Date     FORMAT  : YYYYMMDD"
  echo "                            Default : Get from control framework"
  echo "   -ck  : Check Load Status of Source PDM?     0             : No"
  echo "                                               Another value : Yes"
  echo "                                               Default       : Yes"
  echo "   -ur  : Database User name (Optional)"
  echo "   -pw  : Database Password  (Optional)"
  echo "   -ssh : enable|disable   Enable/Disable Secure File Transfer (Optional)"
  echo "   -tf  : Transfer File Mode?                 0               : All"
  echo "                                              1               : EDW (Nickel4)"
  echo "                                              2               : OTHER"
}

#********************************************************************************
# Function Name        : ChkParam
# Function Description : Check parameter.
# Parameter            : No
#********************************************************************************
ChkParam()
{
  echo "ChkParam"
  if [ $# -gt 0 ] ; then
    index=1
    while [ ${index} -le $# ]
    do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-pn" ) eval "PROCESS_NAME=\${$index}"                   ; let index=index+1 ;;
        "-bd" ) eval "BUSINESS_DATE=\${$index}"                  ; let index=index+1 ;;
        "-ur" ) eval "SEUSER=\${$index}"                         ; let index=index+1 ;;
        "-pw" ) eval "SEPWD=\${$index}"                          ; let index=index+1 ;;
        "-ssh" ) eval "SSH_MODE=\${$index}"                      ; let index=index+1 ;;
        "-ck" ) eval "C_FLAG=\${$index}"                         ; let index=index+1 ;;
        "-tf" )  eval "Transfer_Mode=\${$index}"                 ; let index=index+1 ;;
        "-debug" ) export DEBUG_STEP=1                           ; let index=index+1 ;;
            * ) Usage                                            ; Func_ErrorExit 3001 ;;
      esac
    done

    if ! [ ${PROCESS_NAME} ]; then
      echo "ERR: Process name is missing."
      Func_ErrorExit 3002
    fi

    if ! [ ${BUSINESS_DATE} ]; then
      NORMAL_RUN='YES'
    else
      NORMAL_RUN='NO'
    fi

    if ! [ ${C_FLAG} ]; then
      C_FLAG=1
    fi


    Transfer_Mode=${Transfer_Mode:-0}
    if [ ${Transfer_Mode} -eq 0 ]
    then Transfer_Mode="EDW OTHER"
    elif [ ${Transfer_Mode} -eq 1 ]
    then Transfer_Mode="EDW"
    elif [ ${Transfer_Mode} -eq 2 ]
    then Transfer_Mode="OTHER"
    fi

  else
    Usage
    Func_ErrorExit 3001
  fi
}

#********************************************************************************
# Function Name        : Func_Set_Cycle
# Function Description : Set Cycle number follow business date.
# Parameter            : No
#********************************************************************************
Func_Set_Cycle()
{
    CYCLE_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
    CYCLE_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
    case `echo ${BUSINESS_DATE} | cut -c9-10` in
        "01" | "02" | "03" | "04" ) CYCLE_NO=1 ;;
        "05" | "06" | "07" | "08" ) CYCLE_NO=2 ;;
        "09" | "10" | "11" | "12" ) CYCLE_NO=3 ;;
        "13" | "14" | "15" | "16" ) CYCLE_NO=4 ;;
        "17" | "18" | "19" | "20" ) CYCLE_NO=5 ;;
        "21" | "22" | "23" | "24" ) CYCLE_NO=6 ;;
        "25" | "26" | "27" | "28" ) CYCLE_NO=7 ;;
        * ) CYCLE_NO=0 ;;
    esac
}

#********************************************************************************
# Function Name        : Func_Set_BusinessDate_Month
# Function Description : Set business date for month.
# Parameter            : No
#********************************************************************************
Func_Set_BusinessDate_Month()
{
    FileTempA="${OutboundLogPath}/Outbound_Check_${PROCESS_NAME}.tmp"
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT (GREG_MTH_ID - 1)AS '', MOD((GREG_MTH_ID - 1),100) AS '',(GREG_MTH_ID - 2)AS '', MOD((GREG_MTH_ID - 2),100)AS '' FROM ${CTLFWDB}.GREG_DT WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + INTERVAL 1 DAY;" -ef "${FileTempA}" -lf "${LogTemp}"

    G_MNTH=`cat ${FileTempA} | awk '{print $1}'`
    mnth=`cat ${FileTempA} | awk '{print $2}'`
    PREV_G_MNTH=`cat ${FileTempA} | awk '{print $3}'`
    prev_mnth=`cat ${FileTempA} | awk '{print $4}'`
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

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT DATE_FORMAT(MAX(GREG_DT_DT),'%Y%m%d') FROM ${CTLFWDB}.GREG_DT WHERE GREG_MTH_ID = ${G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT DATE_FORMAT(MAX(GREG_DT_DT),'%Y%m%d') FROM ${CTLFWDB}.GREG_DT WHERE GREG_MTH_ID = ${PREV_G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
    PREV_BUSINESSDATE=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    Byear=`echo ${BUSINESS_DATE} | cut -c1-4`
    Bmnth=`echo ${BUSINESS_DATE} | cut -c6-7`

    ### Find End Date Of Month
    START_OF_MONTH=01
    END_OF_MONTH=`cal ${Month} ${Year} | grep . | fmt -1 | tail -1`

    END_OF_MONTH=${Byear}-${Bmnth}-${END_OF_MONTH}
    START_OF_MONTH=${Byear}-${Bmnth}-${START_OF_MONTH}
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
  iecho "+                            Main_Ftp.sh                                  +" | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "Parameter                                                                  " | tee -a ${LOGFILE}
  iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
  iecho "Business Date     : ${BUSINESS_DATE:-"-"}                                       " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Set_BusinessDate_Week
# Function Description : Set business date for week.
# Parameter            : No
#********************************************************************************
Func_Set_BusinessDate_Week()
{
#   FileTempA="${LogFilePath}/Outbound_Check_${TABLE_NAME}.tmp"
    FileTempA="${LogFilePath}/Outbound_Check_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    # G-Able by Chompoonut.C 2020-09-01
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=${SQL_GET_Weekly}

  . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_WK_ID - 1)AS '', ((GREG_WK_ID - 1) MOD 100)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + INTERVAL 1 DAY;" -ef "${FileTempA}" -lf "${LogTemp}"

    G_WEEK=`cat ${FileTempA} | awk '{print $1}'`
    week=`cat ${FileTempA} | awk '{print $2}'`
    rm -f ${FileTempA}

    if [ ${week} -eq 0 ]
    then
        G_WEEK=`expr ${G_WEEK} - 47`
    fi
    #. ${ConfigPathVC}/VC_DB_CONFIG.conf
    #SQLcmd_W1=${SQL_GET_BUSINESS_DATE_W1}
    #SQLcmd_W2=${SQL_GET_BUSINESS_DATE_W2}
        # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
    SQLcmd_W1="SELECT NVL(CAST(DATE_FORMAT(GREG_DT_DT,'%Y%m%d') AS VARCHAR(10)),'') FROM ${CTLFWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}
    SQLcmd_W2="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${CTLFWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};"
        # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd_W2}" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    if ! [ ${BUSINESS_DATE_W2} ]
    then
        G_WEEK=`expr ${G_WEEK} - 1`
        SQLcmd_W1="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${CTLFWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
        # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
        . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}

        SQLcmd_W2="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${CTLFWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};"
        # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
        . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd_W2}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}
    fi

    if ! [ ${BUSINESS_DATE_W1} ]
    then
        G_WEEK=`expr ${G_WEEK} - 48`
        SQLcmd_W1="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${CTLFWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
        # . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
        . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}
    fi

    BUSINESS_DATE=${BUSINESS_DATE_W2}
}

#********************************************************************************
# Function Name        : Func_Check_Ftp_Status
# Function Description : Display header of process and show input parameter.
# Parameter            : No
#********************************************************************************
Func_Check_Ftp_Status()
{
  # echo "running Func_Check_Ftp_Status"
  TMP_FTP="${OutboundLogPath}/Outbound_PDM_${PROCESS_NAME}_ftp.tmp"
  rm -f ${TMP_FTP}
  nsuccess=0
  ntranfer=0
  iecho "INF: Start check file Transferred log"| tee -a ${LOGFILE}

    ntranfer=$(cat ${LOG_FTP} | egrep -i -e 'Uploading|remote:' | wc -l)

    LOG_FTP2="${OutboundLogPath}/Outbound_PDM_${PROCESS_NAME}_ftp.log"

    if [ "$SSH_MODE" = "enable" ]
    then
      . ${MasterFtp} -c "${FTP_CMD_CHK}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP2}" -ssh "${SSH_MODE}"
    else
      . ${MasterFtp} -c "${FTP_CMD_CHK}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP2}"
    fi

    if [ $? -ne 0 ]
    then
        iecho "ERR: Check target files error!!"
        cat "${LOG_FTP}"| while read Line
        do
            iecho "${Line}                                                          "| tee -a ${LOGFILE}
        done
    else
        iecho "..........................................................................." | tee -a ${LOGFILE}
        iecho "INF: Start check target files.                                        "| tee -a ${LOGFILE}

        for TGT_FILE in $(egrep "^-|^[0-9][0-9]|^[a-zA-Z][a-zA-Z][a-zA-Z]" ${LOG_FTP2} |egrep "$(date +'%b %d')|$(date +'%y-%m-%d')|$(date +'%m-%d-%y')|$(date +'%m-%d-%Y')|$(date +'%d-%B-%y')|$(date +'%d-%b-%y' )|$(date +'%d-%B-%Y')|$(date +'%Y-%m-%d')|$(date +'%Y-%B-%d')|$(date +'%b %e')"| awk '{print $NF}')
        do
            nsuccess=`echo ${nsuccess}+1|bc`
            iecho "INF: ${TGT_FILE} had transferred successfully." | tee -a ${LOGFILE}
        done
    fi

    if [ ${numb_file} -eq ${ntranfer} ] && [ ${numb_file} -eq ${nsuccess} ]
    then
            iecho "INF: All files had transferred successfully." | tee -a ${LOGFILE}
    elif [ ${ntranfer} -lt ${nsuccess} ] && [ ${numb_file} -eq ${nsuccess} ]
    then
            iecho "INF: All files had transferred." | tee -a ${LOGFILE}
            iecho "WRN: Files possibly transferred with zero byte." | tee -a ${LOGFILE}
    elif [ ${numb_file} -ne ${ntranfer} ]
    then
            iecho "ERR: The Transfer files is not equal to control framwork." | tee -a ${LOGFILE}
            iecho "ERR:     Control framwork files: ${numb_file}." | tee -a ${LOGFILE}
            iecho "ERR:     Transfer files: ${ntranfer}." | tee -a ${LOGFILE}

            Func_ErrorExit 2612
    else
      if [ ${PROCESS_NAME} == "P_OBFTP_HNDST_VOLUME_D" ] || [ ${PROCESS_NAME} == "P_OBFTP_HNDST_FOOTPRINT_D" ] || [ ${PROCESS_NAME} == "P_OBFTP_HNDST_REVENUE_D" ]
        then
            echo "${numb_file} ${ntranfer} ${nsuccess}" > ${TDENV}/EDW/TEMP/Heineken/${PROCESS_NAME}.out
      else
        iecho "ERR: Unknow error." | tee -a ${LOGFILE}
        while read line
        do
            iecho "${Line}                                                          "| tee -a ${LOGFILE}
        done <${LOG_FTP}
        Func_ErrorExit 2613
      fi
    fi

rm -f ${TMP_FTP}

}

#********************************************************************************
# Function Name        : Func_Loading_Display_Summary
# Function Description : Loading display summary.
# Parameter            : No
#********************************************************************************
Func_Loading_Display_Summary() {

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "SUMMARY    "                                                                 | tee -a ${LOGFILE}
  iecho "Total File Transfer     : ${1}"                                      | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

}

#********************************************************************************
# Function Name        : Func_Set_Process_ID_Repair
# Function Description : Reset process_state in control framework.
# Parameter            : No
#********************************************************************************
Func_Set_Process_ID_Repair()
{
  Temp_Proc=${TempPath}/SetProcID${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

  # G-Able by Suebsakul.A 2020-08-30
  # Load variable for dynamic sql
  # Register CTLFW_PROCESS_ID
  # . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


  CmdExec=${SQL_EXEC_CTLFW_SET_PROCESS_ID_REPAIR}
  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${CmdExec}" -ef "${Temp_Proc}" -lf "${LogTemp}"

  if [ ${RETURN_CODE} -eq 0 ]
  then
    Result=`cat ${Temp_Proc}`
    Tmp_Process_Name=`echo ${Result} |awk '{print $20}'`
    PROCESS_ID=`echo ${Result} |awk '{print $19}'`
    BUSINESS_DATEKEY=`echo ${Result} |awk '{print $18}'`
    BYEAR=`echo ${BUSINESS_DATE}|cut -c1-4`
    BMONTH=`echo ${BUSINESS_DATE}|cut -c5-6`
    BDATE=`echo ${BUSINESS_DATE}|cut -c7-8`
    BUSINESSDATE="${BYEAR}-${BMONTH}-${BDATE}"
    rm -f ${Temp_Proc}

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
# Function Name        : Func_FTP_Complete
# Function Description : Update semantic status is complete.
# Parameter            : No
#********************************************************************************
Func_FTP_Complete()
{
    iecho "INF: Register update process status done." | tee -a ${LOGFILE}

    # G-Able by Suebsakul.A 2020-08-30
    # Load variable for dynamic sql
    # Update CTLFW_PROCESS_ID PROCESS_STATE = 99 and Insert CTLFW_PROCESS_ID_HIST
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=${SQL_EXEC_CTLFW_PROCESS_DONE}
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}"  -lf "${LogTemp}"

    RETURN_CODE=$?

    if [ ${RETURN_CODE} -ne 0 ]; then
      iecho "INF: Update process status done fail." | tee -a ${LOGFILE}
      Func_ErrorExit 2007
    fi

    return ${RETURN_CODE}
}

#********************************************************************************
# Function Name        : Func_Check_Outbound_Expire
# Function Description :
# Parameter            : No
#********************************************************************************
Func_Check_Outbound_Expire()
{

    # G-Able by Suebsakul.A 2020-08-30
    # Load variable for dynamic sql
    # Get ACTIVE_FLAG ,OWNER_EMAIL and FILENAME in CTLFW_SYSTEM_FILE_OWNER
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

      SQLcmd=${SQL_Check_Outbound_Expire}

    . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ]
    then
      iecho "ERR: Check outbound expire fail" | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTempA}
      exit 1
    fi

    actvflag=`awk '($1=="X") {print $2}' ${FileTempA}`
    ownrmail=`awk '($1=="X") {print $3}' ${FileTempA}`
    outbfile=`awk '($1=="X") {print $4}' ${FileTempA}`

    if [ "z${ownrmail}" == "z" ]
    then
      iecho "ERR: The outbound file owner don't registerd in CTLFW_SYSTEM_FILE_OWNER      " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTempA}
      exit 1
    elif [ "z${actvflag}" == "zN" ]
    then
      iecho "WRN: The Outbound file ${outbfile} was expired                               " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTempA}
      exit 0
    fi

}

#********************************************************************************
# Function Name        : FuncRandomTmpFileName
# Function Description :
# Parameter            : Number of Words
#********************************************************************************
FuncRandomTmpFileName()
{
    if [ $# -ne 1 ]
    then
        echo "Please specify number of random words, Which you want to generate !"
         retval="temp_xxx"
    else
      # Constants
      X=0
      ALL_NON_RANDOM_WORDS=/usr/share/dict/words

       # total number of non-random words available
       non_random_words=`cat $ALL_NON_RANDOM_WORDS | wc -l`

       RANWRD=""
       # while loop to generate random words
       while [ "$X" -lt "$1" ]
       do
            random_number=$(od -N3 -An -i /dev/urandom | awk -v f=0 -v r="$non_random_words" '{printf "%i\n", f + r * $1 / 16777216}')
            RANWRD=$(sed `echo $random_number`"q;d" $ALL_NON_RANDOM_WORDS)_${RANWRD}
            let "X = X + 1"
        done
        retval=$(echo "temp_${RANWRD}" | sed "s/'//g")
    fi
    echo "$retval$(date +%6N%H%M%S).$$.$RANDOM.tmp"
}

#********************************************************************************
# Function Name        : Func_Rename_Ftp_TempFile
# Function Description :
# Parameter            : No
#********************************************************************************
Func_Rename_Ftp_TempFile()
{

    LOG_REN_FTP="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}_${list_transf}_Manage_Remote_File.log"

    #FTP_CMD=`cat ${FileTempE} ${FileTempC}`
    if [ ${nexist} -gt 0 ]
    then
        FTP_CMD=`cat ${FileTempE} ${FileTempC}`
    else
        FTP_CMD=`cat ${FileTempC}`
    fi

    if [ "$SSH_MODE" = "enable" ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "calling ${MasterFtp} for rename temporary file"
      . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_REN_FTP}" -ssh "${SSH_MODE}"
    else
      . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_REN_FTP}"
    fi

    RETURN_CODE=$?
    RENFTPERR=$(grep "Couldn't" ${LOG_REN_FTP} | head -1)

   # echo "FTP Rename: ${RETURN_CODE}, ${RENFTPERR}"

    if [ ${RETURN_CODE} -ne 0 ] || [ "${RENFTPERR}" != "" ]
    then
        TRANSFER_RESULT=${RETURN_CODE}
        iecho "ERR: FTP Rename temporary transfer file incompleted! "| tee -a ${LOGFILE}
        while read Line
        do
            iecho "${Line}"   | tee -a ${LOGFILE}
        done<${LOG_REN_FTP}
        Func_ErrorExit
    else
        iecho "INF: FTP manage exists remote file."
        egrep -i -e 'removing' -e 'rename.*.backup' ${LOG_REN_FTP} |
        while read Line
        do
            iecho "INF: ${Line} "   | tee -a ${LOGFILE}
        done

        iecho "INF: FTP Rename temporary transferred files on ${FTP_TGT_PATH} (${FTPHOSTNAME})"
        grep -i 'rename' ${LOG_REN_FTP} |
        while read Line
        do
            tmpFile=$(echo $Line | awk '{print $3'})
            realFile=$(echo $Line | awk '{print $4'})
            iecho "Rename file: ${tmpFile} "              | tee -a ${LOGFILE}
            iecho "         To: ${realFile}"              | tee -a ${LOGFILE}
        done
        iecho "INF: FTP Rename temporary transferred files successful." | tee -a ${LOGFILE}
    fi
}


#********************************************************************************
# Function Name        : Func_Rename_Ftp_TempFile
# Function Description :
# Parameter            : opt1/opt2
#                  opt1: for rm <remove> remote file
#                  opt2: for rename remote file
#********************************************************************************
Func_Manage_Existing_Ftp_File()
{
    if [ "$1" == "opt2" ]
    then
        FMcmd=remame
    else
        FMcmd=rm
    fi

    LOG_CHCK_EXIST_FTP="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}_${list_transf}_Check_Existing.log"
    FTP_LS_CMD=`cat ${FileTempD}`
    if [ "$SSH_MODE" = "enable" ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "calling ${MasterFtp} for search existing remote file"
      . ${MasterFtp} -c "${FTP_LS_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_CHCK_EXIST_FTP}" -ssh "${SSH_MODE}"
      RETURN_CODE=$?
    else
      . ${MasterFtp} -c "${FTP_LS_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_CHCK_EXIST_FTP}"
      RETURN_CODE=$?
    fi

   # echo "FTP Rename: ${RETURN_CODE}, ${RENFTPERR}"
    if [ ${RETURN_CODE} -ne 0 ]
    then
        TRANSFER_RESULT=${RETURN_CODE}
        iecho "ERR: Check Exising transfer files incompleted! "| tee -a ${LOGFILE}
        while read Line
        do
            iecho "${Line}"                                    | tee -a ${LOGFILE}
        done<${LOG_CHCK_EXIST_FTP}
        Func_ErrorExit
    else
        nexist=0
        iecho "INF: Find the same file that was previously sent or that already exists on ${FTP_TGT_PATH} (${FTPHOSTNAME})"
        iecho "..........................................................................." | tee -a ${LOGFILE}
        iecho "INF: Start check files.                                    " | tee -a ${LOGFILE}
        echo "cd ${FTP_TGT_PATH}" > ${FileTempE}
        for EXST_FILE in $(egrep -i -e '^\-[rwx\-][rwx\-]{8}' ${LOG_CHCK_EXIST_FTP} | awk '{print $NF}')
        do
            nexist=`echo ${nexist}+1|bc`
            iecho "INF: ${EXST_FILE} exist." | tee -a ${LOGFILE}
            if [ "$FMcmd" == "rm" ]
            then
                echo "${FMcmd} ${EXST_FILE}" >> ${FileTempE}
            else
                echo "${FMcmd} ${EXST_FILE} ${EXST_FILE}.$$.$RANDOM.backup" >> ${FileTempE}
            fi
        done
    fi
}

#########################################################################################
########    #                                                              #     ########
#        #                            Main Program                             #        #
########    #                                                              #     ########
#########################################################################################

    ChkParam $@ # -- Check input parameter
    LOGFILE="${ProcessLogPath}/${PROCESS_NAME}_sftp.log"

    LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}_sftp.tmp"
    TempDBLog="${OutboundLogPath}/Outbound_bteq_log_${PROCESS_NAME}_sftp.tmp"

    #Start FTP Process
    #1. Find Control Identifier and File Identifier From Table CTLFW_File_Process for Search File Detail
    FileTempA="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}.tmp"

    # G-Able by Suebsakul.A 2020-12-07
    # Get CTL_Id and FILE_ID
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    SCRIPTS=${SQL_Get_CTL_ID_and_FILE_ID}
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPTS}" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ]
    then
        Func_ErrorExit 3003
    fi

    Export_datil=`cat ${FileTempA}`
    CTL_ID=`echo ${Export_datil} | awk '{print $1}'`
    FILE_ID=`echo ${Export_datil} | awk '{print $2}'`

    if [ ! ${CTL_ID} ] || [ ! ${FILE_ID} ]
    then
          iecho "INF: Can't get CTL_ID or FILE_ID, Please Check Registration Process in Control Framwork." | tee -a ${LOGFILE}
          echo "${CTL_ID} : ${FILE_ID}"
          Func_ErrorExit 2510
    fi

    #2. Select Detail of File from Table CTLFW_System_File(Use Control Identifier and File Identifier for reference)
    # G-Able by Suebsakul.A 2020-12-07
    # Get LOGFileName,PathFileName,HostName,TrgtFPTPath,PathName
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    #SCRIPTS=${SQL_GET_DETAIL_FILE_TRANSFER}
    SCRIPTS=${SQL_GET_DETAIL_FILE_TRANSFER_NEW}
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPTS}" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ]
    then
        Func_ErrorExit 3003
    fi

    LOGFileName=`awk -F'|'  '{print $1}' "${FileTempA}"`

    if [ ${CTL_ID} -eq 200 ]
    then
    # if clt_id = 200 get pathname
    PathFileName=`awk -F'|'  '{print $6}' "${FileTempA}"`
    else
    # if clt_id <> 200 get pathname and subpathname
    PathFileName=`awk -F'|'  '{print $2}' "${FileTempA}"`
    fi
    HostName=`awk -F'|'  '{print $3}' "${FileTempA}"`
    TrgtFPTPath=`awk  -F'|' '{print $4}' "${FileTempA}"`

    if ! [ "${BUSINESS_DATE}" ]
    then
        BUSINESS_DATE=`awk  -F'|' '{print $5}' "${FileTempA}"`
        YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
        MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
        DAY=`echo ${BUSINESS_DATE} | cut -c8-9`
    else
        YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
        MNTH=`echo ${BUSINESS_DATE} | cut -c5-6`
        DAY=`echo ${BUSINESS_DATE} | cut -c7-8`
        BUSINESS_DATE="${YEAR}-${MNTH}-${DAY}"
    fi

    Prcss_Type=`echo ${PROCESS_NAME} | awk '{print substr($0,length($0),1)}' | tr '[:lower:]' '[:upper:]'`
    if [ "${Prcss_Type}" == "M" ]
    then
        Func_Set_BusinessDate_Month
        # Return START_OF_MONTH END_OF_MONTH
    fi

    if [ "${Prcss_Type}" == "W" ]
    then
        Func_Set_BusinessDate_Week
    fi

    if [ "${Prcss_Type}" == "C" ]
    then
        Func_Set_Cycle
    fi

    BUSINESS_DATE1=${BUSINESS_DATE}

    Func_Display_Header

    Func_Set_Process_ID "${PROCESS_NAME}"
    Func_Get_TableName_Step "${PROCESS_NAME}"

    # Add by G-Able 2020-12-15
    # because value replace by function Func_Set_Process_ID
    BUSINESS_DATE=${BUSINESS_DATE1}

    if [ $? -ne 0 ]
    then
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        Func_ErrorExit 3008
    fi

    #3. Call funtion to check outbound Expire register and Active Flag
    Func_Check_Outbound_Expire

    #4. Find export file name
    FileTempA="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}.tmp"

    # G-Able by Suebsakul.A 2020-12-07
    # Get Fullpathname
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    GET_FTPFILE_CMD=${SQL_GET_FTP_FILE}

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${GET_FTPFILE_CMD}" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ] || [ ! -s "${FileTempA}" ]
    then
        iecho "ERR: Get export filename error or files had already been exported." | tee -a ${LOGFILE}
        Func_ErrorExit 3004
    fi

    ListFullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
    ListFullFileNameLog=`cat ${FileTempA} | awk '{print $2}'|sort -u`
#    ListFullFileNameLog=$(echo "${ListFullFileName}" |sed -e 's/\..*/.log/g')
#    ListFullFileNameLog=$(echo ${ListFullFileNameLog} | sort -u)

    FilePath=`dirname $(head -1 ${FileTempA} | awk '{print $1}' | sort -u)`

    if ! [ -f ${FullFileName} ] || [ ! ${PathFileName} ] || [ ! ${BUSINESS_DATE1} ]
    then
        iecho "ERR: Can't get DATA_FILENAME or CTL_FILENAME, Please Check Registration Process in Control Framwork." | tee -a ${LOGFILE}
        exit 1
    fi

    #5. grep IP, user, pass from configfile
    FTP_CONNCT=`egrep -i "^${HostName}\|" ${FTP_CONFIG}`
    FTPHOSTNAME=`echo ${FTP_CONNCT} | awk -F'|' '{print $2}'`
    FTPUSER=`echo ${FTP_CONNCT} | awk -F'|' '{print $3}'`
    FTPPASS=`echo ${FTP_CONNCT} | awk -F'|' '{print $4}'`

    #6. Get File Name From Source Path
    sed_year=`echo ${BUSINESS_DATE1} | awk -F'-' '{print $1}'`
    sed_mnth=`echo ${BUSINESS_DATE1} | awk -F'-' '{print $2}'`
    sed_day=`echo ${BUSINESS_DATE1} | awk -F'-' '{print $3}'`

    S_Path="${FilePath}"
    S_Path=`echo ${S_Path} | sed s/YYYYMMDD/${sed_year}${sed_mnth}${sed_day}/g`
    S_Path=`echo ${S_Path} | sed s/YYYYMM/${sed_year}${sed_mnth}/g `
    FTP_TGT_PATH=`echo ${TrgtFPTPath} | sed s/\(YYYYMMDD\|yyyymmdd\)/" ${sed_year}${sed_mnth}${sed_day} "/g`
    FTP_TGT_PATH=`echo ${TrgtFPTPath} | sed s/\(YYYYMM\|yyyymm\)/" ${sed_year}${sed_mnth} "/g`

    ListFullFileName=`echo ${ListFullFileName} | sed s/_[xX][xX]*/_*/g`
    ListFullFileName=`echo ${ListFullFileName} | sed s/YYYYMMDD/${sed_year}${sed_mnth}${sed_day}/g`

    # define 2 area (EDW, OTHER)
    # 0 = Success
    TRANSFER_RESULT=0
    #Command for Preproduction
    #Transfer_Mode="EDW OTHER"
    #Transfer_Mode="EDW"

    for list_transf in $Transfer_Mode
    do
    # echo $list_transf
    ### Clear File
    rm -f ${FileTempA} ${FileTempB} ${FileTempC}
    FileTempA="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}.tmpA"
    FileTempB="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}.tmpB"
    FileTempC="${OutboundLogPath}/tmp_C_Outbound_FTP_cmd_${PROCESS_NAME}.tmp"
    FileTempD="${OutboundLogPath}/tmp_D_Outbound_FTP_cmd_${PROCESS_NAME}.tmp"
    FileTempE="${OutboundLogPath}/tmp_E_Outbound_FTP_cmd_${PROCESS_NAME}.tmp"


    if [ "$list_transf" = "EDW" ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "Transfer Destination EDW                                                   " | tee -a ${LOGFILE}

      #FTPHOSTNAME=Nickel4
      FTP_CONNCT=`egrep -i "^nickel4\|" ${FTP_CONFIG}`
      FTPHOSTNAME=`echo ${FTP_CONNCT} | awk -F'|' '{print $2}'`
      FTPUSER=`echo ${FTP_CONNCT} | awk -F'|' '{print $3}'`
      FTPPASS=`echo ${FTP_CONNCT} | awk -F'|' '{print $4}'`

      #batchdw
      # Change environment AEP to EDW
      FTP_TGT_PATH=$(echo "${S_Path}" | sed s/gfs_landing1/PROD\\/EDW/)

      # Testing by G-Able
      # 2020-12-30
      #iecho "WRN : Test Interface to localhost                                          " | tee -a ${LOGFILE}
      #iecho "WRN : Change path : $FTP_TGT_PATH to /PROD/EDW/OUTPUT/OUTBOUND/UAT_AEP" | tee -a ${LOGFILE}
      #FTP_TGT_PATH="/PROD/EDW/OUTPUT/OUTBOUND/UAT_AEP"

      echo "mkdir ${FTP_TGT_PATH}" > ${FileTempA}
      echo "chmod 777 ${FTP_TGT_PATH}" >> ${FileTempA}
      echo "mkdir ${FTP_TGT_PATH}/LOG" >> ${FileTempA}
      echo "chmod 777 ${FTP_TGT_PATH}/LOG" >> ${FileTempA}
      echo "cd ${FTP_TGT_PATH}" >> ${FileTempA}
      echo "cd ${FTP_TGT_PATH}" > ${FileTempB}
      echo "lcd ${S_Path}" >> ${FileTempA}

      PUT_FILE=""
      numb_file=0
      #for Fname in $(echo "${ListFullFileName}")
      for Fname in $(echo "${ListFullFileName}")
      do
          S_FileName=$(basename ${Fname})
          echo "put ${S_FileName}" >> ${FileTempA}
          echo "chmod 664 ${S_FileName}" >> ${FileTempA}
          if [ "$SSH_MODE" = "enable" ]
          then
              echo "ls -l ${S_FileName}" >> ${FileTempB}
          else
              echo "dir ${S_FileName}" >> ${FileTempB}
          fi
          ftp_source_disp="${S_FileName},${ftp_source_disp}"
          numb_file=`echo ${numb_file:-0} + 1|bc`

          if ! [ -f ${S_Path}/${S_FileName} ]
          then
              iecho "ERR: File \"${Fname}\" does not exist!!"  | tee -a ${LOGFILE}
              Func_ErrorExit 2615
          fi
      done

#      if ! [ -z "${ListFullFileNameLog}" ]
#      then
#          echo "cd ${FTP_TGT_PATH}/LOG" >> ${FileTempA}
#          echo "cd ${FTP_TGT_PATH}/LOG" >> ${FileTempB}
#          echo "lcd ${S_Path}/LOG" >> ${FileTempA}
#      fi

      for Fname in $(echo "${ListFullFileNameLog}")
      do

         echo "ListFullFileNameLog : ${Fname}"

         SRC_PATH_REGIS=$(dirname ${Fname})
         if [ "${SRC_PATH_REGIS}" == "" ]
         then
             echo "cd ${FTP_TGT_PATH}/LOG" >> ${FileTempA}
             echo "cd ${FTP_TGT_PATH}/LOG" >> ${FileTempB}
             echo "lcd ${S_Path}/LOG" >> ${FileTempA}
             CHK_LOG_FILENAME="${S_Path}/LOG"
         else
             echo "lcd ${SRC_PATH_REGIS}" >> ${FileTempA}
             FTP_TGT_PATH=$(echo "${SRC_PATH_REGIS}" | sed s/gfs_landing1/PROD\\/EDW/)
             echo "cd ${FTP_TGT_PATH}" >> ${FileTempA}
             echo "cd ${FTP_TGT_PATH}" >> ${FileTempB}
             CHK_LOG_FILENAME=${SRC_PATH_REGIS}
         fi

         if [ -f ${Fname} ]
         then
            S_FileName=$(basename ${Fname})
            echo "put ${S_FileName}" >> ${FileTempA}
            echo "chmod 664 ${S_FileName}" >> ${FileTempA}

            if [ "$SSH_MODE" = "enable" ]
            then
                echo "ls -l ${S_FileName}" >> ${FileTempB}
            else
                echo "dir ${S_FileName}" >> ${FileTempB}
            fi

          ftp_source_disp="${S_FileName},${ftp_source_disp}"
          numb_file=`echo ${numb_file:-0} + 1|bc`

          fi

          if ! [ -f ${CHK_LOG_FILENAME}/${S_FileName} ]
          then
              iecho "WRN: Log File \"${Fname}\" does not exist!!"  | tee -a ${LOGFILE}
              Func_ErrorExit 2615
          fi

      done

      ftp_source_disp=$(echo "${ftp_source_disp}"|awk '{print substr($0,1,45)}')

      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "Get Parameter                                                              " | tee -a ${LOGFILE}
      iecho "Destination FTP   : ${FTPHOSTNAME}                                         " | tee -a ${LOGFILE}
      iecho "FTP Source File   : ${ftp_source_disp}..." | tee -a ${LOGFILE}
      iecho "FTP Source Path   : ${S_Path}                                              " | tee -a ${LOGFILE}
      iecho "Destination Path  : ${FTP_TGT_PATH}                                        " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

      FTP_CMD=`cat ${FileTempA}`
      FTP_CMD_CHK=`cat ${FileTempB}`
      echo "FTP_CMD : $FTP_CMD"
      echo "FTP_CMD_CHK : $FTP_CMD_CHK"

      LOG_FTP="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}_$list_transf.log"

      if [ "$SSH_MODE" = "enable" ]
      then
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
        iecho "calling ${MasterFtp} for transfer file."
        . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP}" -ssh "${SSH_MODE}"
      else
        . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP}"
      fi

      RETURN_CODE=$?

      if [ ${RETURN_CODE} -ne 0 ]
      then
          TRANSFER_RESULT=${RETURN_CODE}
          iecho "ERR: FTP File incompleted! "| tee -a ${LOGFILE}
          while read Line
          do
              iecho "${Line}"   | tee -a ${LOGFILE}
          done < ${LOG_FTP}
          Func_ErrorExit
      fi

    elif [ "$list_transf" = "OTHER" ] && [ ! -z "${HostName}" ] && [ ! -z "${TrgtFPTPath}" ] && [ ${CTL_ID} -ne 200 ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "Transfer Destination OTHER                                                 " | tee -a ${LOGFILE}

      FTP_TGT_PATH=`echo ${TrgtFPTPath} | sed s/\(YYYYMMDD\|yyyymmdd\)/" ${sed_year}${sed_mnth}${sed_day} "/g`
      FTP_TGT_PATH=`echo ${TrgtFPTPath} | sed s/\(YYYYMM\|yyyymm\)/" ${sed_year}${sed_mnth} "/g`

      FTP_CONNCT=`egrep -i "^${HostName}\|" ${FTP_CONFIG}`
      FTPHOSTNAME=`echo ${FTP_CONNCT} | awk -F'|' '{print $2}'`
      FTPUSER=`echo ${FTP_CONNCT} | awk -F'|' '{print $3}'`
      FTPPASS=`echo ${FTP_CONNCT} | awk -F'|' '{print $4}'`

      echo "mkdir ${FTP_TGT_PATH}" > ${FileTempA}
      echo "chmod 777 ${FTP_TGT_PATH}" >> ${FileTempA}
      echo "cd ${FTP_TGT_PATH}" >> ${FileTempA}
      echo "cd ${FTP_TGT_PATH}" > ${FileTempB}
      echo "cd ${FTP_TGT_PATH}" > ${FileTempC}
      echo "cd ${FTP_TGT_PATH}" > ${FileTempD}
      echo "lcd ${S_Path}" >> ${FileTempA}

      PUT_FILE=""
      numb_file=0
      for Fname in $(echo "${ListFullFileName}")
      do
          ORI_FileName=$(basename ${Fname})
          #S_FileName=$(basename ${Fname})
          S_FileName=$(FuncRandomTmpFileName 2)
          echo "put ${ORI_FileName} ${S_FileName}" >> ${FileTempA}
          echo "rename ${S_FileName} ${ORI_FileName}" >> ${FileTempC}
          echo "ls -l ${ORI_FileName}" >> ${FileTempD}
	        echo "chmod 664 ${S_FileName}" >> ${FileTempA}
          if [ "$SSH_MODE" = "enable" ]
          then
              echo "ls -l ${S_FileName}" >> ${FileTempB}
          else
              echo "dir ${S_FileName}" >> ${FileTempB}
          fi
          ftp_source_disp="${S_FileName},${ftp_source_disp}"
          numb_file=`echo ${numb_file:-0} + 1|bc`

          if ! [ -f ${S_Path}/${ORI_FileName} ]
          then
              iecho "ERR: File \"${Fname}\" does not exist!!"
              Func_ErrorExit 2615
          fi
      done

      ftp_source_disp=$(echo "${ftp_source_disp}"|awk '{print substr($0,1,45)}')

      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "Get Parameter                                                              " | tee -a ${LOGFILE}
      iecho "Destination FTP   : ${FTPHOSTNAME}                                         " | tee -a ${LOGFILE}
      iecho "FTP Source File   : ${ftp_source_disp}..." | tee -a ${LOGFILE}
      iecho "FTP Source Path   : ${S_Path}                                              " | tee -a ${LOGFILE}
      iecho "Destination Path  : ${FTP_TGT_PATH}                                        " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

      FTP_CMD=`cat ${FileTempA}`
      FTP_CMD_CHK=`cat ${FileTempB}`

    #  echo "FTP_CMD : $FTP_CMD"
    #  echo "FTP_CMD_CHK : $FTP_CMD_CHK"

      LOG_FTP="${OutboundLogPath}/Outbound_FTP_${PROCESS_NAME}_$list_transf.log"

      if [ "$SSH_MODE" = "enable" ]
      then
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
        iecho "calling ${MasterFtp} for transfer file."
        . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP}" -ssh "${SSH_MODE}"
      else
        . ${MasterFtp} -c "${FTP_CMD}" -h "${FTPHOSTNAME}" -u "${FTPUSER}" -p "${FTPPASS}" -lf "${LOG_FTP}"
      fi

      RETURN_CODE=$?

      if [ ${RETURN_CODE} -ne 0 ]
      then
          TRANSFER_RESULT=${RETURN_CODE}
          iecho "ERR: FTP File incompleted! "| tee -a ${LOGFILE}
          while read Line
          do
              iecho "${Line}"   | tee -a ${LOGFILE}
          done<${LOG_FTP}
        Func_ErrorExit
      fi
    fi

  done

  #Update Transfer Success
  if [ ${TRANSFER_RESULT} -eq 0 ]
  then

    Func_Check_Ftp_Status
    if [ "$list_transf" = "OTHER" ] && [ -s ${FileTempC} ]
    then
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        # Add this function for backup or remove existing FTP files
        Func_Manage_Existing_Ftp_File opt1
        Func_Rename_Ftp_TempFile
    fi

    FileTempA="${OutboundLogPath}/Outbound_FTP_STATUS_${PROCESS_NAME}.tmp"

    # G-Able by Suebsakul.A 2020-12-07
    # Update CTLFW_SYSTEM_FILE_EXTRACT LOADSTATUS  = 2
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=$SQL_EXEC_CTLFW_EXPORT_CONSUMED

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "$SQLcmd" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ]
    then
        iecho "ERR: Can't Update Status System File Extract "| tee -a ${LOGFILE}
        Func_ErrorExit 100525
    fi

    Func_Loading_Display_Summary ${numb_file}

    if [ $? -ne 0 ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      Func_ErrorExit 3007
    else
        Func_FTP_Complete
        if [ $? -ne 0 ]
        then
            iecho "ERR: Can't Update Status Process Done "| tee -a ${LOGFILE}
            Func_ErrorExit 100525
        fi
    fi

  fi

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  echo "" | tee -a ${LOGFILE}
  rm -f ${LogTemp}

# Comment by G-Able
# return ${RETURN_CODE}
exit ${RETURN_CODE}
