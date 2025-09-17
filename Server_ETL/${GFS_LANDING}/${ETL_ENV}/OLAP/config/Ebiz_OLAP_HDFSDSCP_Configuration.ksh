#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_HDFSDSCP_Configuration.ksh
# Description    : configuration variable.
# Version        : Version 1.0
# Create Date    : 14-08-2025
# Author         : Naruebej H.
##########################################################################################

#*****************************************************************************************
#  S3 configuration
#*****************************************************************************************
export S3_ENDPOINT="10.89.214.73:9000";
#export S3_ACCSS_OPTION="-Dfs.s3a.access.key=CHPTU04FTELOQZYIJWJG8HHT7W5HOM79KMRY3EG9WS59QI5QUD8C -Dfs.s3a.secret.key=Z8LL5AZSDW8W9PC9N5ZBQM1AD0LF90TPQXW8GS44KEXIEOYUPX9"
export S3_ACCSS_OPTION="-Dhadoop.security.credential.provider.path=jceks://hdfs/user/service_account_dev/keystores/s3-dev-distcp-test.jceks"

#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
export DB_RUNNING="IMPALA";
export DB_STAGE="DTDHTT";
export DB_ODS="DTDHTO";
export DB_AGG="DTDHTA";
export DB_TRG="DTDHTC";
export DB_COMMON="DTDHTC";
export DB_BASE="DTDHTB";
export DB_BLL_TRG="DTDHTC";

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


#*****************************************************************************************
# set array for match Size and Timeout 
# Size (MB)    :   time(s)
#*****************************************************************************************
AR_SIZE_TM[0]="0 : 60"
AR_SIZE_TM[1]="10 : 300"
AR_SIZE_TM[2]="50 : 480"
AR_SIZE_TM[3]="100 : 800"
AR_SIZE_TM[4]="500 : 1200"
AR_SIZE_TM[5]="1024 : 3200"
AR_SIZE_TM[6]="5120 : 4800"
AR_SIZE_TM[7]="10240 : 10800"
AR_SIZE_TM[8]="25600 : 21600"
AR_SIZE_TM[9]="51200 : 28800"
AR_SIZE_TM[10]="76800 : 28800"
AR_SIZE_TM[11]="102400 : 28800"
AR_SIZE_TM[12]="256000 : 28800"
AR_SIZE_TM[13]="512000 : 28800"
AR_SIZE_TM[14]="768000 : 28800"
AR_SIZE_TM[15]="1024000 : 28800"
