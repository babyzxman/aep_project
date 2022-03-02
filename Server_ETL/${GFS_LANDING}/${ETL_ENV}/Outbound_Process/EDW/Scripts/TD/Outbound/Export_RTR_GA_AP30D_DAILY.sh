#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_RTR_GA_AP30D_DAILY.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: RTR_GA_AP30D_DAILY_VERTICA.txt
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


#### EXPORT file register_yyyymmdd.txt #### 
FileName="RTR_GA_AP30D_DAILY_VERTICA.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}RTR_GA_AP30D_DAILY_VERTICA.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
CREATE LOCAL TEMPORARY TABLE TEMP_TARGET_SUBR_AP ON COMMIT PRESERVE ROWS AS
(
SELECT
A.SWON_MNTH_ID,
A.SWON_DT,
A.SUBR_ID,
A.AP1D_ANYPRC_NEW_FLG AS AP30D_FLG,
CASE WHEN SUM(A.AP30D_NEW_AMT) <1 THEN '0'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 1 AND 49.9999 THEN '1-49'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 50 AND 99.9999 THEN '50-99'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 100 AND 119.9999 THEN '100-119'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 120 AND 149.9999 THEN '120-149'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 150 AND 199.9999 THEN '150-199'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 200 AND 249.9999 THEN '200-249'
		   WHEN SUM(A.AP30D_NEW_AMT) BETWEEN 250 AND 299.9999 THEN '250-299'
		   WHEN SUM(A.AP30D_NEW_AMT) >=300 THEN '>=300'
END AS AP30D_RANGE,
SUM(A.AP30D_NEW_AMT) AS AP30D_AMT
FROM /*DTPVTT_CI*/${DB_CI}.CVM_PP_SUBR_GA AS A
WHERE CAST(A.SWON_DT AS DATE) BETWEEN (ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1)) AND (ADD_MONTHS(CURRENT_DATE -1,0))
AND A.CHANNEL = 'Retail Sales'
GROUP BY 1,2,3,4
)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_TARGET_SUBR_GA ON COMMIT PRESERVE ROWS AS
(
SELECT
CAST(TO_CHAR(A.DAY_ID , 'YYYYMM') AS INT) AS SWON_MNTH_ID,
CAST(TO_CHAR(A.DAY_ID , 'DD') AS INT) AS SWON_DT,
A.SUBR_ID,
C.ZONE_EN,
C.CLSTR_NM,
C.AMPHUR_EN,
C.TUMBON_EN,
B.PRTNR_CD AS RTR_CD,
B.PRTNR_NM AS RTR_NM
FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD AS A
INNER JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS D
ON A.RTR_ID = D.PRTNR_ID
AND D.PRTNR_CHNL_TYPE = 'Retail Channel'
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS B
ON A.RTR_ID = B.PRTNR_ID
LEFT JOIN ${DB_AGG}.CLSTR_MAST_POPP AS C
ON A.AMPHUR_CD=C.AMPHUR_CD
AND A.ACCT_TYPE_CD=C.ACCT_TYPE_CD
AND A.PROVNC_CD=C.PROVINCE_CD 
AND A.TMBN_CD=C.TUMBON_CD
AND C.ACCT_TYPE_CD = 0
WHERE
A.DAY_ID BETWEEN (ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1)) AND (ADD_MONTHS(CURRENT_DATE -1,0))
AND A.ACCT_TYPE_CD = 0
AND (A.ACTVN > 0 OR A.PORT_IN > 0)
GROUP BY 1,2,3,4,5,6,7,8,9
)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_TARGET_SUBR ON COMMIT PRESERVE ROWS AS
(
SELECT
A.SWON_MNTH_ID,
A.SWON_DT,
A.SUBR_ID,
A.ZONE_EN,
A.CLSTR_NM,
A.AMPHUR_EN,
A.TUMBON_EN,
A.RTR_CD,
A.RTR_NM,
B.AP30D_RANGE,
B.AP30D_AMT
FROM TEMP_TARGET_SUBR_GA AS A
LEFT JOIN TEMP_TARGET_SUBR_AP AS B
ON A.SUBR_ID = B.SUBR_ID
AND A.SWON_MNTH_ID = B.SWON_MNTH_ID
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

DROP TABLE IF EXISTS  ${STGDB}.TEMP_TARGET_SUBR;

CREATE TABLE ${STGDB}.TEMP_TARGET_SUBR AS SELECT *  FROM TEMP_TARGET_SUBR;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'MNTH'
,'DT'
,'RFLL_DT'
,'ZONE_EN'
,'CLSTR_NM'
,'AMPHUR_EN'
,'TUMBON_EN'
,'RTR_CD'
,'RTR_NM'
,'AP30D_RANGE'
,'AP30D_AMT'
,'GA'
;

--Data
SELECT 
A.SWON_MNTH_ID AS MNTH,
A.SWON_DT AS DT,
A.ZONE_EN,
A.CLSTR_NM,
A.AMPHUR_EN,
A.TUMBON_EN,
A.RTR_CD,
A.RTR_NM,
A.AP30D_RANGE,
SUM(A.AP30D_AMT) AS AP30D_AMT,
COUNT(DISTINCT A.SUBR_ID) AS GA
FROM ${STGDB}.TEMP_TARGET_SUBR AS A
GROUP BY 1,2,3,4,5,6,7,8,9;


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
