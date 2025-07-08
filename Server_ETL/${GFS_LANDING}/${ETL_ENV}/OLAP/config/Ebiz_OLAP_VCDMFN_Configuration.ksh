#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_VCDMxx_Configuration.ksh
# Description    : Loading configuration.
# Version        : Version 1.0
# Create Date    : 17-09-2020
# Author         : ApipaK.
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="EDWOACS";
export DB_ODS="DTPVTO";
export DB_AGG="DTPVTA";
export DB_TRG="EDWACS";
export DB_COMMON="EDWACS";
export DB_BASE="DTPVTB";
export DB_AGG_MN="DTPVTA_MN";
export DB_STAGETMP="EDWTMP";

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
