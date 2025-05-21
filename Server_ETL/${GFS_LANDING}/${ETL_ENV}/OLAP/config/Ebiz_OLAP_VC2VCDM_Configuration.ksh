#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_VC2VCDM_Configuration.ksh
# Description    : Loading configuration.
# Version        : Version 1.0
# Create Date    : 22-11-2024
# Author         : ApipaK.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="DTPVTT";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_SRC="DTPVTT";
export DB_TRG="EDMACS";
export DB_EDW="EDWAOCS";
export DB_COMMON="DTPVTC";
export DB_BASE="DTPVTB";
export DB_STAGETMP="EDMTMP";
export DB_AGG_FIN="DTPVTA_FIN";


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
