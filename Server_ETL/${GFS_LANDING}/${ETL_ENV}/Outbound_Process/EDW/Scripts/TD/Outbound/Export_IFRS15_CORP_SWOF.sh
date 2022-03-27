#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_IFRS15_CORP_SWOF_D
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-09-29
# USAGE        : Export_IFRS15_CORP_SWOF.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
#
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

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

#-- Export data --#
# ExpQry=`echo "
# SELECT COALESCE(CAST(SUBR.CUST_NUMB AS VARCHAR(255)),'')
#       ,COALESCE(CAST(SUBR.SUBR_NUMB AS VARCHAR(255)),'')
#       ,COALESCE(CAST(SUBR.SWOF_RESN_CODE AS VARCHAR(255)),'')
#       ,COALESCE(CAST(CAST(SUBR.SWOF_DTTM AS DATE FORMAT 'YYYY-MM-DD') AS VARCHAR(255)),'')
# FROM  ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS SUBR
# JOIN  ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
# ON    SUBR.CUST_NUMB = CUST.CUST_NUMB
# AND   CUST.GRUP_CODE > 0               -- Corp & SME
# JOIN  ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
# ON    SUBR.CUST_NUMB = SPKD.CUST_NUMB
# AND   SUBR.SUBR_NUMB = SPKD.SUBR_NUMB
# WHERE SUBR.SWOF_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
# AND   CAST(SUBR.SWOF_DTTM AS DATE) < COALESCE(CAST(SPKD.PACK_END_DTTM AS DATE), DATE'9999-12-31')
# AND   SUBR.SWOF_DTTM > SPKD.PACK_STRT_DTTM
# AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
# AND   SPKD.PACK_CODE IN (SELECT MP.PACK_CD
#                          FROM ${TXVDB}.OFFER_PROD AS OP
#                          JOIN ${TGTVDB}.MAPP_PROD_RNG AS MPR
#                          ON OP.PROD_ID = MPR.PROD_ID
#                          AND MPR.PROD_RNG_NM = 'Leasing & Device rental'
#                          JOIN ${TGTVDB}.MAPP_PACK AS MP
#                          ON OP.OFFER_ID = MP.OFFER_ID
#                          WHERE OP.END_DATE = '9999-12-31'
#                          AND MP.OFFER_CLASS_CD = '10'     -- Main package
#                          AND MP.TEL_TYPE_NM = 'TEL'
#                          UNION ALL
#                          SELECT MP.PACK_CD
#                          FROM ${TXVDB}.PROD_REL_HIST AS PRH
#                          JOIN ${TGTVDB}.MAPP_PROD_RNG AS MPR
#                          ON PRH.REL_PROD_ID = MPR.PROD_ID
#                          AND MPR.PROD_RNG_NM = 'Leasing & Device rental'
#                          JOIN ${TGTVDB}.MAPP_PACK AS MP
#                          ON PRH.RELTS_PROD_ID = MP.PROD_ID
#                          WHERE PRH.REC_END_DT = '9999-12-31 23:59:59'
#                          AND   PRH.PROD_REL_RSN_CD = '25'        -- CBS Offer and Product Relationship
#                          AND   MP.OFFER_CLASS_CD IN ('20','30')  -- Additional/Supplementary package
#                          AND   MP.TEL_TYPE_NM = 'TEL')
# ;"`

ExpQry=`echo "
SELECT COALESCE(CAST(SUBR.CUST_NUMB AS VARCHAR(255)),'')
      ,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SPKD.SUBR_NUMB) AS VARCHAR(255)),'')       
      ,COALESCE(CAST(SUBR.SWOF_RESN_CODE AS VARCHAR(255)),'')
      ,COALESCE(TO_CHAR(SUBR.SWOF_DTTM,'YYYY-MM-DD'),'')
FROM  ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS SUBR
JOIN  ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
ON    SUBR.CUST_NUMB = CUST.CUST_NUMB
AND   CUST.GRUP_CODE > 0               -- Corp And SME

JOIN (
		SELECT
			SPKD.CUST_NUMB,
			SPKD.SUBR_NUMB,
			SPKD.PACK_STRT_DTTM,
			SPKD.PACK_END_DTTM
		FROM
			${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
		WHERE
			 (SPKD.PACK_STRT_DTTM < SPKD.PACK_END_DTTM OR SPKD.PACK_END_DTTM IS NULL)	
		AND SPKD.PACK_CODE IN (
		                          SELECT DISTINCT
		                              MPR.PACK_CODE
		                          FROM
		                              (
		                                  SELECT
		                                      IM_CBS_TS_PODETAIL.ELEMENTID AS REL_PROD_ID     ,
		                                      '25'                         AS PROD_REL_RSN_CD ,
		                                      '1000-01-01'                 AS REL_START_DT    ,
		                                      '9999-12-31'                 AS REC_END_DT      ,
		                                      IM_CS_PKPL_PCN.PACK_TYPE
		                                  FROM
		                                      ${DB_ODS}.DIM_CBS_TS_PODETAIL AS IM_CBS_TS_PODETAIL
		                                      INNER JOIN
		                                          ${DB_BASE}.DWR_CCB_CS_PKPL_PCN AS IM_CS_PKPL_PCN
		                                          ON
		                                              IM_CS_PKPL_PCN.OFFR_ID = IM_CBS_TS_PODETAIL.PRODUCTOFFERKEY
		                                  WHERE
		                                      (
		                                          IM_CBS_TS_PODETAIL.ELEMENTTYPE IN (1,2)
		                                          AND IM_CBS_TS_PODETAIL.ELEMENTID IS NOT NULL
		                                          AND IM_CBS_TS_PODETAIL.FILE_DATE           = '${BUSINESSDATE}'
		                                      )
		                              )
		                              PRH
		                              JOIN
		                                  (
		                                      SELECT     DISTINCT
		                                          B.elementid AS REL_PROD_ID,
		                                          A.PACK_CODE               ,
		                                          A.PACK_DESC    AS PACK_NAME  ,
		                                          C.PROD_RNG_DES AS PROD_RNG_NM,
		                                          A.PACK_TYPE
		                                      FROM
		                                          ${DB_BASE}.DWR_CCB_CS_PKPL_PCN AS A
		                                          INNER JOIN
		                                              ${DB_ODS}.DIM_CBS_TS_PODETAIL AS B
		                                              ON
		                                                  A.OFFR_ID       = B.PRODUCTOFFERKEY
		                                                  AND B.FILE_DATE = DATE '${BUSINESSDATE}'
		                                          INNER JOIN
		                                              ${DB_BASE}.DWR_DEF_CBS_PRODUCT_RANGE_HIST AS C
		                                              ON
		                                                  B.ELEMENTID BETWEEN PROD_ID_RNG_STRT AND PROD_ID_RNG_END
		                                                  AND DATE '${BUSINESSDATE}' BETWEEN C.RCRD_STRT_DT AND C.RCRD_END_DT
		                                      WHERE
		                                          A.TELP_TYPE           = 'TEL'
		                                          AND C.PROD_RNG_DES LIKE '%Leasing & Device rental%'
		                                  )
		                                  MPR
		                                  ON
		                                      MPR.REL_PROD_ID   = PRH.REL_PROD_ID
		                                      AND MPR.PACK_TYPE = PRH.PACK_TYPE
		                                      AND MPR.PACK_TYPE IN ('10','20','30') -- Additional/Supplementary package 20,30 and Main package  10
								          )
) AS SPKD
ON    SUBR.CUST_NUMB = SPKD.CUST_NUMB
AND   SUBR.SUBR_NUMB = SPKD.SUBR_NUMB

WHERE SUBR.SWOF_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
AND   CAST(SUBR.SWOF_DTTM AS DATE) < COALESCE(CAST(SPKD.PACK_END_DTTM AS DATE), DATE'9999-12-31')
AND   SUBR.SWOF_DTTM > SPKD.PACK_STRT_DTTM
AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59');
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

##-- Generate SYNC file --##
SyncFileName=`echo ${FullFileName} | sed "s/TXT/SYNC/g"`

echo "${TOTAL_ROWS}|0" > ${SyncFileName}
if [ $? -ne 0 ]
then
  iecho "ERR: Generate SYNC file Fail" | tee -a ${LOGFILE}
  return 9
fi

FullFileName="${FullFileName} ${SyncFileName}"

