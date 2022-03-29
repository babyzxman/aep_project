#------------------------------------------------------------------------------
#-- Script Name    : Export_MNTH_ANAPLAN_DTAC.sh
#-- Description    : Q105909 Business Planning Tool
#-- Script Author  : Nattapong Pengsanfu.
#-- Process Name   : P_OB_MNTH_ANAPLAN_DTAC_M
#-- File Name      : YYYYMM_BI_Monthly_Revenue_ANAPLAN_DTAC.csv
#-- Created Date   : 2018-08-08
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

echo 'Month,Parameter Name,Value' > ${Output_Path}/${FullFileNameTmp1}

SCRIPT="  

SELECT COALESCE(CAST( END_OF_MONTH AS VARCHAR(255)),'')||','||
     COALESCE(CAST(TRIM(PARAMETER_NAME) AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(TRIM(CASE WHEN VAL = 0 THEN '0.0000' ELSE TO_CHAR(VAL,'FM99999990.9990')||'' END) AS VARCHAR(255)),'')
FROM(
SELECT SEQ
,END_OF_MONTH
,PARAMETER_NAME
,SUM(VAL) AS VAL
from (

select 1 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   from  (SELECT 'A' AS AA) AS A  UNION ALL
select 2 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Gross Add' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 3 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 4 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Subs' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 5 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Gross Add - Port-in' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 6 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Gross Add - Normal Gross Add' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 7 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Churn - PO2PP' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 8 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Churn - Forced Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 9 AS Seq,  '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Churn - Port Out' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 10 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Churn - Switch Off' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 11 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Total Minutes - Prepaid' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 12 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Total Minutes - Postpaid' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 13 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Data Usage (MB) - Prepaid: Total' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 14 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Data Usage (MB) - Postpaid: Total' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 15 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Data User - Prepaid: Total' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 16 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Data User - Postpaid: Total' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 17 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Gross Add' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 18 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 19 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Subs Migration (from outflow)' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 20 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Pre2Post Accumulate Outflow Revenue' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
-- Add New
select 21 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Prepaid Gross Add (Management report slide)' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 22 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Postpaid Subs' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 23 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Total Subscription' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL
select 24 AS Seq, '${END_OF_MONTH}' as END_OF_MONTH, CAST ('Monthly - Total Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   FROM (SELECT 'A' AS AA) AS A UNION ALL


SELECT * FROM (
        SELECT CASE WHEN Parameter_Name = 'Monthly - Pre2Post' THEN 1
            WHEN Parameter_Name = 'Monthly - Prepaid Gross Add' THEN 2
            WHEN Parameter_Name = 'Monthly - Prepaid Churn' THEN 3
            WHEN Parameter_Name = 'Monthly - Prepaid Subs' THEN 4
            WHEN Parameter_Name = 'Monthly - Postpaid Gross Add - Port-in' THEN 5
            WHEN Parameter_Name = 'Monthly - Postpaid Gross Add - Normal Gross Add' THEN 6
            WHEN Parameter_Name = 'Monthly - Postpaid Churn - PO2PP' THEN 7
            WHEN Parameter_Name = 'Monthly - Postpaid Churn - Forced Churn' THEN 8
            WHEN Parameter_Name = 'Monthly - Postpaid Churn - Port Out' THEN 9
            WHEN Parameter_Name = 'Monthly - Postpaid Churn - Switch Off' THEN 10
            WHEN Parameter_Name = 'Monthly - Total Minutes - Prepaid' THEN 11
            WHEN Parameter_Name = 'Monthly - Total Minutes - Postpaid' THEN 12
            WHEN Parameter_Name = 'Monthly - Data Usage (MB) - Prepaid: Total' THEN 13
            WHEN Parameter_Name = 'Monthly - Data Usage (MB) - Postpaid: Total' THEN 14
            WHEN Parameter_Name = 'Monthly - Data User - Prepaid: Total' THEN 15
            WHEN Parameter_Name = 'Monthly - Data User - Postpaid: Total' THEN 16
            WHEN Parameter_Name = 'Monthly - Postpaid Gross Add' THEN 17
            WHEN Parameter_Name = 'Monthly - Postpaid Churn' THEN 18 
			WHEN Parameter_Name = 'Monthly - Prepaid Subs Migration (from outflow)' THEN 19
            WHEN Parameter_Name = 'Monthly - Prepaid Pre2Post Accumulate Outflow Revenue' THEN 20
			WHEN Parameter_Name = 'Monthly - Prepaid Gross Add (Management report slide)' THEN 21
			WHEN Parameter_Name = 'Monthly - Postpaid Subs' THEN 22
			WHEN Parameter_Name = 'Monthly - Total Subscription' THEN 23
			WHEN Parameter_Name = 'Monthly - Total Churn' THEN 24
			END as Seq
,'${END_OF_MONTH}' AS END_OF_MONTH 
,Parameter_Name
,VAL
FROM ${TGTVDB}.OB_MNTH_FIN_PLANNING
WHERE MNTH_ID = ${G_MNTH}
-- AND Seq BETWEEN 1 and 24 
AND COMP_CD = 10
) T
WHERE T.Seq BETWEEN 1 and 24

) AS MM  
GROUP BY SEQ ,END_OF_MONTH ,PARAMETER_NAME ) MM2
ORDER BY SEQ;
"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

cat ${FullFileName} >> ${Output_Path}/${FullFileNameTmp1}
mv ${Output_Path}/${FullFileNameTmp1} ${FullFileName}



RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
   fi
   
   TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT})
   TGTCONT=`wc -l ${FullFileName}|awk '{print $1}'`
            
   
   iecho "INF: See Export File ${FullFileName} " | tee -a ${LOGFILE}
        
   ACTIVITY_COUNT=${TOTAL_ROWS}

   echo ${Output_File}'|'${ACTIVITY_COUNT} > ${FullFileName_CLT}
       
iFullLogName=${FullFileName_CLT}

return 0



