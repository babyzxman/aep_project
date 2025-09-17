#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLTP_Global_Environment.ksh                                      #
# Description    : Global environment varable.                                           #
# Parameter      : N/A                                                                   #
# Version        : Version 1.0                                                           #
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : N/A                                                                   #
# Log history    :                                                                       #
#  2023-02-22    : Ugriteh : Changes OLAP Log and temp path                              #
##########################################################################################

#*****************************************************************************************
#  Vertica database configuration
#*****************************************************************************************
export VSQL_HOST='10.94.166.105'
export VSQL_PORT='5433'
export VSQL_DATABASE='aepproddb'
export VSQL_USER='aepuser'
export VSQL_PASSWORD='@Mar_2020'

#*****************************************************************************************
#  MYSQL database configuration
#*****************************************************************************************
export MYSQL_HOST='10.94.166.92'
export MYSQL_DATABASE='aepprod'
export MYSQL_USER='aepprod'
export MYSQL_PASSWORD='Aepprod@123'

#*****************************************************************************************
#  Project veriable
#*****************************************************************************************
export PROJECT_CODE='OLAP'
export PROJECT_PATH="${PATH_OLAP_PROJECT}"

#*****************************************************************************************
#  Hadoop veriable
#*****************************************************************************************
export HADOOP_USER_NAME='aepuser'
export HDFS_EXPORT_PATH="hdfs://dtacprodnamenode/user/aepuser/ext_table"
export HDFS_KEY_PATH='jceks://hdfs/user/aepuser/keystores'

#*****************************************************************************************
#  Impala database configuration.
#*****************************************************************************************
ARR_IMP_HOST[0]="rs-aep-hdn-404"
ARR_IMP_HOST[1]="rs-aep-hdn-405"
ARR_IMP_HOST[2]="rs-aep-hdn-406"
ARR_IMP_HOST[3]="rs-aep-hdn-407"
ARR_IMP_HOST[4]="rs-aep-hdn-408"
ARR_IMP_HOST[5]="rs-aep-hdn-409"
ARR_IMP_HOST[6]="rs-aep-hdn-410"
ARR_IMP_HOST[7]="rs-aep-hdn-411"
ARR_IMP_HOST[8]="rs-aep-hdn-412"
ARR_IMP_HOST[9]="rs-aep-hdn-413"
ARR_IMP_HOST[10]="rs-aep-hdn-414"
ARR_IMP_HOST[11]="rs-aep-hdn-415"
ARR_IMP_HOST[12]="rs-aep-hdn-416"
ARR_IMP_HOST[13]="rs-aep-hdn-417"
ARR_IMP_HOST[14]="rs-aep-hdn-418"
ARR_IMP_HOST[15]="rs-aep-hdn-419"
ARR_IMP_HOST[16]="rs-aep-hdn-420"
ARR_IMP_HOST[17]="rs-aep-hdn-421"
ARR_IMP_HOST[18]="rs-aep-hdn-422"
ARR_IMP_HOST[19]="rs-aep-hdn-423"
ARR_IMP_HOST[20]="rs-aep-hdn-424"
ARR_IMP_HOST[21]="rs-aep-hdn-425"
ARR_IMP_HOST[22]="rs-aep-hdn-426"
ARR_IMP_HOST[23]="rs-aep-hdn-427"
ARR_IMP_HOST[24]="rs-aep-hdn-428"
ARR_IMP_HOST[25]="rs-aep-hdn-429"
ARR_IMP_HOST[26]="rs-aep-hdn-430"
ARR_IMP_HOST[27]="rs-aep-hdn-431"
ARR_IMP_HOST[28]="rs-aep-hdn-432"
ARR_IMP_HOST[29]="rs-aep-hdn-433"
ARR_IMP_HOST[30]="rs-aep-hdn-434"
ARR_IMP_HOST[31]="rs-aep-hdn-435"
ARR_IMP_HOST[32]="rs-aep-hdn-436"
ARR_IMP_HOST[33]="rs-aep-hdn-437"
ARR_IMP_HOST[34]="rs-aep-hdn-438"
ARR_IMP_HOST[35]="rs-aep-hdn-439"
ARR_IMP_HOST[36]="rs-aep-hdn-440"
ARR_IMP_HOST[37]="rs-aep-hdn-441"
export ARR_IMP_HOST;

export IMP_PORT='21000'
export IMP_HOST="rs-aep-hmn-403"
export IMP_DATABASE="default"
export IMP_USER="aepuser"
export IMP_MAX_HOST=37

#*****************************************************************************************
#  Process available area
#*****************************************************************************************
PROCESS_AREA[0]='IMCBS'
PROCESS_AREA[1]='VCCBS'
PROCESS_AREA[2]='CBS'
PROCESS_AREA[3]='PRM'
PROCESS_AREA[4]='DMS'
PROCESS_AREA[5]='IC'
PROCESS_AREA[6]='USAGE'
PROCESS_AREA[7]='BILL'
PROCESS_AREA[8]='PMT'
PROCESS_AREA[9]='IUSAGE'
PROCESS_AREA[10]='SUB'
PROCESS_AREA[11]='SCD1'
PROCESS_AREA[12]='PKG'
PROCESS_AREA[13]='FIN'
PROCESS_AREA[14]='SCD2'
PROCESS_AREA[15]='IREFILL'
PROCESS_AREA[16]='OPR'
PROCESS_AREA[17]='MNP'
PROCESS_AREA[18]='REFILL'
PROCESS_AREA[19]='IIC'
PROCESS_AREA[20]='IFIN'
PROCESS_AREA[21]='CMPGN'
PROCESS_AREA[22]='VC2IM'
PROCESS_AREA[23]='IM2VC'
PROCESS_AREA[24]='IBILL'
PROCESS_AREA[25]='DUNNING'
PROCESS_AREA[26]='ERFL'
PROCESS_AREA[27]='MINING'
PROCESS_AREA[28]='IMINING'
PROCESS_AREA[29]='SUSAGE'
PROCESS_AREA[30]='RPT'
PROCESS_AREA[31]='DASH'
PROCESS_AREA[32]='REVN'
PROCESS_AREA[33]='ORA2VCDM'
PROCESS_AREA[34]='VC2VCDM'
PROCESS_AREA[35]='VCDM'
PROCESS_AREA[36]='SSUB'
PROCESS_AREA[37]='VCDMPF'
PROCESS_AREA[38]='VCDMSL'
PROCESS_AREA[39]='VCDMLY'
PROCESS_AREA[40]='VCDMRV'
PROCESS_AREA[41]='VCDMFN'
PROCESS_AREA[42]='VCDMOD'
PROCESS_AREA[43]='VCDMNW'
PROCESS_AREA[44]='VCDMIV'
PROCESS_AREA[45]='VCDMCP'
PROCESS_AREA[46]='VCDMDG'
PROCESS_AREA[47]='FINTRU'
PROCESS_AREA[48]='HDFSDSCP'
PROCESS_AREA[49]='ENDOFLINE'



export PROCESS_AREA;

#*****************************************************************************************
#  ETL system directory
#*****************************************************************************************
export PATH_CONFIG="${PROJECT_PATH}/config"
export PATH_LOG="${PROJECT_PATH}/log"
#export PATH_LOG="/edge2/OLAP/log"
export PATH_SCRIPT="${PROJECT_PATH}/script"
export PATH_SOURCE="${PROJECT_PATH}/source"
export PATH_STATUS="${PROJECT_PATH}/status"
export PATH_TEMP="${PROJECT_PATH}/temp"
#export PATH_TEMP="/edge2/OLAP/temp"
export PATH_BIN="${PROJECT_PATH}/bin"
export PATH_ENGINE="${PROJECT_PATH}/engine"
export PATH_SPARK_ENGINE="${PROJECT_PATH}/spark_engine"
export SPARK_MASTER_CONTROL="${PATH_SPARK_ENGINE}/SPARK_Master_Control.ksh"

#*****************************************************************************************
#  ETL script directory
#*****************************************************************************************
export PATH_SCRIPT_CONTROL="${PATH_SCRIPT}/control"
export PATH_SCRIPT_TABLE="${PATH_SCRIPT}/table"
export PATH_SCRIPT_TRANSFORM="${PATH_SCRIPT}/transform"
export PATH_SCRIPT_OUTBOUND="${PATH_SCRIPT}/outbound"

#*****************************************************************************************
#  Database Schema
#*****************************************************************************************
export DB_LOG_CONTROL='DTPVTL'
export VCDM_DBTMP='EDMTMP'
#*****************************************************************************************
#  Load control table
#*****************************************************************************************
export TBL_LOAD_CONTROL="${DB_LOG_CONTROL}.T_${PROJECT_CODE}_LOAD_CONTROL"
export TBL_LOAD_SUMMARY="${DB_LOG_CONTROL}.T_${PROJECT_CODE}_LOAD_SUMMARY"
export DB_EXECUTION_SEQ="${DB_LOG_CONTROL}.ETL_${PROJECT_CODE}_EXECUTION_SEQ"
export ETL_PROCESS_STATUS

#*****************************************************************************************
#  Vertica DataMart database configuration.
#*****************************************************************************************
export VCDMSQL_HOST="10.95.163.215"
export VCDMSQL_PORT='5433'
export VCDMSQL_DATABASE='EDMVDB'
export VCDMSQL_URL='jdbc:vertica://10.95.163.215:5433/EDMVDB'
export VCDMSQL_USER='edmvetl'
export VCDMSQL_PASSWORD='TrueVEtl@2024'
#*****************************************************************************************
#  Oracle database configuration.
#*****************************************************************************************
export ORACOM_URL='jdbc:oracle:thin:@//10.94.154.210:1521/TDMDBPR'
export ORACOM_PORT='1521'
export ORACOM_DATABASE='TDMDBPR'
export ORACOM_USER='EDWDPAPPR'
export ORACOM_PASSWORD='hWvxpGcg54VEMj#FTzbU'
export ORACOM_HOST='10.94.154.210'

export ORAACS_URL='jdbc:oracle:thin:@//10.94.154.210:1530/TDWPRD'
export ORAACS_PORT='1530'
export ORAACS_DATABASE='TDWPRD'
export ORAACS_USER='EDWDPAPPR'
export ORAACS_PASSWORD='W7XagprJb#yKsFQM9SeU'
export ORAACS_HOST='10.94.154.210'
#*****************************************************************************************
#  S3
#*****************************************************************************************
export S3ACCESSKEY='FS5RZIGMH94EHAKJ2TILHR2U102SJFESFS0KWAT6FHMHH6QQHT1S2PUI55TH5TOTXDQ0Q77QF3YS59XWYPHL7A4HN7CH24SDS0L'
export S3SECRETKEY='V33AKYBDDT90BJVOUBK'
