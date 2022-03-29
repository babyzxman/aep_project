#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_FINANCE_Configuration.ksh
# Description    : Revenue area configuration variable.
# Version        : Version 1.0
# Create Date    : 24-AUG-2020
# Author         : Naruebej H.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="IMPALA";
export DB_STAGE="DTPHTT";
export DB_VERTICA_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_TRG="DTPVTC";
export DB_COMMON="DTPVTC";
export DB_VERTICA_BASE="DTPVTB";
export DB_HIVE_ODS="DTPHTO";
export DB_HIVE_STAGE="DTPHTT";
export DB_HIVE_BASE="DTPHTB";

# HIVE
export DB_DTPHTT="DTPHTT"
export DB_DTPHTO="DTPHTO"
export DB_DTPHTB="DTPHTB"

#VERITCA
export DB_DTPVTO="DTPVTO"
export DB_DTPVTT="DTPVTT"
export DB_DTPVTB="DTPVTB"
export DB_DTPVTC="DTPVTC"
export DB_DTPVTA="DTPVTA"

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

