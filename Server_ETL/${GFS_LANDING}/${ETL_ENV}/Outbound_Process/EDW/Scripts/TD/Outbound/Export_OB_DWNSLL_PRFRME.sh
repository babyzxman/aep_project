#!/bin/ksh
##################################################################################################
# DESCRIPTION     : Export_OB_DWNSLL_PRFRME.sh
# PROCESS NAME    : P_OB_DWNSLL_PRFRME_D
# AUTHOR          : Watcharin Ko.
# CREATED DATE    : 2021-11-03
# USAGE           : 
# VARIABLE      
#   Business Date : ${BUSINESSDATE}
#   Database Name : ${DB_AGG} : DTPVTA
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#  Date            Changed By                  Descriptions
#  2021-11-03      Watcharin Ko.               Initial Version
##################################################################################################

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Group Mail --#
. ${TDENV}/EDW/CONF/TD/Group_User.cfg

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

ACTIVITY_COUNT=0

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

BD_Year=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_Month=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_Day=`echo ${BUSINESS_DATE} | cut -c9-10`
FullFileName=""

Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_CHNL="${Output_path}/Downsell_CHNL.csv"

#Detail Email 
MAIL_FILE=${OutboundLogPath}/mail.txt
rm -f ${MAIL_FILE}

ExpQry=`echo "
SELECT 
CHNL_TYPE,
CASE UPPER(CHNL_TYPE) WHEN 'DTAC CENTER(FOFO)' THEN 'FOFO'
                      WHEN 'DTAC CENTER(COCO)' THEN 'COCO'
                      WHEN 'DTAC HALL' THEN 'SVH' END CHNL_NM
FROM ${DB_AGG}.DAIL_AGENT_DWNSLL_PRFRME
WHERE DAY_ID = DATE'${BUSINESSDATE}'
AND RTR_CD IS NOT NULL
GROUP BY 1,2
ORDER BY 1 DESC
;
"`

# ======================================================== #
# Call FastExport Mode for Export data from vertica table  #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_CHNL}" -lf "${LOG_FILE_EXPORT}"

 RETURN_CODE=$?
 
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

chk_CHNL=`wc -l ${Output_CHNL} | tail -1 | awk '{print$1}'`

if [ ${chk_CHNL} -ne 3 ]
then
    iecho "ERR: Channel is not complete, Now it contrain only ${chk_CHNL} Channel" | tee -a ${LOGFILE}
    cat ${Output_CHNL}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


while read xLine 
do
    CHNL_TYPE=$(echo "${xLine}" | awk -F"|" '{print $1}')
    CHNL_NM=$(echo "${xLine}" | awk -F"|" '{print $2}')

    Output_file="${Output_path}/DownSell_${CHNL_NM}_BI_Report_Performance_${BD_Day}${BD_Month}${BD_Year}.csv"

    header_file="RTR_CD,RTR_NM,ZONE_EN,TGT_DWNSLL_10_PERCENT_AMNT,MTD_DWNSLL_AMNT,DIFFER_DWNSLL_10_PERCENT_AMNT,ACH_DWNSLL_10_PERCENT_VALUE,ACH_TMGN_DWNSLL_10_PERCENT_VALUE,TGT_DWNSLL_15_PERCENT_AMNT,MTD_DWNSLL_AMNT,DIFFER_DWNSLL_15_PERCENT_AMNT,ACH_DWNSLL_15_PERCENT_VALUE,ACH_TMGN_DWNSLL_15_PERCENT_VALUE"

    ExpQry=`echo "
    SELECT '${header_file}' ;

     SELECT 
		RTR_CD ||','|| RTR_NM ||','|| ZONE_EN ||','|| 
		TRIM(TO_CHAR(TGT_DWNSLL_10_PERCENT_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(MTD_DWNSLL_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(DIFFER_DWNSLL_10_PERCENT_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(ACH_DWNSLL_10_PERCENT_VALUE,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(ACH_TMGN_DWNSLL_10_PERCENT_VALUE,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(TGT_DWNSLL_15_PERCENT_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(MTD_DWNSLL_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(DIFFER_DWNSLL_15_PERCENT_AMNT,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(ACH_DWNSLL_15_PERCENT_VALUE,'9999999990D90')) ||','|| 
		TRIM(TO_CHAR(ACH_TMGN_DWNSLL_15_PERCENT_VALUE,'9999999990D90')) AS ''
	FROM (
		SELECT 
				 RTR_CD AS RTR_CD
				,RTR_NM AS RTR_NM
				,ZONE_EN AS ZONE_EN
				,TGT_DWNSLL_10_PERCENT_AMNT AS TGT_DWNSLL_10_PERCENT_AMNT 
				,MTD_DWNSLL_AMNT AS MTD_DWNSLL_AMNT
				,MTD_DWNSLL_AMNT - TGT_DWNSLL_10_PERCENT_AMNT AS DIFFER_DWNSLL_10_PERCENT_AMNT 
				,CAST(ZEROIFNULL((MTD_DWNSLL_AMNT / NULLIFZERO(TGT_DWNSLL_10_PERCENT_AMNT))*100) AS DECIMAL(18,4)) AS ACH_DWNSLL_10_PERCENT_VALUE
				,CAST(ZEROIFNULL((MTD_DWNSLL_AMNT / NULLIFZERO(TGT_TMGN_DWNSLL_10_PERCENT_AMNT))*100) AS DECIMAL(18,4)) AS ACH_TMGN_DWNSLL_10_PERCENT_VALUE
				,TGT_DWNSLL_15_PERCENT_AMNT AS TGT_DWNSLL_15_PERCENT_AMNT 
				--,MTD_DWNSLL_AMNT AS MTD_DWNSLL_AMNT 
				,MTD_DWNSLL_AMNT - TGT_DWNSLL_15_PERCENT_AMNT AS DIFFER_DWNSLL_15_PERCENT_AMNT 
				,CAST(ZEROIFNULL((MTD_DWNSLL_AMNT / NULLIFZERO(TGT_DWNSLL_15_PERCENT_AMNT))*100) AS DECIMAL(18,4)) AS ACH_DWNSLL_15_PERCENT_VALUE
				,CAST(ZEROIFNULL((MTD_DWNSLL_AMNT / NULLIFZERO(TGT_TMGN_DWNSLL_15_PERCENT_AMNT))*100) AS DECIMAL(18,4)) AS ACH_TMGN_DWNSLL_15_PERCENT_VALUE
		FROM
		(
			SELECT 
					 RTR_CD AS RTR_CD
					,RTR_NM AS RTR_NM
					,ZONE_EN AS ZONE_EN
					,SUM(MTD_DWNSLL_AMNT) AS MTD_DWNSLL_AMNT
					,SUM(TGT_DWNSLL_AMNT) AS TGT_DWNSLL_AMNT
					,SUM(TGT_TMGN_DWNSLL_AMNT) AS TGT_TMGN_DWNSLL_AMNT
					,CAST(SUM(TGT_DWNSLL_AMNT) - ((SUM(TGT_DWNSLL_AMNT)/100) * 10) AS DECIMAL(18,4)) AS TGT_DWNSLL_10_PERCENT_AMNT 
					,CAST(SUM(TGT_TMGN_DWNSLL_AMNT) - ((SUM(TGT_TMGN_DWNSLL_AMNT)/100) * 10) AS DECIMAL(18,4)) AS TGT_TMGN_DWNSLL_10_PERCENT_AMNT  
					,CAST(SUM(TGT_DWNSLL_AMNT) - ((SUM(TGT_DWNSLL_AMNT)/100) * 15) AS DECIMAL(18,4)) AS TGT_DWNSLL_15_PERCENT_AMNT 
					,CAST(SUM(TGT_TMGN_DWNSLL_AMNT) - ((SUM(TGT_TMGN_DWNSLL_AMNT)/100) * 15) AS DECIMAL(18,4)) AS TGT_TMGN_DWNSLL_15_PERCENT_AMNT  
				FROM (
					SELECT 
						   DAY_ID
						  ,RTR_CD
						  ,RTR_NM
						  ,AGENT_CD
						  ,AGENT_NM
						  ,ZONE_EN
						  ,CHNL_TYPE
						  ,TGT_DWNSLL_AMNT
						  ,TGT_TMGN_DWNSLL_AMNT
						  ,SUM(FTD_DWNSLL_AMNT) AS FTD_DWNSLL_AMNT
						  ,SUM(MTD_DWNSLL_AMNT) AS MTD_DWNSLL_AMNT
				   FROM ${DB_AGG}.DAIL_AGENT_DWNSLL_PRFRME
				   WHERE DAY_ID = DATE'${BUSINESSDATE}'
				   AND RTR_CD IS NOT NULL
				   AND CHNL_TYPE = '${CHNL_TYPE}'
				   GROUP BY 1,2,3,4,5,6,7,8,9 
				) AS A
				GROUP BY 1,2,3
		) AS A
	) AS A
    ORDER BY RTR_CD,RTR_NM,ZONE_EN
    ;
    "`

    # ======================================================== #
    # Call FastExport Mode for Export data from vertica table  #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

    RETURN_CODE=$?
    TOTAL_ROWS=${ACTIVITY_COUNT}

    if [ ${RETURN_CODE} -ne 0 ]
    then
        iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
        iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
        return 9
    fi

    #echo "CHNL_TYPE:${CHNL_TYPE}"
    #echo "CHNL_NM:${CHNL_NM}"
    #echo "Output_file:${Output_file}"

    #MAIL_FILE=${OutboundLogPath}/mail.txt
    #echo "DownSell ${CHNL_NM} " >  ${MAIL_FILE}

    #SUBJ_EMAIL="DownSell ${CHNL_NM} as of ${BUSINESSDATE}"

    #TO_EMAIL="benjamaporn.tangcharoensathien@dtac.co.th,phiradol.koopthavonrerk@dtac.co.th,Supakchada.Kajitpornvadee@dtac.co.th,trinnakorn.sinnthateeyakorn@dtac.co.th"
    #CC_EMAIL="BIOperationSupportTeam@dtac.co.th,TechMDTACAEP@TechMahindra.com"
    #BCC_EMAIL=""

    #mutt -s "${SUBJ_EMAIL}" -c "${CC_EMAIL}" -a "${Output_file}" -- "${TO_EMAIL}" < ${MAIL_FILE}

    #RETURN_CODE=$?

    #if [ "${RETURN_CODE}" -ne "0" ]
    #then
    #  iecho  "ERR: Send Mail FAIL" | tee -a ${LOGFILE}
    #  iecho  "ERR: Return code $RETURN_CODE"
    #  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    #  return 9
    
    #else
    
    #  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    #  iecho "INF: Send Mail OK" | tee -a ${LOGFILE}
    #  rm -f ${MAIL_FILE}
    #  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    
    #fi

       echo "DownSell ${CHNL_TYPE} : DownSell_${CHNL_NM}_BI_Report_Performance_${BD_Day}${BD_Month}${BD_Year}.csv" >>  ${MAIL_FILE}

    FullFileName="${FullFileName} ${Output_file}"

done < ${Output_CHNL}

#Send Email DownSell to Customers

    SUBJ_EMAIL="DownSell All Channel as of ${BUSINESSDATE}"
    TO_EMAIL="benjamaporn.tangcharoensathien@dtac.co.th,phiradol.koopthavonrerk@dtac.co.th,Supakchada.Kajitpornvadee@dtac.co.th,trinnakorn.sinnthateeyakorn@dtac.co.th"
    CC_EMAIL="BIOperationSupportTeam@dtac.co.th,TechMDTACAEP@TechMahindra.com"
    #TO_EMAIL="watcharin.kn@diserve.co.th"
    #CC_EMAIL="watcharin.kn@diserve.co.th"
    #BCC_EMAIL=""
    # Attach Single File & Attach Multiple File
    attach_file="${Output_path}/DownSell_*_BI_Report_Performance_${BD_Day}${BD_Month}${BD_Year}.csv"
    multiple_file=$(printf -- '-a %q ' ${attach_file})

    #Send Email
    mutt -s "${SUBJ_EMAIL}" -c "${CC_EMAIL}" ${multiple_file} -- "${TO_EMAIL}" < ${MAIL_FILE}

    RETURN_CODE=$?

    if [ "${RETURN_CODE}" -ne "0" ]
    then
      iecho  "ERR: Send EMail FAIL" | tee -a ${LOGFILE}
      iecho  "ERR: Return code $RETURN_CODE"
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      return 9
    
    else
    
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "INF: Send EMail OK" | tee -a ${LOGFILE}
      rm -f ${MAIL_FILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    
    fi


