#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Mast_ftp.sh
# DESCRIPTION      :
# AUTHOR           : Naruebet Hanrak
# CREATED DATE     : 08/06/2009
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY       :
#                1/Nov/2010 Added -ssh for sftp support, require to setup authorized_keys
#                required parameter are
#                -h     Host Name
#                -u     user Name
#                -c     command
#                -lf    Log file
#                -ssh   enable|disable  ( Enable or disable transfer using ssh via sftp
# 2013-07-10  : SoonthornV. - add exclude words 'byte' in error log checking.
# 2020-12-10  : Suebsaukul.a Change ftp to sfter migration to AEP Zone
# 2020-12-28  : Suebsaukul.a don't require password because trust key between server to server
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Mast_ftp.sh -h <host_name> -u <User_Name> -p <PassWord> -c <command> -lf <Log_File> -ssh <enable|disable>"
  echo "option:"
  echo "   -h : Host Name                  REQUIRED"
  echo "   -u : User Name                  REQUIRED"
  echo "   -p : PassWord                   REQUIRED"
  echo "   -c : Command FTP                REQUIRED"
  echo "        Exam: cd <Target Path>"
  echo "              lcd <Source Path>"
  echo "              put/mput <File Name>"
  echo "              ls <File Name>"
  echo "   -lf : Log File                  REQUIRED"
  echo "  -ssh : <enable|disable>          REQUIRED"
  echo "         enable : enable secure file transfer"
  echo "         disable : disable secure file transfer"
}


CALL_FTP()
{

ftp -v -n "${HOST_NAME}" << cmd
user ${USER_NAME} ${PASS_WORD}
${CMD_FTP}
quit
cmd

}

CALL_SFTP()
{

# don't require password because trust key between server to server
# sshpass -p "aepsrv1" sftp -o StrictHostKeyChecking=no "${USER_NAME}@${HOST_NAME}" << cmd               

sftp -o StrictHostKeyChecking=no "${USER_NAME}@${HOST_NAME}" << cmd               

${CMD_FTP}
quit
cmd

}

## ======= End Of Defining Functions ======= ##

### 1. Check Input Parameter ###

numb=$#
CMD_FTP=$2

if [ $# -gt 0 ] ; then
    index=1
    while [ ${index} -le ${numb} ]
    do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-h" ) eval "HOST_NAME=\${$index}"                  ; let index=index+1 ;;
        "-u" ) eval "USER_NAME=\${$index}"                  ; let index=index+1 ;;
        "-p" ) eval "PASS_WORD=\${$index}"                   ; let index=index+1 ;;
       "-lf" ) eval "LOG_FILE=\${$index}"                  ; let index=index+1 ;;
       "-ssh" ) eval "SSH_MODE=\${$index}"                  ; let index=index+1 ;;
#           * ) Usage                                       ; Func_ErrorExit 3001 ;;
    esac
  done
else
    if ! [ ${HOST_NAME} ] || ! [ ${USER_NAME} ] || ! [ ${PASS_WORD} ]|| ! [ ${LOG_FILE} || ! [ SSH_MODE ] ]
    then
        Usage
        Func_ErrorExit 3001
    fi
fi

#########################################################################################
#                                 MAIN PROGRAM
#########################################################################################
#
#echo "numb=$numb"
# echo "CMD_FTP=$CMD_FTP"
# echo "HOST_NAME=$HOST_NAME"
# echo "USER_NAME=$USER_NAME"
# echo "PASS_WORD=$PASS_WORD"
# echo "LOG_FILE=$LOG_FILE"
# echo "SSH_MODE=$SSH_MODE"
# echo "LOG_FILE=$LOG_FILE"


echo "..........................................................................."
echo "G-Able Simulate to Test Environment"
#HOST_NAME=Nickel4.tac.co.th
#USER_NAME=batchdw
echo "HOST_NAME=$HOST_NAME"
echo "USER_NAME=$USER_NAME"
echo "SSH_MODE=$SSH_MODE"
echo "LOG_FILE=$LOG_FILE"
echo "..........................................................................."
sleep 5

### 2. Call Ftp Function ###
rm -f ${LOG_FILE}
if [ "$SSH_MODE" = "enable" ]
then
CALL_SFTP >${LOG_FILE} 2>&1        #-ssh = enable using sftp as file transfer 
else
CALL_FTP >${LOG_FILE} 2>&1         #-ssh = disable using ftp as file transfer
fi

ErrorCodeLost=`echo "^202 |^332 |^421 |^426 |^450 |^451 |^500 |^501 |^503 |^530 |^553 |^666 |^777 |^999"`

#Check completion of  transferring
#nsuccess=0
FTPERROR=`egrep "${ErrorCodeLost}" ${LOG_FILE}| egrep -v 'byte'| awk '{print $1}'`
#FTPERROR=`egrep "^[0-9]" ${LOG_FILE}|awk '{print $1}'`
FTPERROR=${FTPERROR:-0}


return ${FTPERROR}
