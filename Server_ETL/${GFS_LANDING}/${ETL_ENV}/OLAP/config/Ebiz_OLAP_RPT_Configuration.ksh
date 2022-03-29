#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_RPT_Configuration.ksh
# Description    : Report Area Configuration Variable.
# Version        : Version 1.0
# Create Date    : 2021-07-02
# Author         : Watcharin Ko.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="DTPVTT";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_OPR="DTPVTA_OPR";
export DB_TRG="DTPVTR";
export DB_COMMON="DTPVTC";
export DB_BASE="DTPVTB";
export DB_MN="DTPVTA_MN";
export DB_RPT="DTPVTR";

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
