#------------------------------------------------------------------------------
#-- Script Name    : Export_MNTH_SUBSIDY_ANAPLAN.sh
#-- Description    : Q105909 Business Planning Tool
#-- Script Author  : Nattapong Pengsanfu.
#-- Process Name   : P_OB_MMTH_SUBSIDY_ANAPLAN_DTAC_M
#-- File Name      : YYYYMM_BI_Monthly_Subsidy_ANAPLAN.csv
#-- Created Date   : 2018-10-16
#-- Change Log     : 
#------------------------------------------------------------------------------

###################################### Get Varible Parameter #####################################
. ~${LOGNAME}/EDW.cfg

TOTAL_ROWS=0

Usage()
{
        echo "usage: ${PROGNAME} [Process Name] [Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}

if [ $# -eq 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
else
        Usage
        return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

###################################### Get Configuration file ####################################
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

##########################################MAIN##########################################
B_YEAR=`echo ${BUSINESSDATE} | cut -b1-4`
B_MNTH=`echo ${BUSINESSDATE} | cut -b6-7`
B_DATE=`echo ${BUSINESSDATE} | cut -b9-10`

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

Output_Path="$(dirname ${EXPORT_FILE})"
Output_File="$(basename ${EXPORT_FILE})"
Output_Filename=`echo "${Output_File}" | cut -d'.' -f1`
 
Output_Sync="${Output_Filename}.ctl"
Output_Tmp1="${Output_Filename}.tmp1"
StampLog=$(date +'%Y%m%d')

FullFileName=${Output_Path}/${Output_File}
FullFileNameTmp1=${Output_Tmp1}
FullFileName_CLT=${Output_Path}/${Output_Sync}

echo 'DATE,Brand,Company Code,Units,Sum of RRP Ex VAT,Sum of Amount Ex VAT,Subsidy Amount' > ${Output_Path}/${FullFileNameTmp1}

SCRIPT="  

SELECT 
COALESCE(CAST(DOCUMENT_DATE AS VARCHAR(255)),'')||','||
COALESCE(CAST(BRAND AS VARCHAR(255)),'')||','||
COALESCE(CAST(COMPANY_CODE AS VARCHAR(255)),'')||','||
COALESCE(CAST(UNIT AS VARCHAR(255)),'')||','||
COALESCE(CAST(RRP_EX_VAT AS VARCHAR(255)),'')||','||
COALESCE(CAST(AMT_EX_VAT AS VARCHAR(255)),'')||','||
COALESCE(CAST(SUBSDY_AMT AS VARCHAR(255)),'')
FROM(
SELECT 
TO_CHAR(LAST_DAY('${BUSINESSDATE}'::DATE),'YYYYMMDD') AS DOCUMENT_DATE
,BRAND AS BRAND
,CASE WHEN UPPER(COMPANY_CODE) = 'DTAC' THEN 'DTAC'
      WHEN UPPER(COMPANY_CODE) = 'DDM' THEN 'DDM'
	  WHEN UPPER(COMPANY_CODE) = 'FRN' THEN 'DTN' 
	  WHEN UPPER(COMPANY_CODE) = 'DTN' THEN 'DTN' 
	  ELSE UPPER(COMPANY_CODE) END AS COMPANY_CODE
,CAST(SUM( CASE WHEN TRAN_TYPE = 'SR' THEN -1 WHEN TRAN_TYPE = 'SL' THEN 1 ELSE 0 END )AS DECIMAL(38,4) ) AS UNIT
,CAST(sum(zeroifnull(CAST(UNIT_SELLING_PRICE AS DECIMAL(38,4))*100/107)*CASE WHEN TRAN_TYPE = 'SR' THEN -1 WHEN TRAN_TYPE = 'SL' THEN 1 END)AS DECIMAL(38,4) ) AS RRP_EX_VAT
,CAST(SUM(zeroifnull(CAST(SALE_AMOUNT AS DECIMAL(38,4))*100/107))AS DECIMAL(38,4) ) AS AMT_EX_VAT
,CAST(( SUM(zeroifnull(CAST(SALE_AMOUNT AS DECIMAL(38,4))*100/107))) 
- ( SUM(CASE WHEN CHNL_SUB_TYPE_DESC IN ('Device Master Dealer','dtac Center') 
             THEN (zeroifnull(CAST(UNIT_SELLING_PRICE AS DECIMAL(38,4))*100/107) - zeroifnull(CAST(SELL_IN_PRICE_FOFO AS DECIMAL(38,4))*100/107))
			  * CASE WHEN TRAN_TYPE = 'SR' THEN -1 ELSE 1 END ELSE 0 END )
) + ( SUM(zeroifnull(CAST(DTAC_COST_AMOUNT AS DECIMAL(38,4))*100/107)))AS DECIMAL(38,4) )  AS SUBSDY_AMT
FROM ${DB_AGG}.DAIL_SELL_OUT_IMEI
WHERE DOCUMENT_DATE BETWEEN DATE '${START_OF_MONTH}' AND  DATE'${END_OF_MONTH}'
  AND BRAND IS NOT NULL
GROUP BY 1,2,3) AS AAA;

"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
   fi
   
cat ${FullFileName} >> ${Output_Path}/${FullFileNameTmp1}
mv ${Output_Path}/${FullFileNameTmp1} ${FullFileName}

   TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT})
   TGTCONT=`wc -l ${FullFileName}|awk '{print $1}'`
            
   
   iecho "INF: See Export File ${FullFileName} " | tee -a ${LOGFILE}
        
   ACTIVITY_COUNT=${TOTAL_ROWS}

   echo ${Output_File}'|'${ACTIVITY_COUNT} > ${FullFileName_CLT}


   FullFileName="${FullFileName} ${FullFileName_CLT}"

return 0
