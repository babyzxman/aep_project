#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_VCDMRV_Configuration.ksh
# Description    : Loading configuration.
# Version        : Version 1.0
# Create Date    : 11-02-2025
# Author         : Voraruethai C.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="";
export DB_ODS="EDWOACS";
export DB_AGG="";
export DB_SRC="EDWAOCS";
export DB_TRG="EDMACS";
export DB_EDW="EDWAOCS";
export DB_COMMON="";
export DB_BASE="";
export DB_STAGETMP="EDMTMP";
export DB_RPT="EDMRPT";
export DB_WEBINB="EDMWEBINB";
#export DB_STAGETMP="EDWTMP";

#*****************************************************************************************
#  E-mail report configuration
#*****************************************************************************************
#export MAIL_STATUS_FROM
#export MAIL_STATUS_TO
#export MAIL_STATUS_CC
#export MAIL_STATUS_BCC
#export MAIL_STATUS_SUBJECT

#*****************************************************************************************
#  E-mail result configuration
#*****************************************************************************************
#export MAIL_SUMMARY_FROM
#export MAIL_SUMMARY_TO
#export MAIL_SUMMARY_CC
#export MAIL_SUMMARY_BCC
#export MAIL_SUMMARY_SUBJECT
