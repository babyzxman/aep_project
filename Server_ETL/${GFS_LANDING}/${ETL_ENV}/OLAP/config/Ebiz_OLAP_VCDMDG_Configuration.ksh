#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_VCDMDG_Configuration.ksh
# Description    : Loading configuration.
# Version        : Version 1.0
# Date           : 29-04-2025
# Author         : Suebsakul.A
##########################################################################################

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="VERTICA";
export DB_STAGE="EDWTMP";
export DB_ODS="EDWAOCS";
export DB_AGG="EDMACS";
export DB_TRG="EDMACS";
export DB_COMMON="EDMRPT";
export DB_BASE="EDMACS";
export DB_AGG_MN="EDMACS";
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
