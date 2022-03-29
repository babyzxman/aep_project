#------------------------------------------------------------------------------
#-- Script Name    : Export_MTD_ANAPLAN_DTAC.sh
#-- Description    : Q105909 Business Planning Tool
#-- Script Author  : Nattapong Pengsanfu.
#-- Process Name   : P_OB_MTD_ANAPLAN_DTAC_M
#-- File Name      : YYYYMM_BI_MTD_Revenue_ANAPLAN_DTAC.csv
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

echo 'Date,Parameter Name,Value' > ${Output_Path}/${FullFileNameTmp1}

SCRIPT="  
/*SELECT COALESCE(CAST('Date' AS VARCHAR(255)),'')||','||
     COALESCE(CAST('Parameter Name' AS VARCHAR(255)),'')||','||
	 COALESCE(CAST('Value' AS VARCHAR(255)),'')
from (SELECT 'A' AS AA) AS A;
*/

SELECT COALESCE(TO_CHAR(DAY_ID::DATE,'YYYY-MM-DD'),'')||','||
     COALESCE(CAST(PARAMETER_NAME AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(TRIM(CASE WHEN MTD_VAL = 0 THEN '0.0000' ELSE MTD_VAL||'' END) AS VARCHAR(255)),'')
FROM(
SELECT SEQ
,DAY_ID
,TRIM(PARAMETER_NAME) AS PARAMETER_NAME
,SUM(MTD_VAL) AS MTD_VAL
from (

select 1 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Gross Add - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 2 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Revenue - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 3 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Gross Add - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 4 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Active Caller - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 5 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Revenue - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 6 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Active Caller - Total' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 7 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Active Caller - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 8 AS Seq,  '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Total Revenue' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 9 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Monthly Fee' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 10 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - Voice' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 11 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - Data' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 12 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - CPA' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 13 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - DOB' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 14 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - IR' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 15 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - SMS' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 16 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Excess Charge - MMS' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 17 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Topping' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 18 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Average Pack Fee - Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 19 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Average Pack Fee - Non Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 20 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Gross Add - Online' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 21 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Gross Add - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 22 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Churn - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 23 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Gross Add - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 24 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Churn - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 25 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Churn - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 26 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Prepaid Churn - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL
select 27 AS Seq, '${BUSINESSDATE}' as DAY_ID, CAST ('MTD Postpaid Churn - Online' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   from (SELECT 'A' AS AA) AS A UNION ALL

SELECT * FROM (
SELECT CASE WHEN Parameter_Name = 'MTD Prepaid Gross Add - Tourist' THEN 1
            WHEN Parameter_Name = 'MTD Prepaid Revenue - Tourist' THEN 2
            WHEN Parameter_Name = 'MTD Prepaid Gross Add - Migrant' THEN 3
            WHEN Parameter_Name = 'MTD Prepaid Active Caller - Migrant' THEN 4
            WHEN Parameter_Name = 'MTD Prepaid Revenue - Migrant' THEN 5
            WHEN Parameter_Name = 'MTD Prepaid Active Caller - Total' THEN 6
            WHEN Parameter_Name = 'MTD Prepaid Active Caller - Mass' THEN 7
            WHEN Parameter_Name = 'MTD Postpaid Total Revenue' THEN 8
            WHEN Parameter_Name = 'MTD Postpaid Monthly Fee' THEN 9
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - Voice' THEN 10
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - Data' THEN 11
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - CPA' THEN 12
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - DOB' THEN 13
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - IR' THEN 14
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - SMS' THEN 15
            WHEN Parameter_Name = 'MTD Postpaid Excess Charge - MMS' THEN 16
            WHEN Parameter_Name = 'MTD Postpaid Topping' THEN 17
            WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Pre2Post' THEN 18
            WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Non Pre2Post' THEN 19
            WHEN Parameter_Name = 'MTD Postpaid Gross Add - Online' THEN 20
            WHEN Parameter_Name = 'MTD Postpaid Gross Add - Corporate' THEN 21
            WHEN Parameter_Name = 'MTD Postpaid Churn - Corporate' THEN 22
            WHEN Parameter_Name = 'MTD Postpaid Gross Add - SME' THEN 23
            WHEN Parameter_Name = 'MTD Postpaid Churn - SME' THEN 24
            WHEN Parameter_Name = 'MTD Prepaid Churn - Tourist' THEN 25
            WHEN Parameter_Name = 'MTD Prepaid Churn - Migrant' THEN 26
            WHEN Parameter_Name = 'MTD Postpaid Churn - Online' THEN 27 END as Seq
,'${BUSINESSDATE}' AS DAY_ID 
,Parameter_Name
,MTD_VAL
FROM ${TGTVDB}.OB_DAIL_FIN_PLANNING
WHERE DAY_ID = DATE '${BUSINESSDATE}'
-- AND Seq BETWEEN 1 and 28 
AND COMP_CD = 10
) T
WHERE T.Seq BETWEEN 1 and 28

) AS MM  
GROUP BY SEQ ,DAY_ID ,PARAMETER_NAME ) MM2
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
