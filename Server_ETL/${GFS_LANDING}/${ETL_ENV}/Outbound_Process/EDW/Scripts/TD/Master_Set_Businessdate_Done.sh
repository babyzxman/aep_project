#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       : Nuttapol Triratanakulcharas
# CREATED DATE : 22/08/2007
# USAGE        : Master_Set_Businessdate_Done.sh <businessdatekey>
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# UPDATED BY       : Wachiraporn S.
# UPDATED DATE     : 16/03/2015
# CHANGES          : Modfify rm -rf to rm -f and verify variable must not / or //
#
##################################################################################################

##### Get Varible Parameter #####
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

##### Define Variables #####
export DEBUG_STEP=0
PROGNAME=`basename $0`

##### Define Functions #####

Usage()
{
  echo "usage: ksh Master_Set_Businessdate_Done.sh <businessdatekey>\n"
}

ChkParam()
{
  if [ $# -ne 1 ]
  then
    Usage
    Func_ErrorExit
  fi
}

# G-Able by Suebsakul.A 2020-08-31
# Load variable for dynamic sql
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

#********************************************************************************
# Function Name        : Func_Set_Businessdate_Done
# Function Description : Set businessdate for specified businessdatekey.
# Parameter            : BUSINESSDATEKEY
#********************************************************************************
Func_Set_Businessdate_Done() 
{
# . ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Businessdate_ProcOver('${BUSINESSDATEKEY}');" -lf "${LogTemp}"

SQLcmd=${SQL_EXEC_CTLFW_Businessdate_ProcOver}
. ${MasterBteq} -md command -cm "${SQLcmd}" -lf "${LogTemp}"

if [ $? -ne 0 ]
then
  iecho "ERR: Setting businessdate in control framework for businessdatekey ${BUSINESSDATEKEY} FAILED!" | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++                  " | tee -a ${LOGFILE}
  Func_ErrorExit
else
  iecho "INF: Setting businessdate in control framework for businessdatekey ${BUSINESSDATEKEY} DONE!  " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++                  " | tee -a ${LOGFILE}
fi
rm -f ${LogTemp}
}

#********************************************************************************
# Function Name        : Func_Display_Header
# Function Description : Display header of process and show input parameter.
# Parameter            : --- none ---
#********************************************************************************
Func_Display_Header()
{
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee ${LOGFILE}
  iecho "+                                M A I N                                  +" | tee -a ${LOGFILE}
  iecho "+                     Master_Set_Businessdate_Done.sh                     +" | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "Parameter                                                                  " | tee -a ${LOGFILE}
  iecho "BUSINESSDATEKEY  : ${BUSINESSDATEKEY}                                      " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
  iecho "INF: Process Log File is (${LOGFILE}).                                     " | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Check_Job_Done
# Function Description : Check if processes with specified businessdatekey are done.
# Parameter            : BUSINESSDATEKEY
#********************************************************************************
Func_Check_Job_Done()
{
FileTemp="${LogFilePath}/ChkBDJobDone_${BUSINESSDATEKEY}.tmp"
. ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_IsProcess_Done('${BUSINESSDATEKEY}');" -ef "${FileTemp}" -lf "${LogTemp}"
if [ $? -ne 0 ]
then
  iecho "ERR: Checking process FAILED!                                                                " | tee -a ${LOGFILE}
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++                  " | tee -a ${LOGFILE}
  Func_ErrorExit
else
  Result=`cat ${FileTemp} | awk '{print $1}'`
  if test -n ${Result}
  then     
    rm -f ${FileTemp}
  else
    iecho "ERR: Some process of businessdatekey ${BUSINESSDATEKEY} is not done.                       " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++                " | tee -a ${LOGFILE}
    rm -f ${FileTemp}
    Func_ErrorExit
  fi
fi
}


#=========================================Main Program===========================================

ChkParam $@   # Check input parameter
BUSINESSDATEKEY=$1

LOGFILE=${ProcessLogPath}/SetBusinessdateDone_${BUSINESSDATEKEY}.log
LogTemp=${LogFilePath}/SetBusinessdateDone_${BUSINESSDATEKEY}.tmp

Func_Display_Header
#Func_Check_Job_Done
Func_Set_Businessdate_Done ${BUSINESSDATEKEY}
