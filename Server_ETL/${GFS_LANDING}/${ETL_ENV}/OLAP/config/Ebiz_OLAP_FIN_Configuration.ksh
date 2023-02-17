#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_FIN_Configuration.ksh
# Description    : Finance area configuration variable.
# Version        : Version 1.0
# Create Date    : 30-SEP-2020
# Author         : Puvadee I.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="${DB_STAGE}";
export DB_ODS="${DB_ODS}";
export DB_AGG="${DB_AGG}";
export DB_TRG="${DB_TRG}";
export DB_COMMON="${DB_COMMON}";
export DB_BASE="${DB_BASE}";
export DB_AGG_MN="${DB_MN}";
export DB_AGG_DASH="${DB_DASH}";



#*****************************************************************************************
#  E-mail report configuration
#*****************************************************************************************
export MAIL_STATUS_FROM
export MAIL_STATUS_TO
export MAIL_STATUS_CC
export MAIL_STATUS_BCC
export MAIL_STATUS_SUBJECT

#*****************************************************************************************
#  E-mail result configuration
#*****************************************************************************************
export MAIL_SUMMARY_FROM
export MAIL_SUMMARY_TO
export MAIL_SUMMARY_CC
export MAIL_SUMMARY_BCC
export MAIL_SUMMARY_SUBJECT

