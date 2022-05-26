#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PDPA_BI.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2022-05-12
# FILE_NAME			: PDPA_BI_YYYYMMDD.txt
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


Output_path="/gfs_landing1/OUTPUT/PDPA"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
YYYYMMDD=`${BD_YEAR}${BD_MNTH}${BD_DAY}`
DATE_DATE=`echo ${BUSINESS_DATE}`


#### EXPORT file register.txt #### 
FileName="PDPA_BI_${YYYYMMDD}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PDPA_BI_${YYYYMMDD}.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
--step 1 
CREATE LOCAL TEMP TABLE VOL_IM_OMR_EXT_CI ON COMMIT PRESERVE ROWS  AS (
select HEADERSTARTDATETIME AS  REQ_DT
      ,ITEMSUBSCRIBERNUMBER AS MSISDN
      ,ITEMCUSTOMERNUMBER   AS ACCT_ID  
from ${DB_AGG}.IM_OMR_EXT_CI
WHERE ITEMTSCID = 'RQ00953'
--ITEMTSCID  IN ('CM01342' , 'CM01345' , 'CM01347', 'CM01352')
AND cast(HEADERSTARTDATETIME as date) = date'${DATE_DATE}'
LIMIT 1 OVER (PARTITION BY ITEMSUBSCRIBERNUMBER order by HEADERSTARTDATETIME)
    )   ;
	

DROP TABLE IF EXISTS DTPVTT.CMP_CMT_CONT_EXPORT;

CREATE TABLE DTPVTT.CMP_CMT_CONT_EXPORT
(
    CONTACT_DT varchar(119),
    MSISDN varchar(45),
    APP varchar(100),
    SENDER_NM varchar(255),
    OFFER_CHNL varchar(255),
    OFFER_MESSAGE varchar(1536),
    RESPONS_STTS varchar(200),
    CMPGN_OFFER_NM varchar(255)
);

--step 2 CMP
INSERT INTO DTPVTT.CMP_CMT_CONT_EXPORT
SELECT TO_CHAR(CNT.CONTACT_DTTM, 'DD/MM/YYYY HH:MI:SS') AS CONTACT_DT 
      ,CNT.MSISDN 
      , 'BI - Contextual Marketing Platform (CMP)' AS APP
      ,'dtac' AS SENDER_NM
      , CNT.OFFER_CHNL 
      , CNT.MESSAGE_TO_CUSTOMER OFFER_MESSAGE
      , CNT.CONTACT_STTS AS RESPONS_STTS
      , OFR.CMPGN_OFFER_NM 
FROM ${DB_AGG}.CMP_CMPGN_CONTACT CNT
INNER JOIN VOL_IM_OMR_EXT_CI IM
ON CNT.MSISDN =  IM.MSISDN
INNER JOIN ${DB_AGG}.CMP_CMPGN_OFFER OFR
ON CNT.CMPGN_OFFER_CD = OFR.CMPGN_OFFER_CD 
WHERE CNT.CONTACT_DT BETWEEN date'${DATE_DATE}'-90 AND date'${DATE_DATE}'
AND CNT.INTRCT_SUB_CHNL = 'OUTBOUND' ;

--step 3 CMT
CREATE LOCAL TEMP TABLE VOL_CMPGN_CONTACT ON COMMIT PRESERVE ROWS  AS (
    SELECT CONT.CMPGN_CONTACT_ID,
           COALESCE(CONT.PRNT_CMPGN_CONTACT_ID::VARCHAR(80),'') PRNT_CMPGN_CONTACT_ID,
           CONT.SBSCRPN_ID,
           CONT.ACCT_ID,
           CONT.CONTACT_ID,
           CONT.ACCT_NUM,
           CONT.ACCS_METH_VAL,
           CONT.CMPGN_ID,
           CONT.CMPGN_CONTACT_DT,
           CONT.CONTACT_DIRCTN,
		   CONT.CMPGN_CONTACT_STAT,
           UPPER(CONT.CONTACT_DIRCTN) AS DIRCTN
    FROM ${DB_AGG}.CMPGN_CONTACT CONT
	INNER JOIN VOL_IM_OMR_EXT_CI CMPGN
	ON CONT.ACCS_METH_VAL = CMPGN.MSISDN
	AND CONT.ACCT_ID = CMPGN.ACCT_ID 
    WHERE   CONT.CMPGN_CONTACT_DT_PPI  BETWEEN DATE'${BUSINESSDATE}'-90 AND DATE'${BUSINESSDATE}'  -- EDW Enhancement Project 2012-09-21
    )   ;
	
  CREATE LOCAL TEMP TABLE VOL_CONT_OFFER ON COMMIT PRESERVE ROWS  AS  (
        SELECT CONT.CMPGN_CONTACT_ID,
           CONT.ACCS_METH_VAL,
           CONT.CMPGN_CONTACT_DT,
		   CONT.CMPGN_CONTACT_STAT,
           CONTOFF.CMPGN_OFFER_ID
        FROM VOL_CMPGN_CONTACT CONT
        INNER JOIN ${DB_AGG}.CMPGN_CONTACT_OFFER_REL CONTOFF
            ON CONT.CMPGN_CONTACT_ID = CONTOFF.CMPGN_CONTACT_ID
        INNER JOIN ${DB_AGG}.CMPGN_OFFER OFFER
            ON CONTOFF.CMPGN_OFFER_ID = OFFER.CMPGN_OFFER_ID
        WHERE CONT.DIRCTN = 'OUTBOUND' -- changed
        OR CONT.PRNT_CMPGN_CONTACT_ID IS NULL -- Include NCCA Inbound
    ) ;
    	
   CREATE LOCAL TEMP TABLE VOL_MAST_ATTRIB ON COMMIT PRESERVE ROWS  AS  (
        SELECT CMPGN.CMPGN_OFFER_ID,
               MAX(CASE WHEN UPPER(DEF.ATTRIB_NM) = 'OFFERMESSAGE01' THEN ATTR.STRING_VAL END) AS OFFER_ATTRIB_VAL5,
               MAX(CASE WHEN UPPER(DEF.ATTRIB_NM) = 'MESSAGESENDER' THEN ATTR.STRING_VAL END) AS OFFER_ATTRIB_VAL8
        FROM (SELECT CMPGN_OFFER_ID
                FROM   VOL_CONT_OFFER
                GROUP BY 1 ) CMPGN
        LEFT JOIN ${DB_AGG}.CMPGN_OFFER_ATTRIB ATTR
            ON CMPGN.CMPGN_OFFER_ID = ATTR.CMPGN_OFFER_ID
        LEFT JOIN ${DB_AGG}.ATTRIB_DEF DEF
            ON ATTR.ATTRIB_ID = DEF.ATTRIB_ID
        GROUP BY 1
    )  ;

DROP TABLE IF EXISTS DTPVTT.CMP_CMT_CONT_EXPORT_T1;

CREATE TABLE DTPVTT.CMP_CMT_CONT_EXPORT_T1 AS 
SELECT TO_CHAR(CNT.CMPGN_CONTACT_DT, 'DD/MM/YYYY HH:MI:SS') AS CONTACT_DT
		 --,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CNT.ACCS_METH_VAL) AS VARCHAR(255)) MSISDN
		 ,CNT.ACCS_METH_VAL as MSISDN
		, 'BI - Campaign Management (CMT)' as APP 
        ,CAST(ATT.OFFER_ATTRIB_VAL8 AS VARCHAR(255)) AS SENDER_NM
        ,CAST(OFFER.CMPGN_OFFER_CHNL AS VARCHAR(255)) as OFFER_CHNL 
	,ATT.OFFER_ATTRIB_VAL5 as OFFER_MESSAGE
        ,CNT.CMPGN_CONTACT_STAT as RESPONS_STTS
        ,CAST(OFFER.CMPGN_OFFER_NM AS VARCHAR(255))
    FROM VOL_CONT_OFFER CNT
    left join VOL_MAST_ATTRIB ATT
    ON    CNT.CMPGN_OFFER_ID = ATT.CMPGN_OFFER_ID
    LEFT JOIN ${DB_AGG}.CMPGN_OFFER OFFER
    ON CNT.CMPGN_OFFER_ID = OFFER.CMPGN_OFFER_ID ;
	
SELECT RELEASE_JVM_MEMORY();
	
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'Date'
, 'Number'
, 'APP'
, 'Purpose of personal data'
;

--Data
SELECT CONTACT_DT
,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)) AS MSISDN
,APP
,CONCAT(CONCAT(CONCAT(CONCAT(CONCAT(SENDER_NM,':'),CONCAT(OFFER_CHNL,':')),CONCAT(COALESCE(OFFER_MESSAGE,'-'),':')),CONCAT(RESPONS_STTS,':')),CMPGN_OFFER_NM) AS POP_DATA
FROM DTPVTT.CMP_CMT_CONT_EXPORT
order by 1;

SELECT CONTACT_DT
,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)) AS MSISDN
,APP
,CONCAT(CONCAT(CONCAT(CONCAT(CONCAT(SENDER_NM,':'),CONCAT(OFFER_CHNL,':')),CONCAT(COALESCE(OFFER_MESSAGE,'-'),':')),CONCAT(RESPONS_STTS,':')),CMPGN_OFFER_NM) AS POP_DATA
FROM DTPVTT.CMP_CMT_CONT_EXPORT_T1
order by 1;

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

# ======================================================== #
# Convert character set to UTF-8 #                         #
# ======================================================== #
#iconv -f iso-8859-11 -t UTF-8 ${FullFileName}.tmp > ${FullFileName}

if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi
