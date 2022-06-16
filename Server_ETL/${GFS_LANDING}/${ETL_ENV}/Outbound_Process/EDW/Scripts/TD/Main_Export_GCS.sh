#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Main_Export_GCS.sh
# DESCRIPTION      :
# AUTHOR           : Sompol Sangatid
# CREATED DATE     : 29/04/2021
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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

umask 002
## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Main_Export_GCS.sh -pn <process_name> [-bd <business_date> -ck 0]"
  echo "option:"
  echo "   -pn  : Process Name      REQUIRED"
  echo "   -bd  : Business Date     FORMAT  : YYYYMMDD"
  echo "                            Default : Get from control framework"
  echo "   -ck  : Check Load Status of Source PDM?     0             : No"
  echo "                                               Another value : Yes"
  echo "                                               Default       : Yes"
#  echo "   -ur  : Database User name (Optional)"
#  echo "   -pw  : Database Password  (Optional)"
#  echo "   -ssh : enable|disable   Enable/Disable Secure File Transfer (Optional)"
#  echo "   -tf  : Transfer File Mode?                 0               : All"
#  echo "                                              1               : EDW (Nickel4)"
#  echo "                                              2               : OTHER"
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
# Function Name        : Func_Display_Header
# Function Description : Display header of process and show input parameter.
# Parameter            : No
#********************************************************************************
Func_Display_Header()
{
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "+                              M A I N                                    +" | tee -a ${LOGFILE}
  iecho "+                         Main_Export_GS.sh                               +" | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "Parameter                                                                  " | tee -a ${LOGFILE}
  iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
  iecho "Business Date     : ${BUSINESS_DATE:-"-"}                                       " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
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
    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT (GREG_MTH_ID - 1)AS '', MOD((GREG_MTH_ID - 1),100) AS '',(GREG_MTH_ID - 2)AS '', MOD((GREG_MTH_ID - 2),100)AS '' FROM ${DB_AGG}.GREG_DT WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"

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

    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(MAX(GREG_DT_DT),'YYYY-MM-DD') FROM ${DB_AGG}.GREG_DT WHERE GREG_MTH_ID = ${G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    . ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(MAX(GREG_DT_DT),'YYYY-MM-DD') FROM ${DB_AGG}.GREG_DT WHERE GREG_MTH_ID = ${PREV_G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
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


#########################################################################################
########    #                                                              #     ########
#        #                            Main Program                             #        #
########    #                                                              #     ########
#########################################################################################


    ChkParam $@ # -- Check input parameter
    LOGFILE="${ProcessLogPath}/${PROCESS_NAME}_gcs.log"

    LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.tmp"
    TempDBLog="${OutboundLogPath}/Outbound_bteq_log_${PROCESS_NAME}.tmp"

    #Start FTP Process
    #1. Find Control Identifier and File Identifier From Table CTLFW_File_Process for Search File Detail
    FileTempA="${OutboundLogPath}/Outbound_GCS_${PROCESS_NAME}.tmp"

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
    #Func_Check_Outbound_Expire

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
	
    cat ${FileTempA}
    ListFullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
    ListFullFileNameLog=`cat ${FileTempA} | awk '{print $2}'|sort -u`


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


    ### Clear File
    rm -f ${FileTempA}
    FileTempA="${OutboundLogPath}/Outbound_GCS_${PROCESS_NAME}.tmpA"

    TRANSFER_RESULT=0

    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "Transfer Destination Google Cloud Storage 	                              " | tee -a ${LOGFILE}
	
    # Authen GCS
    export BOTO_CONFIG=/usr/home/AEP/aepsrv1/.boto${HostName}
   

      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "Get Parameter                                                              " | tee -a ${LOGFILE}
      iecho "Destination GCS   : ${HostName}                                         " | tee -a ${LOGFILE}
      iecho "Source File       : ${ListFullFileName}                                 " | tee -a ${LOGFILE}
      iecho "Destination Path  : ${TrgtFPTPath}                                        " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}


      LOG_FTP="${OutboundLogPath}/Outbound_GCS_${PROCESS_NAME}.tmp"
      iecho "Uploading...  ${ListFullFileName} " | tee -a ${LOGFILE}	  
      gsutil cp ${ListFullFileName} gs:/${TrgtFPTPath}
	    
      RETURN_CODE=$?
      	  
      if [ ${RETURN_CODE} -ne 0 ]
      then
          TRANSFER_RESULT=${RETURN_CODE}
          iecho "ERR: Upload File incompleted! "| tee -a ${LOGFILE}
          Func_ErrorExit
      else  
	      iecho "Upload completed  ${ListFullFileName} " | tee -a ${LOGFILE}	  
      fi

      iecho "Uploading...  ${ListFullFileNameLog} " | tee -a ${LOGFILE}	  
      gsutil cp ${ListFullFileNameLog} gs:/${TrgtFPTPath}
	    
      RETURN_CODE=$?
      
      if [ ${RETURN_CODE} -ne 0 ]
      then
          TRANSFER_RESULT=${RETURN_CODE}
          iecho "ERR: Upload File incompleted! "| tee -a ${LOGFILE}
          Func_ErrorExit
      else  
	      iecho "Upload completed  ${ListFullFileNameLog} " | tee -a ${LOGFILE}
      fi


  #Update Transfer Success
  if [ ${TRANSFER_RESULT} -eq 0 ]
  then

    #Func_Check_Ftp_Status

    FileTempA="${OutboundLogPath}/Outbound_GCS_${PROCESS_NAME}.tmp"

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


  fi

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  echo "" | tee -a ${LOGFILE}
  rm -f ${LogTemp}

# Comment by G-Able
# return ${RETURN_CODE}
exit ${RETURN_CODE}
