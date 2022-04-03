#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       : Nuttapol Triratanakulcharas
# CREATED DATE : 22/08/2007
# USAGE        : Master_Set_Businessdate.sh <businessdatekey>
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 28/12/2007
# CHANGES          : Process log shows result before and after set businessdate
# 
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

##### Get Configuration for vertica
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

##### Define Variables #####
export DEBUG_STEP=0
PROGNAME=`basename $0`


##### Define Functions #####
echo "${TDENV}"
Usage()
{
  echo "usage: ksh Master_Set_Businessdate.sh <businessdatekey>\n"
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
# Function Name        : Func_Set_Businessdate
# Function Description : Set businessdate for specified businessdatekey.
# Parameter            : BUSINESSDATEKEY
#********************************************************************************
Func_Set_Businessdate()
{
FileTemp="${LogFilePath}/ChkBDJobDone_${BUSINESSDATEKEY}.tmp"

#. ${MasterBteq} -md command -cm "SELECT PROCESSINGFLAG (TITLE ''),PREVBUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD'),BUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD'),NEXTBUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD') FROM ${CTLVWDB}.CTLFW_BUSINESSDATE WHERE BUSINESSDATEKEY = ${BUSINESSDATEKEY};" -ef "${FileTemp}" -lf "${LogTemp}"

SQLcmd=${SQL_GET_BEFORE_BUSINESS_KEY_DATE}
. ${MasterBteq} -md command -cm "${SQLcmd}" -ef "${FileTemp}" -lf "${LogTemp}"

ProcessingFlag=`cat ${FileTemp} | awk '{print $1}'`
BF_PV_BD=`cat ${FileTemp} | awk '{print $2}'`
BF_CR_BD=`cat ${FileTemp} | awk '{print $3}'`
BF_NX_BD=`cat ${FileTemp} | awk '{print $4}'`
if [ ${ProcessingFlag} -ne 1 ]
then
  rm -f ${FileTemp}
  iecho "ERR: Processing for the previous business date is NOT COMPLETE.                              " | tee -a ${LOGFILE}
  iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                                     " | tee -a ${LOGFILE}
  Func_ErrorExit
else
  rm -f ${FileTemp}


  #. ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Set_Businessdate('${BUSINESSDATEKEY}');" -lf "${LogTemp}"

  SQLcmd=${SQL_EXEC_CTLFW_Set_Businessdate}
  . ${MasterBteq} -md command -cm "${SQLcmd}" -lf "${LogTemp}"

  if [ $? -ne 0 ]
  then
    iecho "ERR: Setting businessdate in control framework for businessdatekey ${BUSINESSDATEKEY} FAILED!" | tee -a ${LOGFILE}
    iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                                     " | tee -a ${LOGFILE}
    Func_ErrorExit
  else

    #. ${MasterBteq} -md command -cm "SELECT PREVBUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD'),BUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD'),NEXTBUSINESSDATE (TITLE '') (FORMAT 'YYYY-MM-DD') FROM ${CTLVWDB}.CTLFW_BUSINESSDATE WHERE BUSINESSDATEKEY = ${BUSINESSDATEKEY};" -ef "${FileTemp}" -lf "${LogTemp}"

    SQLcmd=${SQL_GET_AFTER_BUSINESS_KEY_DATE}
    . ${MasterBteq} -md command -cm "${SQLcmd}" -ef "${FileTemp}" -lf "${LogTemp}"    

    AF_PV_BD=`cat ${FileTemp} | awk '{print $1}'`
    AF_CR_BD=`cat ${FileTemp} | awk '{print $2}'`
    AF_NX_BD=`cat ${FileTemp} | awk '{print $3}'`
    rm -f ${FileTemp}

    BUSINESSDATE=`echo ${AF_CR_BD} |cut -c1-4,6-7,9-10`
    ControlMFile=${ControlMLogPath}/BUSINESSDATE_${BUSINESSDATEKEY}_${BUSINESSDATE}.LOG
    echo ${BUSINESSDATE} > ${ControlMFile}

    iecho "INF: Setting businessdate in control framework for businessdatekey ${BUSINESSDATEKEY} DONE!  " | tee -a ${LOGFILE}
    iecho "INF: Control-M watcher file is (${ControlMFile})." | tee -a ${LOGFILE}
    iecho "         +--------------+--------------+--------------+                                       " | tee -a ${LOGFILE}
    iecho "         |   CURRENT    |   PREVIOUS   |     NEXT     |                                       " | tee -a ${LOGFILE}
    iecho "         +--------------+--------------+--------------+                                       " | tee -a ${LOGFILE}
    iecho "  BEFORE |  ${BF_CR_BD}  |  ${BF_PV_BD}  |  ${BF_NX_BD}  |                                    " | tee -a ${LOGFILE}
    iecho "  AFTER  |  ${AF_CR_BD}  |  ${AF_PV_BD}  |  ${AF_NX_BD}  |                                    " | tee -a ${LOGFILE}
    iecho "         +--------------+--------------+--------------+                                       " | tee -a ${LOGFILE}
    
    iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                                      " | tee -a ${LOGFILE}

  fi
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
  iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                   " | tee ${LOGFILE}
  iecho "+                       M A I N                        +                   " | tee -a ${LOGFILE}
  iecho "+              Master_Set_Businessdate.sh              +                   " | tee -a ${LOGFILE}
  iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                   " | tee -a ${LOGFILE}
  iecho "Parameter                                                                  " | tee -a ${LOGFILE}
  iecho "BUSINESSDATEKEY  : ${BUSINESSDATEKEY}                                      " | tee -a ${LOGFILE}
  iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++                   " | tee -a ${LOGFILE}
  iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
}


#=========================================Main Program===========================================

ChkParam $@   # Check input parameter
BUSINESSDATEKEY=$1

LOGFILE=${ProcessLogPath}/SetBusinessdate_${BUSINESSDATEKEY}.log
LogTemp=${LogFilePath}/SetBusinessdate_${BUSINESSDATEKEY}.tmp

Func_Display_Header
Func_Set_Businessdate ${BUSINESSDATEKEY}
