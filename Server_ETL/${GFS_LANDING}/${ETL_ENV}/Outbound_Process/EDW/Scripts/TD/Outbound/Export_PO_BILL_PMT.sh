#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PO_BILL_PMT.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: PO_BILL_PMT.txt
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
FileName="PO_BILL_PMT.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_BILL_PMT.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
------------------------------------------------------------------------------------------------------------------------------
--DATE
------------------------------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DATE_BILL ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),0) AS DAY_1,
		ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date) -1),+1)  AS DAY_END
		 
)SEGMENTED BY HASH(DAY_1)ALL NODES;

------------------------------------------------------------------------------------------------------------------------------
--Bill Payment
------------------------------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_BILL_PAY ON COMMIT PRESERVE ROWS AS 
(

SELECT
CAST(TO_CHAR(${DB_AGG}.DAIL_PMT.PAID_DATE, 'YYYYMM') AS INT) AS MNTH_ID,
  ${DB_AGG}.DAIL_PMT.PAID_DATE,
  ${DB_AGG}.DAIL_PMT.PMT_LOC_NM,
  ${DB_AGG}.DAIL_PMT.PMT_LOC_CD,
  COUNT(DISTINCT ${DB_AGG}.DAIL_PMT.PARTY_ID) AS CNT_PARTY_ID,
  COUNT(DISTINCT ${DB_AGG}.DAIL_PMT.ACCT_ID) AS CNT_ACCT_ID,
  ${DB_AGG}.SNP_ACCOUNT_POP.ACCT_CLASS_NM
  
FROM ${DB_AGG}.SNP_ACCOUNT_POP
LEFT JOIN ${DB_AGG}.DAIL_PMT
ON ${DB_AGG}.SNP_ACCOUNT_POP.ACCT_ID = ${DB_AGG}.DAIL_PMT.ACCT_ID
  
WHERE
  CAST (${DB_AGG}.DAIL_PMT.PAID_DATE AS DATE) BETWEEN (SELECT DAY_1 FROM TEMP_DATE_BILL) AND (SELECT DAY_END FROM TEMP_DATE_BILL)   ---Update-----

GROUP BY 1,2,3,4,7

)SEGMENTED BY HASH(PAID_DATE,PMT_LOC_CD)ALL NODES;

DROP TABLE IF EXISTS  ${STGDB}.TEMP_BILL_PAY;

CREATE TABLE ${STGDB}.TEMP_BILL_PAY AS SELECT *  FROM TEMP_BILL_PAY;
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
,'PAID_DATE'
,'PMT_LOC_NM'
,'PMT_LOC_CD'
,'CNT_PARTY_ID'
,'CNT_ACCT_ID'
,'ACCT_CLASS_NM'
;

--Data
--- EXPORT ---
SELECT
MNTH_ID
,PAID_DATE
,PMT_LOC_NM
,PMT_LOC_CD
,CNT_PARTY_ID
,CNT_ACCT_ID
,ACCT_CLASS_NM
FROM ${STGDB}.TEMP_BILL_PAY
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
