#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Wasin P.
# CREATED DATE     : 2022-02-18
##################################################################################################
# CHANGED REVISION
#  1.1          NARUEBEJ H.      2022-03-28      Sepalate 2 files: Call_Center and Branded 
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

OUT_PATH_NAME=$(dirname ${EXPORT_FILE_NAME})
FileTempA=${OUT_PATH_NAME}/List_File_Name.temp
FileTempB=${OUT_PATH_NAME}/List_Log_File_Name.temp
# ================================================================================== #
# Call Center
# Export Path Name: /gfs_landing1/OUTPUT/Outbound                                    #
# Export File Name: DAILY_RECURING_PACKAGE_INCENTIVE_YYYYMMDD_Call_Center.csv          #                   #
# ================================================================================== #

    ExpQry="
    --Header
      SELECT
       'Subscription Channel'
      ,'Agent Name'
      ,'OMR User Code'
      ,'User Location Code'
      ,'User Location Name'
      ,'subscription Channel'
      ,'Account Number'
      ,'Mobile Number'
      ,'Subscriber Status (Apply Date)'
      ,'Subscriber Status'
      ,'Switch Off Date'
      ,'Topping Package Code'
      ,'Topping Package Name'
      ,'Package Fee'
      ,'PK apply date'
      ,'Package Effective Date'
      ,'Package Expire Date'
      ,'Recur Month'
      ,'Record Status'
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
				,MSISDN
				,SBSCRPN_STTS
				,SBSCRPN_STTS
				,TO_CHAR(SWOF_DT,'DD-Mon-YY')
				,PACK_CD
				,PACK_NM
				,TO_CHAR(PAKC_FEE, '99,999.90')
				,TO_CHAR(PACK_APLY_DT,'DD-Mon-YY')
				,TO_CHAR(PACK_STRT_DT,'DD-Mon-YY')
				,TO_CHAR(PACK_EXPR_DT,'DD-Mon-YY')
				,1 AS RECURR_MNTH
				,PACK_STTS
			from ${DB_AGG}.DAIL_RECURRING_PACK_INCENTIVE
			WHERE --BUSINESS_DATE = DATE '${BUSINESSDATE}'
            PACK_STRT_DT::DATE = DATE '${BUSINESSDATE}'
        AND USER_CHNL IN ('0001','0017')  
      ; 
    "

    EXPORT_FILE_CALLCENTER="${EXPORT_FILE_NAME%.csv}_Call_Center.csv"
    LOG_FILE_EXPORT_CALLCENTER="${LOG_FILE_EXPORT%.log}_Call_Center.log"
    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_CALLCENTER}" -lf "${LOG_FILE_EXPORT_CALLCENTER}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    echo ${EXPORT_FILE_CALLCENTER}>>${FileTempA}
    echo ${LOG_FILE_EXPORT_CALLCENTER}>>${FileTempB}

    # ================================================================================== #
    # Branded
    # Export Path Name: /gfs_landing1/OUTPUT/Outbound                                    #
    # Export File Name: DAILY_RECURING_PACKAGE_INCENTIVE_YYYYMMDD_Call_Center.csv          #                   #
    # ================================================================================== #
  
        ExpQry="
          --Header
         SELECT
         'Subscription Channel'
        ,'Agent Name'
        ,'OMR User Code'
        ,'User Location Code'
        ,'User Location Name'
        ,'subscription Channel'
        ,'Account Number'
        ,'Mobile Number'
        ,'Subscriber Status (Apply Date)'
        ,'Subscriber Status'
        ,'Switch Off Date'
        ,'Topping Package Code'
        ,'Topping Package Name'
        ,'Package Fee'
        ,'PK apply date'
        ,'Package Effective Date'
        ,'Package Expire Date'
        ,'Recur Month'
        ,'Record Status'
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
    				,MSISDN
    				,SBSCRPN_STTS
    				,SBSCRPN_STTS
    				,TO_CHAR(SWOF_DT,'DD-Mon-YY')
    				,PACK_CD
    				,PACK_NM
    				,TO_CHAR(PAKC_FEE, '99,999.90')
    				,TO_CHAR(PACK_APLY_DT,'DD-Mon-YY')
    				,TO_CHAR(PACK_STRT_DT,'DD-Mon-YY')
    				,TO_CHAR(PACK_EXPR_DT,'DD-Mon-YY')
    				,1 AS RECURR_MNTH
    				,PACK_STTS
    			from ${DB_AGG}.DAIL_RECURRING_PACK_INCENTIVE
    			WHERE --BUSINESS_DATE = DATE '${BUSINESSDATE}'
                PACK_STRT_DT::DATE = DATE '${BUSINESSDATE}'
            AND USER_CHNL IN ('0002','0003')  
          ; 
        "
        
        EXPORT_FILE_BRANDED="${EXPORT_FILE_NAME%.csv}_Branded.csv"
        LOG_FILE_EXPORT_BRANDED="${LOG_FILE_EXPORT%.log}_Branded.log"
        # ======================================================== #
        # Call FastExport Mode for Export data from Teradata table #
        # ======================================================== #
        . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_BRANDED}" -lf "${LOG_FILE_EXPORT_BRANDED}"
     
        RETURN_CODE=$?
        TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

        if [ ${RETURN_CODE} -ne 0 ]
        then
          iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
          iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
          return 9
        fi
        
        echo ${EXPORT_FILE_BRANDED}>>${FileTempA}

        echo ${LOG_FILE_EXPORT_BRANDED}>>${FileTempB}
    
  ACTIVITY_COUNT=$(expr ${TOTAL_ROWS} - 1)

  FullFileName=`cat ${FileTempA} | awk '{print $1}'|sort -u`
  iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`

  rm -f ${FileTempA}  ${FileTempB}  


