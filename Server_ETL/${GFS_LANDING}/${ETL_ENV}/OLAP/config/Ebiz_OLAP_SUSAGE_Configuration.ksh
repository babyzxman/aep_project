#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_IUSAGE_Configuration.ksh
# Description    : Revenue area configuration variable.
# Version        : Version 1.0
# Create Date    : 21-09-2020
# Author         : Thanyalak S.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="IMPALA";
export DB_STAGE="DTDHTT";
#export DB_STAGE="TEMP";
export DB_ODS="DTDHTO";
export DB_AGG="DTDHTA";
export DB_TRG="DTDHTC";
export DB_COMMON="DTDHTC";
export DB_BASE="DTDHTB";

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
