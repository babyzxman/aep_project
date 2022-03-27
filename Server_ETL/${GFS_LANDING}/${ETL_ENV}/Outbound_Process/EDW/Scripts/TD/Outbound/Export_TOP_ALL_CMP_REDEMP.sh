#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for CMP Dtac Reward Segment to pictor3
# AUTHOR           : Sunisa N.
# CREATED DATE     : 2018-12-18
#################################################################################################


#-- Get Variable Parameter --#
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

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/YYYYMMDD/                              #
# Export File Name: Top20All_<YYYYMM>.txt                                            #
# ================================================================================== #

FileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.tmp"
LogFileTemp="${OutboundLogPath}/Outbound_GetMnth_${PROCESS_NAME}.log"

. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(DATE'${BUSINESSDATE}'+1,'YYYYMM')AS '' ;" -ef "${FileTemp}" -lf "${LogFileTemp}"

G_MNTH=`echo ${BUSINESSDATE}|awk -F'-' '{print $1$2}'`
CURR_MNTH=`cat ${FileTemp} | awk '{print $1}'`

rm -f ${FileTemp} ${LogFileTemp}

PATHNAME=`dirname ${EXPORT_FILE_NAME}`
EXPORT_FILE_NAME=${PATHNAME}/Top20All_${CURR_MNTH}.txt
FullFileName=${EXPORT_FILE_NAME}

  #:-- Validate data --#
  #G-able comment
# ValidQry="
# SELECT GC.GREG_DT_DT
# FROM ${TGTVDB}.GEOG_CLDR GC
# WHERE GC.GREG_DT_DT  BETWEEN TO_CHAR('${G_MNTH}27'::DATE, 'YYYYMMDD')::DATE AND ADD_MONTHS(TO_CHAR('${G_MNTH}26'::DATE, 'YYYYMMDD')::DATE,1)::DATE
# AND GC.GREG_DT_DT NOT IN ( SELECT BUSINESSDATE
#                            FROM ${CTLVWDB}.CTLFW_PROCESS_ID_HIST
#                            WHERE PROCESS_NAME ='P_SE_DAIL_USSD_COUPON_REDEMP_D'
#                            AND PROCESS_STATE='99'
#                            AND BUSINESSDATE BETWEEN  TO_CHAR('${G_MNTH}27'::DATE, 'YYYYMMDD')::DATE AND ADD_MONTHS(TO_CHAR('${G_MNTH}26'::DATE, 'YYYYMMDD')::DATE,1)::DATE
#                           );

# -- .IF ACTIVITYCOUNT <> 0 THEN .QUIT 8
# ;
# "

# . ${MasterBteq} -db "${DB}" -md "command" -cm "${ValidQry}" -ef "${FileTemp}" -lf "${LogFileTemp}"

# if [ $? -ne 0 ]
# then
#    iecho "ERR: Validate fail : DAIL_USSD_COUPON_REDEMP is not available."                | tee -a ${LOGFILE}
#    iecho "ERR: See Log File (${LogFileTemp})" | tee -a ${LOGFILE}
#    return 9
# fi
# rm -f ${FileTemp} ${LogFileTemp}

ExpQry="SELECT
  COALESCE(CAST(TRIM(CMPGN_TYPE) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(CMPGN_ID::VARCHAR(30)) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(RANK_ID::VARCHAR(30)) AS VARCHAR (255)), '') AS TXT
FROM (SELECT *
FROM (
    SELECT 
      P.CMPGN_TYPE
     ,P.CMPGN_ID
     ,ROW_NUMBER() OVER(PARTITION BY P.CMPGN_TYPE ORDER BY SUM(P.NTRANS) DESC ,P.CMPGN_ID ASC) AS RANK_ID
    FROM 
    (
      SELECT 
    	 COALESCE(MC.CMPGN_ID , UCR.CMPGN_ID) AS CMPGN_ID
    	,COALESCE(MC.CMPGN_TYPE_DESC , UCR.CMPGN_TYPE) AS CMPGN_TYPE  
    	,COUNT(*) AS NTRANS
      FROM ${TGTVDB}.DAIL_USSD_COUPON_REDEMP AS UCR
      LEFT JOIN ${TGTVDB}.IM_USSD_MAST_CAMPAIGN AS MC
        ON UCR.CMPGN_ID = MC.CMPGN_ID
        AND UCR.CNDTN_ID = MC.CNDTN_ID
        AND UCR.USSD_CMD = MC.USSD_CMD
      LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
        ON UCR.SBSCRPN_ID = SL.CURR_SBSCRPN_ID		
      WHERE 1=1  
        AND UCR.REDEMP_DT BETWEEN TO_CHAR('${G_MNTH}27'::DATE, 'YYYYMMDD')::DATE AND ADD_MONTHS(TO_CHAR('${G_MNTH}26'::DATE, 'YYYYMMDD')::DATE,1)::DATE 
        AND COALESCE(CASE WHEN SL.SUBR_TYPE_NM = 'POSTPAID' THEN 'T'  WHEN SL.SUBR_TYPE_NM = 'PREPAID' THEN 'P' END, UCR.TEL_TYPE) IN ('P' , 'T')
        --AND UPPER(UCR.CHNL_CD) IN ('USD140' , 'USD144', 'USD145', 'MBAP', 'QR/QR', 'QR/BC')
        AND UCR.DTAC_RWRD_FLAG = 'Y' 
        AND UPPER(UCR.STAT) = 'SUCCESS' 
        AND COALESCE(MC.CMPGN_ID , UCR.CMPGN_ID) IS NOT NULL
      GROUP BY 1,2

      UNION ALL

      SELECT  
     	 COALESCE(MC.CMPGN_ID , UCR.CMPGN_ID) AS CMPGN_ID
    	,COALESCE(MC.CMPGN_TYPE_DESC , UCR.CMPGN_TYPE) AS CMPGN_TYPE  
    	,COUNT(DISTINCT COALESCE(UCR.ACCT_ID, '-1')||COALESCE(UCR.MSISDN, '-1')) AS NTRANS
      FROM ${TGTVDB}.DAIL_USSD_COUPON_REDEMP AS UCR
      LEFT JOIN ${TGTVDB}.IM_USSD_MAST_CAMPAIGN AS MC
        ON UCR.CMPGN_ID = MC.CMPGN_ID
        AND UCR.CNDTN_ID = MC.CNDTN_ID
        AND UCR.USSD_CMD = MC.USSD_CMD
      LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
        ON UCR.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
      WHERE 1=1  
        AND UCR.REDEMP_DT BETWEEN TO_CHAR('${G_MNTH}27'::DATE, 'YYYYMMDD')::DATE AND ADD_MONTHS(TO_CHAR('${G_MNTH}26'::DATE, 'YYYYMMDD')::DATE,1)::DATE 
        AND COALESCE(CASE WHEN SL.SUBR_TYPE_NM = 'POSTPAID' THEN 'T'  WHEN SL.SUBR_TYPE_NM = 'PREPAID' THEN 'P' END, UCR.TEL_TYPE) IN ('P' , 'T')
        --AND UPPER(UCR.CHNL_CD) IN ('USD140' , 'USD144', 'USD145', 'MBAP', 'QR/QR', 'QR/BC')
        AND UCR.DTAC_RWRD_FLAG = 'Y' 
        AND UPPER(UCR.STAT) = 'FAIL' 
        AND COALESCE(MC.CMPGN_ID , UCR.CMPGN_ID) IS NOT NULL
      GROUP BY 1,2
    ) AS P
    GROUP BY 1,2
    -- QUALIFY RANK_ID  BETWEEN 1 AND 20  
) T 
where T.RANK_ID  BETWEEN 1 AND 20
) SRC
ORDER BY CMPGN_TYPE,RANK_ID
;  
"
# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi
