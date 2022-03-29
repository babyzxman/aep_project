#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_IC_Configuration.ksh
# Description    : Revenue area configuration variable.
# Version        : Version 1.0
# Create Date    : 23-JUL-2020
# Author         : Anon Y.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="DTPVTT";
export DB_FROMH="DTPH2VTT";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_TRG="DTPVTA";
export DB_COMMON="DTPVTC";
export DB_BASE="DTPVTB";
export DB_SEMENTIC="DTPVTA"
export DB_SCD="DTPVTB"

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


