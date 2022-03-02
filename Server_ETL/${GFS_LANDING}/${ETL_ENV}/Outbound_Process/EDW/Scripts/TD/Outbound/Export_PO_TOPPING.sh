#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PO_TOPPING.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: PO_TOPPING.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


Output_path="/gfs_landing1/OUTPUT/USERDATA/SALEPREF"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register.txt #### 
FileName="PO_TOPPING.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_TOPPING.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
--------------------------------------------------------------------------------------------------
---- TEMP_DATE
--------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DATE3 ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -2 - (extract (day from current_date-2) -1),-1) AS LAST_MNTH_ST,
		ADD_MONTHS(((Current_date) -2),-1) AS LAST_MNTH_DT,
		ADD_MONTHS(CURRENT_DATE -2 - (extract (day from current_date-2) -1),0) AS CURR_MNTH_ST,
		ADD_MONTHS(((Current_date) -2),0) AS CURR_MNTH_DT,
		CAST(TO_CHAR(ADD_MONTHS(CURRENT_DATE -2 - (extract (day from current_date-2) -1),0), 'YYYYMM') AS INT) AS M_Profile  ---202011

)SEGMENTED BY HASH(CURR_MNTH_ST)ALL NODES;

----MNTH_ID_PROFILE-----
CREATE LOCAL TEMPORARY TABLE TEMP_MNTH_ID_PROFI ON COMMIT PRESERVE ROWS AS 
(
SELECT *
FROM  DTPVTT_PO.RET_USER_PROFL 
WHERE MNTH_ID IN (SELECT MAX(MNTH_ID) FROM DTPVTT_PO.RET_USER_PROFL ) 

)SEGMENTED BY HASH(USER_LAN)ALL NODES;

------------------------------------------------------------------------------------------
--- LOCATION
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_INFO3 ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM DTPVTA.MAST_DMS_PRTNR_INFO

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

--- DMS_ADDRES
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_ADDR ON COMMIT PRESERVE ROWS AS 
(
SELECT
A.PRTNR_ID
, SUBSTR(CAST(A.TAMBON_CD AS VARCHAR(10)) ,5,2) AS TAMBON_CD
, SUBSTR(CAST(A.AMPHUR_CD AS VARCHAR(10)) ,3,2) AS AMPHUR_CD
, A.PROVINCE_CD

FROM DTPVTA.MAST_DMS_PRTNR_ADDR AS A
WHERE UPPER(A.ADDR_TYPE) LIKE '%SHOP%'

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

--- DMS_CLSTR
CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST3 ON COMMIT PRESERVE ROWS AS 
(
SELECT *
FROM DTPVTA.CLSTR_MAST

)SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD)ALL NODES;

------------------------------------------------------------------------------------------
-- MAST_DRS_SALES
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DRS_SALES_HRCY3 ON COMMIT PRESERVE ROWS AS 
(
SELECT
A.DMS_DTR_PRTNR_ID,
A.DMS_RTR_PRTNR_ID,
A.DMS_DTR_CD,
A.DMS_RTR_CD,
MAX(CASE WHEN A.ZBH_NM LIKE '%Dummy%' THEN NULL ELSE A.ZBH_NM  END) AS ZBH,
MAX(CASE WHEN A.CBH_NM LIKE '%Dummy%' THEN NULL ELSE A.CBH_NM  END) AS CBH,
MAX(CASE WHEN A.SVH_NM LIKE '%Dummy%' THEN NULL ELSE A.SVH_NM  END) AS MGR,
MAX(CASE WHEN A.DTC_NM LIKE '%Dummy%' THEN NULL ELSE A.DTC_NM  END) AS BC

FROM DTPVTA.MAST_DRS_SALES_HRCY AS A

WHERE A.ACCT_TYPE_CD = 1

GROUP BY 1,2,3,4

)SEGMENTED BY HASH(DMS_DTR_PRTNR_ID,DMS_RTR_PRTNR_ID)ALL NODES;

--------------------------------------------------------------------------------------------------
---- TEMP_TOPPING
--------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_TOPPING ON COMMIT PRESERVE ROWS AS 
(

SELECT
CAST(TO_CHAR(A.DT, 'YYYYMM') AS INT) AS MNTH_ID
, A.DT
, CASE WHEN B.CHANNEL IS NULL THEN
			  (CASE WHEN UPPER(A.CHNL_TYPE) LIKE ('%DTAC HALL%') THEN 'SERVICE HALL'
			  			   WHEN UPPER(A.CHNL_TYPE) LIKE ('%COCO%') THEN 'DTAC CENTER (COCO)'
			  			   WHEN UPPER(A.CHNL_TYPE) LIKE ('%FOFO%') THEN 'DTAC CENTER (FOFO)' ELSE NULL END) ELSE B.CHANNEL END AS CHANNEL
, A.CHNL_TYPE
, G.PO_ZONE_EN AS ZONE_EN
, D.ZBH
, CASE WHEN B.CBH_EMP_TH_FULL_NM IS NULL THEN 
	          (CASE WHEN UPPER(A.CHNL_TYPE) LIKE ('%FOFO%') THEN D.BC 
	          			   WHEN UPPER(A.CHNL_TYPE) LIKE ('%COCO%') THEN D.BC
	          			   WHEN UPPER(A.CHNL_TYPE) LIKE ('%DTAC HALL%') THEN D.CBH ELSE NULL END) ELSE CBH_EMP_TH_FULL_NM END AS CBH_TH_FULL_NM
, CASE WHEN B.RTR_CD IS NULL THEN C.PRTNR_CD ELSE B.RTR_CD END AS RTR_CD
, CASE WHEN B.BRANCH_NM IS NULL THEN C.PRTNR_NM ELSE B.BRANCH_NM END AS RTR_NM
, CASE WHEN B.EMP_TH_FULL_NM IS NULL THEN E.USER_NAME ELSE B.EMP_TH_FULL_NM END AS EMP_TH_FULL_NM
, B.EMP_EN_FULL_NM
, A.TOPPING_BY
, B.MNTH_ID AS MNTH_ID_PROF
, A.PKG_CD
, A.PKG_NM
, A.AOU_GRP
, A.SALE_TYPE
, A.CHNL_CAT
, SUM(A.NO_TXN) AS NO_TXN
, SUM(A.REVN_AMT) AS REVN_AMT

FROM DTPVTA.FCT_DAIL_TOPPING AS A
LEFT JOIN TEMP_MNTH_ID_PROFI AS B ----REVISED
ON A.TOPPING_BY = B.USER_LAN 

LEFT OUTER JOIN TEMP_MAST_DMS_INFO3 AS C
ON A.PRTNR_CD = C.PRTNR_CD

LEFT OUTER JOIN TEMP_MAST_DRS_SALES_HRCY3 AS D
ON A.PRTNR_CD = D.DMS_RTR_CD

LEFT OUTER JOIN DTPVTA.ODS_CCB_SC_USER AS E
ON A.TOPPING_BY = E.USER_CODE

LEFT OUTER JOIN TEMP_MAST_DMS_ADDR AS F
ON C.PRTNR_ID = F.PRTNR_ID

LEFT OUTER JOIN TEMP_CLSTR_MAST3 AS G
ON F.PROVINCE_CD = G.PROVINCE_CD
AND F.AMPHUR_CD = G.AMPHUR_CD
AND F.TAMBON_CD = G.TUMBON_CD

WHERE A.ACCT_TYPE = 'Postpaid'
AND A.ACCT_CLASS_CD = 'I'
AND A.CHNL_CAT = 'Branded'
AND CAST(A.DT AS DATE) BETWEEN (SELECT CURR_MNTH_ST FROM TEMP_MAST_DATE3) AND CURRENT_DATE -2    -- TOPPING PERFORMANCE
AND A.PKG_GRP NOT IN ('IDD','IR')  -- DOMESTIC ONLY
---AND  A.TOPPING_BY = '73215AA105'

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18

)SEGMENTED BY HASH(RTR_CD)ALL NODES;

DROP TABLE IF EXISTS  ${STGDB}.TEMP_TOPPING;

CREATE TABLE ${STGDB}.TEMP_TOPPING AS SELECT *  FROM TEMP_TOPPING;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'MNTH_ID'
, 'DT'
, 'CHANNEL'
, 'CHNL_TYPE'
, 'ZONE_EN'
, 'ZBH'
, 'CBH_TH_FULL_NM'
, 'RTR_CD'
, 'RTR_NM'
, 'EMP_TH_FULL_NM'
, 'EMP_EN_FULL_NM'
, 'TOPPING_BY'
, 'MNTH_ID_PROF'
, 'PKG_CD'
, 'PKG_NM'
, 'AOU_GRP'
, 'SALE_TYPE'
, 'CHNL_CAT'
, 'NO_TXN'
, 'REVN_AMT';

--Data
SELECT COALESCE(CAST(MNTH_ID AS VARCHAR(255)),'')
,COALESCE(CAST(DT AS VARCHAR(255)),'')
,COALESCE(CAST(CHANNEL AS VARCHAR(255)),'')
,COALESCE(CAST(CHNL_TYPE AS VARCHAR(255)),'')
,COALESCE(CAST(ZONE_EN AS VARCHAR(255)),'')
,COALESCE(CAST(ZBH AS VARCHAR(255)),'')
,COALESCE(CAST(CBH_TH_FULL_NM AS VARCHAR(255)),'')
,COALESCE(CAST(RTR_CD AS VARCHAR(255)),'')
,COALESCE(CAST(RTR_NM AS VARCHAR(255)),'')
,COALESCE(CAST(EMP_TH_FULL_NM AS VARCHAR(255)),'')
,COALESCE(CAST(EMP_EN_FULL_NM AS VARCHAR(255)),'')
,COALESCE(CAST(TOPPING_BY AS VARCHAR(255)),'')
,COALESCE(CAST(MNTH_ID_PROF AS VARCHAR(255)),'')
,COALESCE(CAST(PKG_CD AS VARCHAR(255)),'')
,COALESCE(CAST(PKG_NM AS VARCHAR(255)),'')
,COALESCE(CAST(AOU_GRP AS VARCHAR(255)),'')
,COALESCE(CAST(SALE_TYPE AS VARCHAR(255)),'')
,COALESCE(CAST(CHNL_CAT AS VARCHAR(255)),'')
,COALESCE(CAST(NO_TXN AS VARCHAR(255)),'')
,COALESCE(CAST(REVN_AMT AS VARCHAR(255)),'')
FROM ${STGDB}.TEMP_TOPPING;


"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"


RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi
