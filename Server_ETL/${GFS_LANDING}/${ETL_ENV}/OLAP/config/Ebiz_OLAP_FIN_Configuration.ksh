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
export DB_STAGE="DTDVTT";
export DB_ODS="DTDVTO";
export DB_AGG="DTDVTA";
export DB_TRG="DTDVTC";
export DB_COMMON="DTDVTC";
export DB_BASE="DTDVTB";
export DB_AGG_MN="DTDVTA_MN";
export DB_AGG_DASH="DTDVTA_DASH";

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

