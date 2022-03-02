#!/bin/ksh
##################################################################################################
# Script Name   : Export_OB_PKG_MAST_CMP.sh
# Description   : export master pakage file to landing zone for contextual marketing
# Script Author : Thanapol P..
# Created Date  : 2014-09-11
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2014-09-18: ThanapolP ==> Additional Fixed keyword
# 2017-06-07: Paradee L.  - Add column PKG_FUP_MAX_SPEED,PKG_FUP_THROTTLE_SPEED,PKG_FUP_QUOTA
# 2018-04-02: Sunisa N.   - Modify field to check package hierarchy (Q103663 package hierarchy)
# 2018-06-01: Maytavee    - Add new 2 column PKG_GRP , FEE_EXCL_VAT  (Q105209: [Postpaid Discovery])
# 2019-11-26: Nattawut K   [Interim solution] To fill value "dtacgo" category in column of main package hierarchy
# 2020-06-16: Sunisa N.   - Add PKG_SEG from package master file to support NonTopping Execution  
# 2021-01-08: Suebsakul A. - Migrate to Vertica
# 2021-05-12: Sunisa N.   - Flexy project : Add column FLEXY_SCENARIO, FLEXY_SOCIAL, FLEXY_ENT, FLEXY_SHOPPING, FLEXY_GAME
# 2021-11-03: Naruebej H. - Modify PKG_DATA_TYPE column
# 2021-11-22: Anon Y.     - Modify PKG_DATA_TYPE column
# 2022-02-23: Maytavee J.     - Modify Main Package Column : SPEED_TYPE to Column : PKG_FUP_TYPE
##################################################################################################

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
 
#Output_Sync="${Output_Filename}.ctl"
StampLog=$(date +'%Y%m%d')

FullFileName=${Output_Path}/${Output_File}
#FullSyncFileName=${Output_Path}/${Output_Sync}

SCRIPT="  
SELECT COALESCE(CAST(TRIM(PKG_CD) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PKG_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(SETUP_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PROD_CAT) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PROD_SUB_CAT) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(VC_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(DATA_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(CYCL_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(RCUR_PRD AS VARCHAR (255)), '')
,COALESCE(CAST(BENEFIT_PRD_AMT_DAY::DECIMAL(18,2) AS VARCHAR (255)), '')
,COALESCE(CAST(CAST(ROUND(PKG_FEE_INCL_VAT,2) AS DECIMAL(18,2)) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(SPEED_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(MAX_SPEED_KB::DECIMAL(18,2) AS VARCHAR (255)), '')
,COALESCE(CAST(THROTTLE_SPEED_KB::DECIMAL(18,2) AS VARCHAR (255)), '')
,COALESCE(CAST(VC_ONNET_MIN AS VARCHAR (255)), '')
,COALESCE(CAST(VC_ANYNET_MIN AS VARCHAR (255)), '')
,COALESCE(CAST(DATA_MB AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PKG_GRP) AS VARCHAR (255)), '')
,COALESCE(CAST(FEE_EXCL_VAT::DECIMAL(18,2) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PKG_SEG) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(AUTO_RECURRING_FLAG) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(PKG_CMPGN_TYPE) AS VARCHAR (255)), '')
,COALESCE(CAST(FLEXY_SCENARIO AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(FLEXY_SOCIAL) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(FLEXY_ENT) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(FLEXY_SHOPPING) AS VARCHAR (255)), '')
,COALESCE(CAST(TRIM(FLEXY_GAME) AS VARCHAR (255)), '')

FROM (SELECT DIM.PKG_CD
        ,'Additional' AS PKG_TYPE
        ,DIM.SETUP_TYPE  
        ,DIM.PROD_CAT 
        ,DIM.PROD_SUB_CAT 
	,DIM.VC_TYPE
--	,DIM.DATA_TYPE
        ,CASE WHEN LEFT(MASTER.PACKAGE_CODE,1) = '1' THEN MASTER.DATA_TYPE
                ELSE DIM.DATA_TYPE
         END AS DATA_TYPE
	,DIM.CYCL_TYPE
	,DIM.RCUR_PRD
	,DIM.BENEFIT_PRD_AMT_DAY
	,DIM.PKG_FEE_INCL_VAT
	,DIM.SPEED_TYPE
	,DIM.MAX_SPEED_MB*1024 AS MAX_SPEED_KB
	,DIM.THROTTLE_SPEED_KB
	,DIM.VC_ONNET_MIN
	,DIM.VC_ANYNET_MIN
	,DIM.DATA_MB
        -- ,CAST(TRIM (CASE WHEN PROD_CAT = 'IR' AND RegExp_Similar(PROD_NM,'.*_z[0-9].*','c') = 1 
        ,CAST(TRIM (CASE WHEN DIM.PROD_CAT = 'IR' AND REGEXP_LIKE(DIM.PROD_NM,'.*_z[0-9].*')
                         THEN 'Z' || SUBSTR(DIM.PROD_NM,position('_z' IN DIM.PROD_NM)+2,1) 
         ELSE 'N/A' END )  AS VARCHAR(100))  AS PKG_GRP
	,DIM.PKG_FEE_EXCL_VAT AS FEE_EXCL_VAT
	,CAST(NULL AS VARCHAR(50)) AS PKG_SEG
	,DIM.AUTO_RECURRING_FLAG AS AUTO_RECURRING_FLAG
        ,CAST(CASE WHEN DIM.PROD_NM LIKE 'LAC_%%'  THEN 'LACTASOY' ELSE NULL END AS VARCHAR(50)) AS PKG_CMPGN_TYPE                
        ,0 AS FLEXY_SCENARIO
        ,NULL AS FLEXY_SOCIAL
        ,NULL AS FLEXY_ENT
        ,NULL AS FLEXY_SHOPPING
        ,NULL AS FLEXY_GAME

      FROM  ${OLPDB}.DIM_PROD AS DIM
      LEFT JOIN DTPVTT_CI.CVM_PO_MAIN_MASTER AS MASTER
        ON DIM.PKG_CD = MASTER.PACKAGE_CODE
 
      WHERE SUBSTRING(PROD_ID , 1,2) = '02' 
--      AND   DIY_PKG_FLAG = 'N'
--      JOIN  ${UTLDB}.SK_PROD AS SK
--      ON    DIM.PROD_ID = SK.EDW_KEY
--      AND   SUBSTR(SK.SOURCE_KEY,1,7) = 'PKPL_02'
      UNION
      SELECT DIM.PKG_CD
        ,'Main' AS PKG_TYPE
	,'N/A' AS SETUP_TYPE 
        ,'N/A' AS PROD_CAT
	,'N/A' AS PROD_SUB_CAT
	,DIM.PKG_VC_TYPE AS VC_TYPE
	,DIM.PKG_DATA_TYPE AS DATA_TYPE
    --    ,CASE WHEN LEFT(MASTER.PACKAGE_CODE,1) = '1' THEN MASTER.DATA_TYPE
    --            ELSE DIM.PKG_DATA_TYPE
    --     END AS DATA_TYPE
	,'N/A' AS CYCL_TYPE
	,NULL AS RCUR_PRD
	,NULL AS BENEFIT_PRD_AMT_DAY
	,CASE WHEN DIM.PKG_ACCT_TYPE = 'PREPAID'  THEN DIM.PKG_FEE
              WHEN DIM.PKG_ACCT_TYPE = 'POSTPAID' THEN DIM.PKG_FEE*107/100
              ELSE DIM.PKG_FEE
         END AS PKG_FEE_INCL_VAT
	,PKG_FUP_TYPE AS SPEED_TYPE
        ,CASE WHEN CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_MAX_SPEED , 'K', ':K:')  ,'M',':M:'),':',2))   AS VARCHAR(50))  = 'M' 
              THEN CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_MAX_SPEED , 'K', ':K:')  ,'M',':M:'),':',1))   AS DECIMAL(18,2)) *1024.00
              ELSE CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_MAX_SPEED , 'K', ':K:')  ,'M',':M:'),':',1))  AS DECIMAL(18,2))
         END AS MAX_SPEED_KB
        ,CASE WHEN CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_THROTTLE_SPEED , 'K', ':K:')  ,'M',':M:'),':',2))   AS VARCHAR(50))  = 'M' 
              THEN CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_THROTTLE_SPEED , 'K', ':K:')  ,'M',':M:'),':',1))   AS DECIMAL(18,2)) *1024.00
              ELSE  CAST(TRIM(SPLIT_PART(REPLACE(REPLACE(DIM.PKG_FUP_THROTTLE_SPEED , 'K', ':K:')  ,'M',':M:'),':',1))   AS DECIMAL(18,2)) 
         END AS THROTTLE_SPEED_KB
	,NULL AS VC_ONNET_MIN
	,NULL AS VC_ANYNET_MIN
	,NULL AS DATA_MB
	,CAST(TRIM(CASE WHEN DIM.PKG_NM LIKE '%%dtacGO%%'  THEN 'DTACGO' ELSE COALESCE(DIM.PKG_GRP,'N/A') END) AS VARCHAR(100)) AS PKG_GRP
	,CASE WHEN DIM.PKG_ACCT_TYPE = 'POSTPAID' THEN PKG_FEE
	      WHEN DIM.PKG_ACCT_TYPE = 'PREPAID'  THEN DIM.PKG_FEE*107/100
	      END AS FEE_EXCL_VAT  
  	,DIM.PKG_SEG
	,CAST(NULL AS VARCHAR(50)) AS AUTO_RECURRING_FLAG
        ,CAST(NULL AS VARCHAR(50))  AS PKG_CMPGN_TYPE
        ,NULL AS FLEXY_SCENARIO
        ,NULL AS FLEXY_SOCIAL
        ,NULL AS FLEXY_ENT
        ,NULL AS FLEXY_SHOPPING
        ,NULL AS FLEXY_GAME

      FROM  ${OLPDB}.DIM_OFFER DIM
      LEFT JOIN DTPVTT_CI.CVM_PO_MAIN_MASTER AS MASTER
        ON DIM.PKG_CD = MASTER.PACKAGE_CODE
      WHERE SUBSTR(DIM.OFFER_ID,1,2) = '02'

      UNION 
      SELECT 
         PKG_CD||'_'||CAST(PKG_SNRO_ID AS VARCHAR(10)) AS PKG_CD
        ,'Additional' AS PKG_TYPE
        ,SETUP_TYPE
        ,PROD_CAT
        ,PROD_SUB_CAT
        ,VC_TYPE
        ,DATA_TYPE
        ,CYCL_TYPE
        ,RCUR_PRD
        ,BENEFIT_PRD_AMT_DAY
        ,PKG_FEE_INCL_VAT
        ,SPEED_TYPE
        ,MAX_SPEED_MB*1024 AS MAX_SPEED_KB
        ,THROTTLE_SPEED_KB
        ,VC_ONNET_MIN
        ,VC_ANYNET_MIN
        ,DATA_MB
        ,'N/A' AS PKG_GRP
        ,PKG_FEE_EXCL_VAT AS FEE_EXCL_VAT
        ,CAST(NULL AS VARCHAR(50)) AS PKG_SEG
        ,AUTO_RECURRING_FLAG AS AUTO_RECURRING_FLAG
        ,CAST(CASE WHEN PROD_NM LIKE 'LAC_%%'  THEN 'LACTASOY' ELSE NULL END AS VARCHAR(50)) AS PKG_CMPGN_TYPE
        ,PKG_SNRO_ID AS FLEXY_SCENARIO
        ,FLEXY_SOCIAL
        ,FLEXY_ENT
        ,FLEXY_SHOPPING
        ,FLEXY_GAME

      FROM ${OLPDB}.DIM_PROD_DIY AS DIM
      WHERE SUBSTRING(PROD_ID , 1,2) = '02'
      AND   DIY_PKG_FLAG = 'Y'

) A
ORDER BY 1 ASC
;
"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
   fi
       TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT})
       TGTCONT=`wc -l ${FullFileName}|awk '{print $1}'`
            
   chkdataover=`wc -l ${FullFileName}|awk '{print $1}'`
   if [ ${chkdataover} -eq 0 ]
   then
     iecho "ERR: Please Check Data on Table ${OLPDB}.DIM_OFFER or ${OLPDB}.DIM_PROD" | tee -a ${LOGFILE}
     return 9
   fi
   
   iecho "INF: See Export File ${FullFileName} " | tee -a ${LOGFILE}
   
#   BYTETGTFILE=` ls -l   ${FullFileName} |awk '{print $5}'`     
#   echo  "${Output_File} -> ${BYTETGTFILE} bytes Unloaded ${TOTAL_ROWS} records"  > ${FullSyncFileName}
#   RETURN_CODE=$?
#   if [ ${RETURN_CODE} -ne 0 ]
#   then
#       iecho "ERR: Export Sync file Fail" | tee -a ${LOGFILE}
#       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
#       return 9
#   fi
            
#   iecho "INF: See Export Sync File ${FullSyncFileName} " | tee -a ${LOGFILE}
     
   ACTIVITY_COUNT=${TOTAL_ROWS}
       
return 0

