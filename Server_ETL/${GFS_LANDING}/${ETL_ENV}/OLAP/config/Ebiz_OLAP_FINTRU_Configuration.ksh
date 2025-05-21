#!/bin/bash
###sdas#######################################################################################
# Script Name    : Ebiz_OLAP_FINTRU_Configuration.ksh
# Description    : Finance area configuration variable.
# Version        : Version 1.0
# Create Date    : 02-JAN-2025
# Author         : Apipa K.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="DTPVTT";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_TRG="DTPVTA_FIN";
export DB_COMMON="DTPVTC";
export DB_BASE="DTPVTB";
export DB_AGG_MN="DTPVTA_MN";
export DB_AGG_DASH="DTPVTA_DASH";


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

