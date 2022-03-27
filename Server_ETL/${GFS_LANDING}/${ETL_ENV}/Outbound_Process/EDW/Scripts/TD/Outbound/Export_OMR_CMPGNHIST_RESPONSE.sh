#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound for Campaign
# AUTHOR           : Khachornpop W.
# CREATED DATE     : 2015-11-18
##################################################################################################
# CHANGED REVISION
#   2018-03-21       Watcharin Ko.    :     Modify condition Split file 1 million line per file for convert character set to UTF-8
##################################################################################################


#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# ======================================================================== #
# Query for get data from database                                         #
# ======================================================================== #

SCRIPT="
    CREATE LOCAL TEMP TABLE VOL_RESP ON COMMIT PRESERVE ROWS  AS (
    SELECT  RESP.CMPGN_CONTACT_ID,
            RESP.CMPGN_OFFER_ID,
            RESP.RESP_ID,
            RESP.RESP_RSN,
            RESP.RESP_FULFIL,
            RESP.RESP_FULFIL_DTTM,
            RESP.PRP_RESP_FULFIL_AMT,
            RESP.POP_RESP_FULFIL_AMT,
            RESP.PRP_RESP_FULFIL_PCKT,
            RESP.POP_RESP_FULFIL_PCKT,
            RESP.PRP_RESP_FULFIL_VLDT,
            RESP.POP_RESP_FULFIL_DISC,
            RESP.RESP_DTTM,
            RESP.RESP_TYPE,
            RESP.RESP_CHNL,
            RESP.BRNCH_NM,
            RESP.RESP_CRTD_DTTM,
            RESP.RESP_CRTD_BY,
            RESP.RESP_UPTD_DTTM,
            RESP.RESP_UPTD_BY,
     RESP.LAST_UPTD_DTTM
    FROM ${TGTVDB}.CMPGN_RESP RESP
    WHERE RESP_DTTM >= DATE'${BUSINESSDATE}'
    ) 
    ;
     
    -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

    CREATE LOCAL TEMP TABLE VOL_MAST_ATTRIB ON COMMIT PRESERVE ROWS  AS  (
    SELECT CMPGN.CMPGN_OFFER_ID
           ,MAX(CASE WHEN UPPER(DEF.ATTRIB_NM) = 'PACKAGECODE' THEN ATTR.STRING_VAL END) AS OFFER_ATTRIB_VAL2
           ,MAX(CASE WHEN UPPER(DEF.ATTRIB_NM) = 'PACKAGENAME' THEN ATTR.STRING_VAL END) AS OFFER_ATTRIB_VAL3
    FROM   (SELECT CMPGN_OFFER_ID
            FROM   VOL_RESP
            GROUP BY 1 ) CMPGN
    LEFT JOIN
           ${TGTVDB}.CMPGN_OFFER_ATTRIB ATTR
    ON     CMPGN.CMPGN_OFFER_ID = ATTR.CMPGN_OFFER_ID
    LEFT JOIN
           ${TGTVDB}.ATTRIB_DEF DEF
    ON     ATTR.ATTRIB_ID = DEF.ATTRIB_ID
    GROUP BY 1
    )  
    ;
     
    -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

    CREATE LOCAL TEMP TABLE VOL_RESP_02 ON COMMIT PRESERVE ROWS  AS (
        SELECT RESP.CMPGN_CONTACT_ID,
                RESP.CMPGN_OFFER_ID,
                RESP.RESP_ID,
               RESP.RESP_RSN,
               CASE WHEN UPPER(RESP.RESP_TYPE) = 'USAGE' THEN 'Accept'
                    WHEN UPPER(RESP.RESP_TYPE) = 'HIT RATE'
                     AND (UPPER(RESP.RESP_CHNL) LIKE('%IVR%') OR UPPER(RESP.RESP_CHNL) IN ('USSD','CALL INBOUND','CALL OUTBOUND','EMPOWERMENT','SERVICE HALL'))
                     AND UPPER(RESP.RESP_FULFIL) = 'COMPLETE' THEN 'Accept'
                    WHEN UPPER(RESP.RESP_TYPE) = 'HIT RATE'
                     AND (UPPER(RESP.RESP_CHNL) LIKE('%IVR%') OR UPPER(RESP.RESP_CHNL) IN ('USSD','CALL INBOUND','CALL OUTBOUND','EMPOWERMENT','SERVICE HALL'))
                     AND UPPER(RESP.RESP_FULFIL) = 'INCOMPLETE' THEN 'Accept'
                    WHEN UPPER(RESP.RESP_TYPE) = 'HIT RATE'
                     AND UPPER(RESP.RESP_CHNL) IN ('ISMS','WAP PUSH') THEN 'Accept'
                    WHEN RESP.RESP_ID IS NULL THEN NULL
                    ELSE  'N/A'
               END AS RESP_STAT,
               RESP.RESP_FULFIL,
               RESP.RESP_FULFIL_DTTM,
               CASE WHEN RESP.PRP_RESP_FULFIL_AMT <> 0 OR RESP.PRP_RESP_FULFIL_AMT IS NOT NULL
                    THEN RESP.PRP_RESP_FULFIL_AMT
                    ELSE RESP.POP_RESP_FULFIL_AMT
               END AS PRP_RESP_FULFIL_AMT,
               CASE WHEN  RESP.PRP_RESP_FULFIL_PCKT IS NOT NULL
                    THEN RESP.PRP_RESP_FULFIL_PCKT
                 ELSE RESP.POP_RESP_FULFIL_PCKT END AS PRP_RESP_FULFIL_PCKT,
               RESP.PRP_RESP_FULFIL_VLDT,
               RESP.POP_RESP_FULFIL_DISC,
               RESP.RESP_DTTM,
               RESP.RESP_TYPE,
               RESP.RESP_CHNL,
               RESP.BRNCH_NM,
               RESP.RESP_CRTD_DTTM,
               RESP.RESP_CRTD_BY,
               RESP.RESP_UPTD_DTTM,
               RESP.RESP_UPTD_BY,
               VOL_MAST_ATTRIB.OFFER_ATTRIB_VAL2,
               VOL_MAST_ATTRIB.OFFER_ATTRIB_VAL3
        FROM VOL_RESP RESP
        LEFT JOIN VOL_MAST_ATTRIB VOL_MAST_ATTRIB
            ON RESP.CMPGN_OFFER_ID = VOL_MAST_ATTRIB.CMPGN_OFFER_ID
    ) 
    ;
     
    -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL



-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.VOL_RESP_02;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

CREATE TABLE ${STGDB}.VOL_RESP_02 AS SELECT *  FROM VOL_RESP_02;
"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/CALLCENTER/                            #
# Export File Name: OMR_CampaignHistory_Response_YYYYMMDDhhmmss.dat                  #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMMDDHHMMSS="${YYYY}${MM}${DD}235959"

EXPORT_FILE_NAME=${PathName}OMR_CampaignHistory_Response_${YYYYMMDDHHMMSS}.dat
FullFileName=${EXPORT_FILE_NAME}
EXPORT_SYNCFILE_NAME=${PathName}OMR_CampaignHistory_Response_${YYYYMMDDHHMMSS}.sync

#OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log

ExpQry="
    SELECT CAST(VOL_RESP_02.RESP_ID AS VARCHAR(255))
           ,CAST(VOL_RESP_02.CMPGN_CONTACT_ID AS VARCHAR(255))
           ,CAST(VOL_RESP_02.RESP_STAT AS VARCHAR(255))
           ,TO_CHAR(VOL_RESP_02.RESP_FULFIL_DTTM, 'YYYYMMDDHHMISS')
           ,CAST(VOL_RESP_02.RESP_FULFIL AS VARCHAR(255))  AS FULFIL_STTS
           ,CAST(VOL_RESP_02.PRP_RESP_FULFIL_PCKT AS VARCHAR(255))
           ,CAST(VOL_RESP_02.PRP_RESP_FULFIL_AMT AS VARCHAR(255))
           ,CAST(VOL_RESP_02.PRP_RESP_FULFIL_VLDT AS VARCHAR(255))
           ,CAST(VOL_RESP_02.OFFER_ATTRIB_VAL2 AS VARCHAR(255)) AS   PACK_CODE
           ,CAST(VOL_RESP_02.OFFER_ATTRIB_VAL3 AS VARCHAR(255)) AS   PACK_NAME
           ,TO_CHAR(CMPGN_CONTACT.CMPGN_CONTACT_DT, 'YYYYMMDDHHMISS')
    FROM ${STGDB}.VOL_RESP_02 VOL_RESP_02
    LEFT JOIN ${TGTVDB}.CMPGN_CONTACT CMPGN_CONTACT
    ON  VOL_RESP_02.CMPGN_CONTACT_ID = CMPGN_CONTACT.CMPGN_CONTACT_ID
    WHERE VOL_RESP_02.RESP_ID IS NOT NULL
    AND CAST(VOL_RESP_02.RESP_FULFIL_DTTM AS DATE) = DATE'${BUSINESSDATE}'
    OR CAST(VOL_RESP_02.RESP_DTTM AS DATE) = DATE'${BUSINESSDATE}'
;
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ======================================================== #
# Split file 1 million line per file                       #
# ======================================================== #
# FILE_SUFFIX=1

# NUMBER_OF_LINES=1000000

# OutFilePath=`dirname ${EXPORT_FILE_NAME}.tmp`"/"
# cd ${OutFilePath}
# FileName=`basename ${EXPORT_FILE_NAME}.tmp`
mv ${EXPORT_FILE_NAME}.tmp ${EXPORT_FILE_NAME}
# SOURCE_FILE=$(echo ${FileName}|cut -d . -f1)

# rm -f ${SOURCE_FILE}_*
 
# split -l ${NUMBER_OF_LINES} ${OutFilePath}${FileName} ${SOURCE_FILE}_
# ls ${OutFilePath}${SOURCE_FILE}*|while read filename
# do
# #echo "${filename}"
#         # ============ ============================================ #
#         # Convert character set to UTF-8                            #
#         # ========================================================= #
#         if [ ${FILE_SUFFIX} -eq 1 ]
#         then
#              iconv -f TIS-620 -t UTF-8 ${filename} > ${EXPORT_FILE_NAME}
#         else
#              iconv -f TIS-620 -t UTF-8 ${filename} >> ${EXPORT_FILE_NAME}
#         fi

#        let FILE_SUFFIX=${FILE_SUFFIX}+1
# done
 
# rm -f ${SOURCE_FILE}_*

# ======================================================== #
# Convert character set to UTF-8                           #
# ======================================================== #
#iconv -f TIS-620 -t UTF-8 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

if [ $? -ne 0 ]
then
   iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
   rm -f ${EXPORT_FILE_NAME}.tmp
else
   rm -f ${EXPORT_FILE_NAME}.tmp
   echo "OMR_CampaignHistory_Response_${YYYYMMDDHHMMSS}.dat|${TOTAL_ROWS}" > ${EXPORT_SYNCFILE_NAME}
fi

FullFileName="${FullFileName} ${EXPORT_SYNCFILE_NAME}"
#iFullLogName=${EXPORT_SYNCFILE_NAME}

