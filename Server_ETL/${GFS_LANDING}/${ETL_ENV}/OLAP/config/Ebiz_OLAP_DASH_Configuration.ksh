#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_DASH_Configuration.ksh
# Description    : Configuration file for Dashboard
# Version        : Version 1.0
# Create Date    : 2021-08-24
# Author         : 
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="DTPVTT";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_TRG="DTPVTC";
export DB_COMMON="DTPVTC";
export DB_BASE="DTPVTB";
export DB_STAGE_CI="DTPVTT_CI";
export DB_CLT="PDUVRCLT"
export DB_AGG_MN="DTPVTA_MN"
export DB_AGG_DASH="DTPVTA_DASH";
export DB_ADHOC="DTPVTA_ADHOC";
export DB_STAGE_PO="DTPVTT_PO";

#*****************************************************************************************
#  E-mail report configuration
#*****************************************************************************************
export MAIL_STATUS_FROM
export MAIL_STATUS_TO
export MAIL_STATUS_CC
export MAIL_STATUS_BCC
export MAIL_STATUS_DASHJECT

#*****************************************************************************************
#  E-mail result configuration
#*****************************************************************************************
export MAIL_SUMMARY_FROM
export MAIL_SUMMARY_TO
export MAIL_SUMMARY_CC
export MAIL_SUMMARY_BCC
export MAIL_SUMMARY_DASHJECT
