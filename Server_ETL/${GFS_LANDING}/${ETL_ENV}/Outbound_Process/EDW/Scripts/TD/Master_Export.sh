#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Master_Export.sh
# DESCRIPTION      :
# AUTHOR           : Panitan Patrayunyong
# CREATED DATE     : 19/06/2007
# USAGE            : s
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
# 2015-02-11 : SumetS.  - Change "rm -rf" to "rm -f" and check input parameter isn't '/'
# 2016-09-05 : Sunisa N. - Add step to check outbound registration and outbound expire before execute
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


## ======= Define Variables ======= ##
PROCESS_NAME=$1

PROGNAME=`basename $0`

export TOTAL_ROWS_INPUT=0
export TOTAL_ROWS_INSERT=0
export TOTAL_ROWS_UPDATE=0
export TOTAL_ROWS_DELETE=0
export TOTAL_ROWS_MERGE=0


## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Master_Export.sh -pn <process_name> [-bd <business_date> -ck 0]"
  echo "option:"
  echo "   -pn : Process Name      REQUIRED"
  echo "   -bd : Business Date     FORMAT  : YYYYMMDD"
  echo "                           Default : Get from control framework"
  echo "   -fd : Output file format date  0 : Bussiness Date + Export File Flag from control framework"
  echo "                      Another value : Current Process Date"
  echo "                      Default       : 0"
  echo "   -ck : Check Load Status of Source PDM?     0             : No"
  echo "                                              Another value : Yes"
  echo "                                              Default       : Yes"
  echo "   -ur : Database User name (Optional)"
  echo "   -pw : Database Password  (Optional)"
}

ChkParam()
{
  if [ $# -gt 0 ] ; then
    index=1
    while [ ${index} -le $# ]
    do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-pn" ) eval "PROCESS_NAME=\${$index}"                   ; let index=index+1 ;;
        "-bd" ) eval "BUSINESS_DATE=\${$index}"                  ; let index=index+1 ;;
        "-fd" ) eval "FILE_DATE_FROM=\${$index}"      				 ; let index=index+1 ;;
        "-ur" ) eval "SEUSER=\${$index}"      									 ; let index=index+1 ;;
      	"-pw" ) eval "SEPWD=\${$index}"       									 ; let index=index+1 ;;
				"-ck" ) eval "C_FLAG=\${$index}"                         ; let index=index+1 ;;
            * ) Usage                                            ; Func_ErrorExit 3001 ;;
      esac
    done
    
    if ! [ ${PROCESS_NAME} ]; then
      echo "ERR: Process name is missing."
      Func_ErrorExit 3002
    fi    
    
    if ! [ ${FILE_DATE_FROM} ]; then
      FILE_DATE_FROM=0
    fi
    
    if ! [ ${C_FLAG} ]; then
      C_FLAG=1
    fi

  else
    Usage
    Func_ErrorExit 3001
  fi

}
Func_CalDate()
{
  OYEAR=${BYEAR}
  OMONTH=${BMONTH}
  IncNum=$1
  num_mnth=`expr ${BMONTH} + 0`
  case ${num_mnth} in
    1|3|5|7|8|10|12) END_OF_MONTH=31;;
    4|6|9|11) END_OF_MONTH=30;;
    2)
      if [ `expr ${BYEAR} % 4` -eq 0 ]; then                        
       END_OF_MONTH=29    
      else        
       END_OF_MONTH=28
      fi
    ;;
  esac
  let ODATE=${BDATE}+${IncNum}-1  
  if [ ${ODATE} -gt ${END_OF_MONTH} ]
  then
     let ODATE=${ODATE}-${END_OF_MONTH} 
     ODATE=`printf "%02d" $ODATE`  
     let OMONTH=${BMONTH}+1
     if [ ${OMONTH} -gt 12 ]
     then
        OMONTH=01
        OYEAR=${BYEAR}+1
     else
        OMONTH=`printf "%02d" ${OMONTH}`  
     fi
  else
     ODATE=`printf "%02d" $ODATE`   
  fi   
}      
#********************************************************************************
# Function Name       : Func_Export_Outbound
# Function Description: Load Data To Semantic Layer Table
# Parameter           : No
#********************************************************************************
Func_Export_Outbound() {

   iecho "INF: Start Export Outbound (${TABLE_NAME})." | tee -a ${LOGFILE}

   iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}	 	   

  FileTemp=${TempPath}/OutboundFilename.`date +%Y%m%d%H%M%S`.$$.$RANDOM
  FileTempA=${TempPath}/Obf_.`date +%Y%m%d%H%M%S`.$$.$RANDOM 

	#. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT FILE_ID AS '',BUSINESSDATEKEY AS '' FROM ${CTLVWDB}.CTLFW_FILE_PROCESS WHERE PROCESS_NAME ='${PROCESS_NAME}';"  -ef ${FileTemp} -lf /dev/null #${OutboundLogPath}/Export_${TABLE_NAME}.log  
	
  # . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT CTL_ID AS '', FILE_ID AS '' FROM ${CTLVWDB}.CTLFW_FILE_PROCESS WHERE PROCESS_NAME ='${PROCESS_NAME}';"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

  # G-Able by Suebsakul.A 2020-08-30 
  # Load variable for dynamic sql
  #. ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

  SQLcmd=${SQL_Get_CTL_ID_and_FILE_ID}

	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

		CTL_ID=`awk '{print $1}'  ${FileTemp} `
		FILE_ID=`awk '{print $2}'  ${FileTemp} `

    # sSQL="SELECT CAST(TRIM(SRC.PATHNAME)||TRIM(SSF.QUEUENAME) AS VARCHAR(100)) AS '', CAST(TRIM(SSF.DATA_FILENAME)||TRIM(SSF.DATAFILESUFFIX) AS VARCHAR(100)) AS '', SSF.EXPORTFILEFLAG AS '' FROM ${CTLVWDB}.CTLFW_SYSTEM_FILE SSF INNER JOIN ${CTLVWDB}.CTLFW_SYSTEM SRC ON SSF.CTL_ID = SRC.CTL_ID CROSS JOIN ${CTLVWDB}.CTLFW_BUSINESSDATE BDTE WHERE BDTE.BUSINESSDATEKEY = ${BUSINESS_DATEKEY} AND SSF.FILE_ID = ${FILE_ID} AND SSF.CTL_ID = '${CTL_ID}';"

    sSQL="SELECT CAST(TRIM(SRC.PATHNAME)||TRIM(SSF.QUEUENAME) AS VARCHAR(100)) AS '', CAST(TRIM(SSF.DATA_FILENAME)||TRIM(SSF.DATAFILESUFFIX) AS VARCHAR(100)) AS '', SSF.EXPORTFILEFLAG AS '' FROM ${CTLVWDB}.CTLFW_SYSTEM_FILE SSF INNER JOIN ${CTLVWDB}.CTLFW_SYSTEM SRC ON SSF.CTL_ID = SRC.CTL_ID CROSS JOIN ${CTLVWDB}.CTLFW_BUSINESSDATE BDTE WHERE BDTE.BUSINESSDATEKEY = ${BUSINESS_DATEKEY} AND SSF.FILE_ID = ${FILE_ID} AND SSF.CTL_ID = '${CTL_ID}';"
    
  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${sSQL}"  -ef "${FileTemp}" -lf "${FileTempA}"
###echo ${sSQL}

  PathName=`awk '{print $1}'  ${FileTemp}`
  FileName=`awk '{print $2}'  ${FileTemp}`
  ExpFileFlag=`awk '{print $3}'  ${FileTemp}`
  if [ ${FILE_DATE_FROM} -ne 0 ]
  then
     OYEAR=`date '+%Y'`
     OMONTH=`date '+%m'`
     ODATE=`date '+%d'`
  else
     Func_CalDate ${ExpFileFlag}        
  fi   
  PathName=`echo ${PathName} |sed s/YYYY/${OYEAR}/g`
  PathName=`echo ${PathName} |sed s/MM/${OMONTH}/g`
  PathName=`echo ${PathName} |sed s/DD/${ODATE}/g`
  FileName=`echo ${FileName} |sed s/YYYY/${OYEAR}/g`
  FileName=`echo ${FileName} |sed s/MM/${OMONTH}/g`
  FileName=`echo ${FileName} |sed s/DD/${ODATE}/g`

echo ${FileName} = $PathName
  
###exit 1
#echo ${FileName} = $PathName
  mkdir -p ${PathName}
  iecho  "INF: Output File ${PathName}${FileName}"  | tee -a ${LOGFILE}

  rm -f ${FileTemp}
  rm -f ${FileTempA}
# 2008-05-16 : Heineken modify parameter user
	 if ! [ ${SEUSER} ] && ! [ ${SEPWD} ]; then
	 		. ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf ${OutboundPath}/Export_${TABLE_NAME}.sql -ef ${PathName}${FileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log	 		
	 else
      . ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf ${OutboundPath}/Export_${TABLE_NAME}.sql -ef ${PathName}${FileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log -ur ${SEUSER} -pw ${SEPWD}
   fi
   RETURN_CODE=$?
   TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
}

#********************************************************************************
# Function Name        : Func_Write_Control_File
# Function Description : Write control file for export completed.
# Parameter            : No
#********************************************************************************

Func_Write_Control_File()
{
  FileTemp=${TempPath}/OutboundFilename.`date +%Y%m%d%H%M%S`.$$.$RANDOM
  FileTempA=${TempPath}/Obf_.`date +%Y%m%d%H%M%S`.$$.$RANDOM 

  sSQL="SELECT CAST(TRIM(SRC.PATHNAME)||TRIM(SSF.QUEUENAME) AS VARCHAR(100)) AS '', CAST(TRIM(SSF.DATA_FILENAME)||TRIM(SSF.CTLFILESUFFIX) AS VARCHAR(100)) AS '' FROM ${CTLVWDB}.CTLFW_SYSTEM_FILE SSF INNER JOIN ${CTLVWDB}.CTLFW_SYSTEM SRC ON SSF.CTL_ID = SRC.CTL_ID CROSS JOIN ${CTLVWDB}.CTLFW_BUSINESSDATE BDTE WHERE BDTE.BUSINESSDATEKEY = ${BUSINESS_DATEKEY} AND SSF.FILE_ID = ${FILE_ID} AND SSF.CTL_ID = '${CTL_ID}';"
  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${sSQL}"  -ef "${FileTemp}" -lf "${FileTempA}"
  PathName=`awk '{print $1}'  ${FileTemp}`
  FileName=`awk '{print $2}'  ${FileTemp}`
  PathName=`echo ${PathName} |sed s/YYYY/${OYEAR}/g`
  PathName=`echo ${PathName} |sed s/MM/${OMONTH}/g`
  PathName=`echo ${PathName} |sed s/DD/${ODATE}/g`

  FileName=`echo ${FileName} |sed s/YYYY/${OYEAR}/g`
  FileName=`echo ${FileName} |sed s/MM/${OMONTH}/g`
  FileName=`echo ${FileName} |sed s/DD/${ODATE}/g`
  echo 'Records Outboud :'${TOTAL_ROWS_INSERT} > ${PathName}${FileName}
  iecho "INF: Control log file was ${PathName}${FileName}" | tee -a ${LOGFILE}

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
  iecho "+                          Master_Export.sh                               +" | tee -a ${LOGFILE}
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
Func_Loading_Display_Summary() {

  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "SUMMARY    "                                                                 | tee -a ${LOGFILE}
  iecho "Total Rows Export OutBound     : ${TOTAL_ROWS_INSERT}"                                 | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

}

#********************************************************************************
# Function Name        : Func_Check_PDM
# Function Description : Check if PDM is loaded or not.
# Parameter            : No
#********************************************************************************
Func_Check_PDM()
{
	#FileTemp="${LogFilePath}/Semantic_PDM_${TABLE_NAME}.tmp"
	FileTemp="${OutboundLogPath}/Outbound_PDM_${TABLE_NAME}.tmp"

  . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "EXEC ${CTLMCDB}.CTLFW_AllLoadedFor_Semantic('${Tmp_Var}',date'${BUSINESS_DATE}');" -ef "${FileTemp}" -lf "${TempDBLog}"
	sleep 1

	if [ $? -eq 0 ]
	then
		Result=`fgrep ${Tmp_Var} ${FileTemp} | awk '{print $1}'`

		if [ ${Result} ]
		then      
			rm -f ${FileTemp}
		else
			iecho "ERR: Source file status is not loaded. (${Tmp_Var})                          " | tee -a ${LOGFILE}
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
# Function Name        : Func_ExportOutbound_Complete
# Function Description : Update semantic status is complete.
# Parameter            : No
#********************************************************************************
Func_ExportOutbound_Complete()
{
   iecho "INF: Register update process status done." | tee -a ${LOGFILE}
   
   . ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Transform_Complete('${PROCESS_NAME}',${PROCESS_ID},Session,'${TABLE_NAME}','${TXVDB}',${TOTAL_ROWS_INPUT},${TOTAL_ROWS_INSERT},${TOTAL_ROWS_UPDATE},${TOTAL_ROWS_DELETE},${TOTAL_ROWS_MERGE},date,time,1);" -lf "${LogTemp}"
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
    FileTemp="${OutboundLogPath}/Outbound_Expr_${TABLE_NAME}.tmp"

    . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "SELECT 'X' AS CHK,ACTIVE_FLAG,COALESCE(OWNER_EMAIL,'NoDef'),FILENAME
                                                                     FROM ${CTLVRDB}.CTLFW_SYSTEM_FILE_OWNER 
                                                                     WHERE PROCESS_NAME='${PROCESS_NAME}';" -ef "${FileTemp}" -lf "${TempDBLog}"
    if [ $? -ne 0 ]
    then
      iecho "ERR: Check outbound expire fail" | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 1
    fi

    actvflag=`awk '($1=="X") {print $2}' ${FileTemp}`
    ownrmail=`awk '($1=="X") {print $3}' ${FileTemp}`
    outbfile=`awk '($1=="X") {print $4}' ${FileTemp}`

    if [ "z${ownrmail}" == "z" ]
    then
      iecho "ERR: The outbound file owner don't registerd in CTLFW_SYSTEM_FILE_OWNER      " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 1
    elif [ "z${actvflag}" == "zN" ]
    then
      iecho "WRN: The Outbound file ${outbfile} was expired                               " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 0
    fi

}
#=========================================Main Program=========================================

ChkParam $@ # -- Check input parameter

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.tmp"
TempDBLog="${OutboundLogPath}/Outbound_bteq_log_${PROCESS_NAME}.tmp"

Func_Display_Header

Func_Get_TableName_Step "${PROCESS_NAME}"
if [ $? -ne 0 ]
then
	iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
	Func_ErrorExit 3008
fi

FileTempA="${OutboundLogPath}/Outbound_BD_${TABLE_NAME}.tmp"
. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT BUSINESSDATE(TITLE '') FROM ${CTLVWDB}.CTLFW_BUSINESSDATE WHERE BUSINESSDATEKEY = (SELECT BUSINESSDATEKEY FROM ${CTLVWDB}.CTLFW_PROCESS_ID WHERE PROCESS_NAME = '${PROCESS_NAME}');" -ef "${FileTempA}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
	Func_ErrorExit 3003
fi

CURRRENT_BD=`cat ${FileTempA} | awk '{print $1}'`
rm -f ${FileTempA}

if ! [ ${BUSINESS_DATE} ]
then
	Func_Set_Process_ID "${PROCESS_NAME}"
#	echo ${BUSINESSDATE}
	if [ $? -ne 0 ]
	then
		Func_ErrorExit 3003
	fi
else
	Func_Set_Process_ID_Repair
fi

BUSINESS_DATE="${BYEAR}-${BMONTH}-${BDATE}"

num=`echo ${PROCESS_NAME} | wc -c`
num=`expr ${num} - 1`
num=`echo ${PROCESS_NAME} | cut -c${num}`

if test $num = M
then
	FileTempA="${OutboundLogPath}/Outbound_Check_${TABLE_NAME}.tmp"
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT (GREG_MTH_ID - 1) AS '', ((GREG_MTH_ID - 1) MOD 100)AS '',(GREG_MTH_ID - 2)AS '', ((GREG_MTH_ID - 2) MOD 100)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"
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
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
	BUSINESS_DATE=`cat ${FileTempA} | awk '{print $1}'`
	rm -f ${FileTempA}
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${PREV_G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
	PREV_BUSINESSDATE=`cat ${FileTempA} | awk '{print $1}'`
	rm -f ${FileTempA}
	
	 Byear=`echo ${BUSINESS_DATE} | cut -c1-4`
   Bmnth=`echo ${BUSINESS_DATE} | cut -c6-7`


	 num_mnth=`expr ${Bmnth} + 0`
 
      case $num_mnth in
        1|3|5|7|8|10|12) END_OF_MONTH=31;;
        4|6|9|11) END_OF_MONTH=30;;
        2)
          if [ `expr $Byear % 4` -eq 0 ]; then                        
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
	FileTempA="${LogFilePath}/Outbound_Check_${TABLE_NAME}.tmp"
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT (GREG_WK_ID - 1) AS '', ((GREG_WK_ID - 1) MOD 100)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"
	G_WEEK=`cat ${FileTempA} | awk '{print $1}'`
	week=`cat ${FileTempA} | awk '{print $2}'`
	rm -f ${FileTempA}
	if [ ${week} -eq 0 ]
	then
		G_WEEK=`expr ${G_WEEK} - 47`
	fi
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
	BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
	rm -f ${FileTempA}
	. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
	BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
	rm -f ${FileTempA}
	if ! [ ${BUSINESS_DATE_W2} ]
	then
		G_WEEK=`expr ${G_WEEK} - 1`
		. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
		BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
		rm -f ${FileTempA}
		. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
		BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
		rm -f ${FileTempA}
	fi
	if ! [ ${BUSINESS_DATE_W1} ]
	then
		G_WEEK=`expr ${G_WEEK} - 48`
		. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT GREG_DT_DT(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};" -ef "${FileTempA}" -lf "${LogTemp}"
		BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
		rm -f ${FileTempA}
	fi
	BUSINESS_DATE=${BUSINESS_DATE_W2}
fi

G_MNTH=`echo ${BUSINESS_DATE} | cut -c1-4,6-7`
G_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`

if test $num = C
then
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
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

if test ${C_FLAG} = 0
then
	iecho "INF: Skip checking loaded source files status.                     " | tee -a ${LOGFILE}
else
	iecho "INF: Checking loaded source files status.                          " | tee -a ${LOGFILE}
	#Func_Check_Semantic
	iecho "INF: All source files had been loaded.                             " | tee -a ${LOGFILE}
fi

#:- Call funtion to check outbound Expire register and Active Flag
Func_Check_Outbound_Expire

#BUSINESSDATE=${BUSINESS_DATE}

A="'${BUSINESS_DATE}'"

Func_Export_Outbound 


rm -f ${TempDBLog}

if [ ${RETURN_CODE} -eq 0 ]
then
  iecho "INF: Export Outbound (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}
  iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}

  Func_Write_Control_File
else
  iecho "ERR: Export Outbound (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
  iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
  
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3006
fi

Func_Loading_Display_Summary

Func_ExportOutbound_Complete

if [ $? -ne 0 ]
then
	iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
	Func_ErrorExit 3007
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
rm -f ${LogTemp}
return ${RETURN_CODE}
