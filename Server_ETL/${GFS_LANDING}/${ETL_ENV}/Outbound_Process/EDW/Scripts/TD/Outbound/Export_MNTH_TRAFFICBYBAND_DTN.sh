#------------------------------------------------------------------------------
#-- Script Name    : Export_MNTH_TRAFFICBYBAND_DTN.sql
#-- Description    : Q105909 Business Planning Tool
#-- Script Author  : Watcharin Ko.
#-- Process Name   : P_OB_MNTH_TRAFFICBYBAND_DTN_M
#-- File Name      : YYYYMM_BI_TrafficByBand_ANAPLAN_DTN.csv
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

--Detail
SELECT COALESCE(CAST(MNTH_ID                                                 AS VARCHAR(255)),'')||','||
       COALESCE(CAST(PARAMETER_NAME                                          AS VARCHAR(255)),'')||','||
       COALESCE(TO_CHAR(VAL::DECIMAL(18,4)),'')
FROM (
      SELECT MAX(SEQ) AS SEQ
            ,MNTH_ID
            ,PARAMETER_NAME
            ,SUM(VAL) AS VAL
      FROM (
--Parameter Name
            SELECT  1 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 2G (1.8GHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  2 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 3G (850MHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  3 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 3G (2.1GHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  4 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 4G (1.8GHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  5 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 4G (2.1GHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  6 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - 4G (2.3GHz)' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  7 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Voice Traffic - Blank'       AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  8 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 2G (1.8GHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT  9 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 3G (850MHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 10 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 3G (2.1GHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 11 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 4G (1.8GHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 12 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 4G (2.1GHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 13 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - 4G (2.3GHz)'  AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 14 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('Data Traffic - Blank'        AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 15 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('2G Voice traffic - Reported' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 16 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('3G Voice traffic - Reported' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL
            SELECT 17 AS SEQ, '${END_OF_MONTH}' AS MNTH_ID, CAST('4G Voice traffic - Reported' AS VARCHAR(255)) AS PARAMETER_NAME, CAST( 0 AS DECIMAL(18,4)) AS VAL FROM (SELECT 'A' AS AA) AS A UNION ALL

--Voice Traffic & Data Traffic
            SELECT 0  AS SEQ
                  ,'${END_OF_MONTH}' AS MNTH_ID
                  ,CASE WHEN UPPER(DC.CALL_TYPE_GRP) = 'DATA' THEN 'Data'
                        WHEN UPPER(DC.CALL_TYPE_GRP) = 'VOICE' THEN 'Voice'
                   END || ' Traffic - ' || CASE WHEN COALESCE(FM.NTWK_CONN,'Blank') = '2G' THEN '2G (1.8GHz)'
                                                WHEN COALESCE(FM.NTWK_CONN,'Blank') = '3G 850MHz' THEN '3G (850MHz)'
                                                WHEN COALESCE(FM.NTWK_CONN,'Blank') = '3G 2100MHz' THEN '3G (2.1GHz)'
                                                WHEN COALESCE(FM.NTWK_CONN,'Blank') = '4G 1800MHz' THEN '4G (1.8GHz)'
                                                WHEN COALESCE(FM.NTWK_CONN,'Blank') = '4G 2100MHz' THEN '4G (2.1GHz)'
                                                WHEN COALESCE(FM.NTWK_CONN,'Blank') = '4G 2300MHz' THEN '4G (2.3GHz)'
                                                ELSE COALESCE(FM.NTWK_CONN,'Blank')
                                           END AS PARAMETER_NAME
                  ,SUM(CASE WHEN DC.CALL_TYPE_GRP = 'Voice' THEN CAST(FM.SUM_OF_ACTL_DUR AS DECIMAL(18,4))
                            WHEN DC.CALL_TYPE_GRP = 'DATA'  THEN CAST(FM.SUM_OF_ACTL_VOL AS DECIMAL(18,4)) / 1048576 
                            ELSE 0
                       END
                      ) AS VAL
            FROM ${OLPDB}.FCT_USG_MNTH AS FM
            INNER JOIN ${OLPDB}.DIM_CALL_TYPE AS DC
            ON FM.USG_SRVC_PROD_ID = DC.USG_SRVC_PROD_ID
            WHERE FM.DT = ADD_MONTHS(TO_CHAR((CAST( '${G_MNTH}' AS VARCHAR(8)) || '01' )::DATE,'YYYYMMDD')::DATE, 1) -
                          EXTRACT(DAY FROM ADD_MONTHS(TO_CHAR((CAST( '${G_MNTH}' AS VARCHAR(8)) || '01' )::DATE,'YYYYMMDD')::DATE, 1))
            AND FM.SRC = 'CDR'
            AND DC.CALL_TYPE_GRP IN ( 'Voice' ,'DATA'  )
            AND FM.INCMNG_OUTGNG_IND = 'Outgoing'
            AND FM.COMP_SHRT_NM = 'TriNet'
            GROUP BY 1,2,3

UNION ALL

--Voice Traffic - Reported
            SELECT 0  AS SEQ
                  ,'${END_OF_MONTH}' as MNTH_ID
                  ,TRIM(NTWK_CONN) ||' Voice traffic - Reported' AS PARAMETER_NAME
                  ,CAST(CAST(CAST(SUM_OF_ACTL_DUR / TOTAL_AMT_EXCLUDE_NA AS DECIMAL(18,4)) * TOTAL_AMT_NA AS DECIMAL(18,4)) + SUM_OF_ACTL_DUR AS DECIMAL(18,4)) AS VAL
            FROM (
                  SELECT CAST((TO_CHAR(FUM.DT, 'YYYYMM')||'') AS INT)  AS MNTH_ID
                        ,COALESCE(SUBSTR(FUM.NTWK_CONN,1,2),'NA' ) AS NTWK_CONN
                        ,SUM(CAST(FUM.SUM_OF_ACTL_DUR AS DECIMAL(18,4))) AS SUM_OF_ACTL_DUR
                        ,SUM(SUM(CASE WHEN FUM.NTWK_CONN IS NOT NULL THEN CAST(FUM.SUM_OF_ACTL_DUR AS DECIMAL(18,4)) ELSE 0.0000 END)) OVER (PARTITION BY CAST((TO_CHAR(FUM.DT, 'YYYYMM')||'') AS INT)) AS TOTAL_AMT_EXCLUDE_NA
                        ,SUM(SUM(CASE WHEN FUM.NTWK_CONN IS NULL THEN CAST(FUM.SUM_OF_ACTL_DUR AS DECIMAL(18,4)) ELSE 0.0000 END)) OVER(PARTITION BY CAST((TO_CHAR(FUM.DT, 'YYYYMM')||'') AS INT)) AS TOTAL_AMT_NA
                  FROM ${OLPDB}.FCT_USG_MNTH AS FUM
                  INNER JOIN ${OLPDB}.DIM_CALL_TYPE AS DCT
                  ON  (DCT.USG_SRVC_PROD_ID = FUM.USG_SRVC_PROD_ID)
                  AND (FUM.DT BETWEEN DATE '${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
                  AND  FUM.SRC = 'CDR'
                  AND  FUM.INCMNG_OUTGNG_IND  = 'Outgoing' )
                  WHERE COALESCE(DCT.CALL_NATION,'No Information') = 'Domestic'
                  AND COALESCE(DCT.CALL_TYPE_SUB_GRP,'No Information') = 'Voice'
                  AND FUM.COMP_SHRT_NM = 'TriNet'
                  -- edit by G-ABLE TEAM
                  AND  NOT EXISTS ( SELECT SDSP.SUBR_ID
                                    FROM  ${OLPDB}.SNP_DAIL_SUBR_PROFL AS SDSP
                                    WHERE SDSP.SBSCRPN_CLASS_CD IN ('V', 'S')
                                    AND SDSP.DT = DATE'${END_OF_MONTH}'
                                    AND FUM.SUBR_ID = SDSP.SUBR_ID )
                  GROUP BY MNTH_ID, NTWK_CONN
                 ) AS A
            WHERE A.NTWK_CONN <> 'NA'

          ) AS MM
GROUP BY MNTH_ID,PARAMETER_NAME


     ) AS MM2
ORDER BY SEQ ;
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


