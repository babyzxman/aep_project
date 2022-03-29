#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_MailLog_Control.ksh
# Parameter      : Calling Script name
# Description    : Capture process status into file
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_MailLog_Control.ksh <SCRIPT_NAME>
##########################################################################################

#*****************************************************************************************
#  Project veriable
#*****************************************************************************************
PROJECT_CODE='OLAP'
PROJECT_PATH='/usr/home/AEP/aepsrv/OLAP'

#*****************************************************************************************
#  Include configuration file and helper function
#*****************************************************************************************
. ${PROJECT_PATH}/config/Ebiz_${PROJECT_CODE}_Global_Environment.ksh

export MAIL_LOG_PATH="${PATH_TEMP}/MailLog_Control"

export EXEC_SCRIPT_NAME
export MAIL_SESSION
export MAIL_LOG_FILE

if [[ ! -d ${MAIL_LOG_PATH} ]]
then
    mkdir -p ${MAIL_LOG_PATH}
fi

if [[ ( "${EXEC_SCRIPT_NAME}" == "" ) && ( "${MAIL_SESSION}" == "" ) && ( "${MAIL_LOG_FILE}" == "" ) ]]
then
    EXEC_SCRIPT_NAME="${0}"
    MAIL_SESSION="$$"
    MAIL_LOG_FILE="MailLog_$(date +'%Y-%m-%d_%H:%M:%S')_${MAIL_SESSION}.tmp"

    if [[ -d ${MAIL_LOG_PATH} ]]
    then
        > ${MAIL_LOG_PATH}/${MAIL_LOG_FILE}
    fi
fi

