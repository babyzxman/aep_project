#!/bin/ksh
#==================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CBS_CRLMT_MAX_DTN_BUSS_C
# AUTHOR       : Supattra Jamsri
# CREATED DATE : 2014-08-04
# USAGE        : Export_OB_CBS_CRLMT_MAX_DTN_BUSS.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------#
#-- Dated       Changed By         Descriptions                                                 --#
#   2017-10-05  Watcharin Ko.      Add AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME : IM252225
##  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#==================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FullFileName=`echo "${EXPORT_FILE_NAME}"`

# header_file="ACCT_ID|CMAX_AMT"

ExpQry=`echo "

--Data
SELECT COALESCE(CAST(CAST(ACCT_ID AS INTEGER) AS VARCHAR(255)),'')|| '|' ||
       COALESCE(CAST(CAST(CMAX_AMT AS INTEGER) AS VARCHAR(255)),'')
 FROM ${TGTVDB}.OB_CBS_CR_LMT_CTRL
 WHERE DAY_ID = DATE'${BUSINESS_DATE}'
-- AND ACCT_CLSS_CD = 'C'
AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME
 AND COMP_CD = '20'
 AND CR_TYPE = 'Credit Limit Max'
 ;"`
         

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
  chmod 644 ${FullFileName}
fi
#!/bin/ksh
#==================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CBS_CRLMT_MAX_DTN_BUSS_C
# AUTHOR       : Supattra Jamsri
# CREATED DATE : 2014-08-04
# USAGE        : Export_OB_CBS_CRLMT_MAX_DTN_BUSS.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------#
#-- Dated       Changed By         Descriptions                                                 --#
#   2017-10-05  Watcharin Ko.      Add AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME : IM252225
##  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#==================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FullFileName=`echo "${EXPORT_FILE_NAME}"`

header_file="ACCT_ID|CMAX_AMT"

ExpQry=`echo "



--Data
SELECT COALESCE(CAST(CAST(ACCT_ID AS INTEGER) AS VARCHAR(255)),'')|| '|' ||
       COALESCE(CAST(CAST(CMAX_AMT AS INTEGER) AS VARCHAR(255)),'')
 FROM ${TGTVDB}.OB_CBS_CR_LMT_CTRL
 WHERE DAY_ID = DATE'${BUSINESS_DATE}'
-- AND ACCT_CLSS_CD = 'C'
AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME
 AND COMP_CD = '20'
 AND CR_TYPE = 'Credit Limit Max'
 ;"`
         

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
  chmod 644 ${FullFileName}
fi
#!/bin/ksh
#==================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CBS_CRLMT_MAX_DTN_BUSS_C
# AUTHOR       : Supattra Jamsri
# CREATED DATE : 2014-08-04
# USAGE        : Export_OB_CBS_CRLMT_MAX_DTN_BUSS.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------#
#-- Dated       Changed By         Descriptions                                                 --#
#   2017-10-05  Watcharin Ko.      Add AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME : IM252225
##  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#==================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FullFileName=`echo "${EXPORT_FILE_NAME}"`

header_file="ACCT_ID|CMAX_AMT"

ExpQry=`echo "



--Data
SELECT COALESCE(CAST(CAST(ACCT_ID AS INTEGER) AS VARCHAR(255)),'')|| '|' ||
       COALESCE(CAST(CAST(CMAX_AMT AS INTEGER) AS VARCHAR(255)),'')
 FROM ${TGTVDB}.OB_CBS_CR_LMT_CTRL
 WHERE DAY_ID = DATE'${BUSINESS_DATE}'
-- AND ACCT_CLSS_CD = 'C'
AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME
 AND COMP_CD = '20'
 AND CR_TYPE = 'Credit Limit Max'
 ;"`
         

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
  chmod 644 ${FullFileName}
fi
#!/bin/ksh
#==================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_CBS_CRLMT_MAX_DTN_BUSS_C
# AUTHOR       : Supattra Jamsri
# CREATED DATE : 2014-08-04
# USAGE        : Export_OB_CBS_CRLMT_MAX_DTN_BUSS.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------#
#-- Dated       Changed By         Descriptions                                                 --#
#   2017-10-05  Watcharin Ko.      Add AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME : IM252225
##  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#==================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FullFileName=`echo "${EXPORT_FILE_NAME}"`

header_file="ACCT_ID|CMAX_AMT"

ExpQry=`echo "



--Data
SELECT COALESCE(CAST(CAST(ACCT_ID AS INTEGER) AS VARCHAR(255)),'')|| '|' ||
       COALESCE(CAST(CAST(CMAX_AMT AS INTEGER) AS VARCHAR(255)),'')
 FROM ${TGTVDB}.OB_CBS_CR_LMT_CTRL
 WHERE DAY_ID = DATE'${BUSINESS_DATE}'
-- AND ACCT_CLSS_CD = 'C'
AND ACCT_CLSS_CD IN ('C', 'S') -- Corporate, SME
 AND COMP_CD = '20'
 AND CR_TYPE = 'Credit Limit Max'
 ;"`
         

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
  chmod 644 ${FullFileName}
fi
