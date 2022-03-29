#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_SUB_Configuration.ksh
# Description    : Configuration file for Subscription area.
# Version        : Version 1.0
# Create Date    : 11-AUG-2020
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
export DB_CLT="PDUVRCLT";
export DB_AGG_MN="DTPVTA_MN";
export DB_STAGE_PO="DTPVTT_PO";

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
