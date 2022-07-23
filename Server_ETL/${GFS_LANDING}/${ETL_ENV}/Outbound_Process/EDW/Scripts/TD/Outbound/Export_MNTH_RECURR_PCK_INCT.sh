#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Wasin P.
# CREATED DATE     : 2022-02-18
##################################################################################################
# CHANGED REVISION
##################################################################################################


#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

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


# ================================================================================== #
# Export Path Name: /gfs_landing1/OUTPUT/Outbound                                    #
# Export File Name: MONTHLY_RECURING_PACKAGE_INCENTIVE_YYYYMM.csv                    #
# ================================================================================== #

    ExpQry="
            --Header
			SELECT 
			'SBSCRPN_CHNL_DESC'
			,'AGNT_NM'
			,'USER_CD'
			,'USER_LOCN_CD'
			,'USER_LOCN_NM'
			,'SBSCRPN_CHNL'
			,'ACCT_ID'
			,'MSISDN'
			,'SBSCRPN_STTS_APPLY'
			,'SBSCRPN_STTS_END_MNTH'
			,'SWOF_DT'
			,'PACK_CD'
			,'PACK_NM'
			,'PAKC_FEE'
			,'PACK_APLY_DT'
			,'PACK_STRT_DT'
			,'PACK_EXPR_DT'
			,'RECURR_MNTH'
			,'PACK_STTS'
			;
			--DATA
            SELECT 
				SBSCRPN_CHNL_DESC
				,AGNT_NM
				,USER_CD
				,USER_LOCN_CD
				,USER_LOCN_NM
				,SBSCRPN_CHNL
				,ACCT_ID
				--,MSISDN
                                ,${DB_BASE}.SECUREACCESS('Alphanumeric',MSISDN) AS MSISDN
				,SBSCRPN_STTS_APPLY
				,SBSCRPN_STTS_END_MNTH
				,SWOF_DT
				,PACK_CD
				,PACK_NM
				,PAKC_FEE
				,PACK_APLY_DT
				,PACK_STRT_DT
				,PACK_EXPR_DT
				,RECURR_MNTH
				,PACK_STTS
			from DTPVTA.MNTH_RECURRING_PACK_INCENTIVE
			WHERE MNTH_ID = '${G_MNTH}'
            ;
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi


