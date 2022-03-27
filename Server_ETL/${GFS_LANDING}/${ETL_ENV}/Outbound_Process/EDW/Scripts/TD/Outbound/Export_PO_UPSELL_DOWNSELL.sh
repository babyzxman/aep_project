#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PO_UPSELL_DOWNSELL.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: PO_UPSELL_DOWNSELL.txt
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
FileName="PO_UPSELL_DOWNSELL.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_UPSELL_DOWNSELL.log"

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

SELECT ADD_MONTHS(CURRENT_DATE -3 - (extract (day from current_date -3) -1),-1) AS LAST_MNTH_ST,
		ADD_MONTHS(((Current_date) -3),-1) AS LAST_MNTH_CDT,
		ADD_MONTHS(CURRENT_DATE -3 - (extract (day from current_date -3) -1),0) AS CURR_MNTH_ST,
		ADD_MONTHS(((Current_date) -3),0) AS CURR_MNTH_CDT,
		CAST(TO_CHAR(ADD_MONTHS(CURRENT_DATE -3 - (extract (day from current_date -3) -1),0), 'YYYYMM') AS INT) AS M_Profile  ---202011

)SEGMENTED BY HASH(CURR_MNTH_ST)ALL NODES;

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
---- TEMP_UPSELL
--------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_UPSELL ON COMMIT PRESERVE ROWS AS 
(

SELECT  
A.MNTH_ID
, CAST(A.CURR_PKG_STRT_DTTM AS DATE) AS CURR_PKG_STRT_DT
, A.A2F_DISCT_INDICATOR AS A2F_GRUP           --fee with discount
, A.F2F_DISCT_INDICATOR AS F2F_GRUP            --fee with discount
, A.UPSLL_CHNL_CAT AS UPSLL_CHNL
, CASE WHEN A.AOU_POST <=30 THEN 'AOU <=30D'
			  WHEN A.AOU_POST <=90 THEN 'AOU <=90D'
			  WHEN A.AOU_POST >90 THEN 'Existing'
			  ELSE NULL END AS AOU_POST_GRP
, A.RTR_CD
, A.RTR_NM
, A.SIZE_SHOP
, A.ZONE_EN
, B.ZBH
, CASE WHEN A.UPSLL_CHNL_CAT IN ('dtac Center(FOFO)','dtac Center(COCO)') THEN B.BC
              WHEN A.UPSLL_CHNL_CAT IN ('dtac Hall') THEN B.CBH
              ELSE NULL END AS CBH
, A.PROVINCE_EN
, A.PREV_MNTH_PKG_CD
, A.PREV_MNTH_PKG_NM
, A.PREV_MNTH_FEE_SHRE
, A.CURR_PKG_CD
, A.CURR_PKG_NM
, A.CURR_PKG_FEE_SHRE
, A.IN_BASKET_FLG
, A.RETENTION_FLG
, A.DVC_END3M_FLG                 --change main after end device contact within 3 mth
, A.DVC_ACTIVE_FLG                 --DVC_BUNDLE, DVC_DURING, SIM_ONLY
, A.NICE_END3M_FLG                --change main after end nice number contact within 3 mth
, A.NICE_NUMBER_FLG
, A.PROMO_END_2M_FLG	     --change main after auto promoend within 2 mth
, SUM(A.INCNTV_DOM_AVG3_2_FEE_DISCT) AS SUM_A2F   --fee with discount
, SUM(A.INCNTV_FEE_2_FEE_DISCT) AS SUM_F2F                  --fee with discount
, COUNT(A.CURR_SBSCRPN_ID) AS NSUB

FROM DTPVTA.DAIL_POP_PKG_UPSLL AS A          --data update daily 6pm delay 2 day
LEFT OUTER JOIN TEMP_MAST_DRS_SALES_HRCY3 AS B
ON  A.RTR_CD = B.DMS_RTR_CD

WHERE A.UPSL_PKG_TYPE = 'Main'
AND A.MEASURE_FLAG = 'Y'                 --exclude promoend auto
AND ( CAST(A.CURR_PKG_STRT_DTTM AS DATE) BETWEEN (SELECT LAST_MNTH_ST FROM TEMP_MAST_DATE3) AND (SELECT LAST_MNTH_CDT FROM TEMP_MAST_DATE3)
           OR CAST(A.CURR_PKG_STRT_DTTM AS DATE) BETWEEN (SELECT CURR_MNTH_ST FROM TEMP_MAST_DATE3) AND (SELECT CURR_MNTH_CDT FROM TEMP_MAST_DATE3))
AND A.UPSLL_CHNL_CAT IN ('dtac Hall', 'dtac Center(COCO)', 'dtac Center(FOFO)')

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26

)SEGMENTED BY HASH(RTR_CD)ALL NODES;

DROP TABLE IF EXISTS  ${STGDB}.TEMP_UPSELL;

CREATE TABLE ${STGDB}.TEMP_UPSELL AS SELECT *  FROM TEMP_UPSELL;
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
,'CURR_PKG_STRT_DT'
,'A2F_GRUP'
,'F2F_GRUP'
,'UPSLL_CHNL'
,'AOU_POST_GRP'
,'RTR_CD'
,'RTR_NM'
,'SIZE_SHOP'
,'ZONE_EN'
,'ZBH'
,'CBH'
,'PROVINCE_EN'
,'PREV_MNTH_PKG_CD'
,'PREV_MNTH_PKG_NM'
,'PREV_MNTH_FEE_SHRE'
,'CURR_PKG_CD'
,'CURR_PKG_NM'
,'CURR_PKG_FEE_SHRE'
,'IN_BASKET_FLG'
,'RETENTION_FLG'
,'DVC_END3M_FLG'
,'DVC_ACTIVE_FLG'
,'NICE_END3M_FLG'
,'NICE_NUMBER_FLG'
,'PROMO_END_2M_FLG'
,'SUM_A2F'
,'SUM_F2F'
,'NSUB'
;

--Data
--- EXPORT ---
SELECT 
MNTH_ID
, CURR_PKG_STRT_DT
, A2F_GRUP
, F2F_GRUP
, UPSLL_CHNL
, AOU_POST_GRP
, RTR_CD
, RTR_NM
, SIZE_SHOP
, ZONE_EN
, ZBH
, CBH
, PROVINCE_EN
, PREV_MNTH_PKG_CD
, PREV_MNTH_PKG_NM
, PREV_MNTH_FEE_SHRE
, CURR_PKG_CD
, CURR_PKG_NM
, CURR_PKG_FEE_SHRE
, IN_BASKET_FLG
, RETENTION_FLG
, DVC_END3M_FLG
, DVC_ACTIVE_FLG
, NICE_END3M_FLG
, NICE_NUMBER_FLG
, PROMO_END_2M_FLG
, SUM_A2F 
, SUM_F2F
, NSUB
FROM ${STGDB}.TEMP_UPSELL AS A
;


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
