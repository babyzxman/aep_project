#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_IFIN_Configuration.ksh
# Description    : Finance area configuration variable. (For Impala)
# Version        : Version 1.0
# Create Date    : 30-SEP-2020
# Author         : Puvadee I.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="IMPALA";
export DB_STAGE="DTPHTT";
export DB_ODS="DTPHTO";
export DB_AGG="DTPHTA";
export DB_TRG="DTPHTC";
export DB_COMMON="DTPHTC";
export DB_BASE="DTPHTB";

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

