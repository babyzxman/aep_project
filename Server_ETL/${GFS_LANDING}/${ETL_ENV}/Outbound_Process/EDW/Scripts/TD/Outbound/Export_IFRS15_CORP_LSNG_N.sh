#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_IFRS15_CORP_LSNG_N_D
# AUTHOR       : Paradee L.
# CREATED DATE : 2017-09-29
# USAGE        : Export_IFRS15_CORP_LSNG_N.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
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

FileTempA=${OutboundLogPath}/Outbound_IFRS15_CORP_LSNG_N.tmp

# SCRIPT=`echo "
# -- .SET ERRORLEVEL 3807 SEVERITY 0;
# DROP TABLE IF EXISTS  ${STGDB}.TMP_IFRS15_CORP_LSNG_N ;
# -- .SET ERRORLEVEL 3807 SEVERITY 8;

# -- Additional/Supplementary package
# CREATE LOCAL TEMP TABLE VOL_CORP_LSNG ON COMMIT PRESERVE ROWS  AS  (
# SELECT SPKD.SEQN
#       ,SPKD.CUST_NUMB
#       ,SPKD.SUBR_NUMB
#       ,SPKD.PACK_CODE
#       ,SPKD.PACK_STRT_DTTM
#       ,SPKD.PACK_END_DTTM
#       ,SPKD.PACK_TYPE
#       ,IFRS_PKG.PACK_NM
#       ,CASE WHEN CUST.COMP_CODE = '20' THEN 'DTN' 
#             WHEN CUST.COMP_CODE = '10' THEN 'DTAC' END AS LEGAL_ENTITY
#       ,SUM(CASE WHEN COALESCE(MPR.PROD_RNG_NM,'') <> 'Leasing & Device rental' THEN ZEROIFNULL(PP.PRICE_VAL) ELSE 0 END) AS PACK_SVC_FEE
#       ,SUM(CASE WHEN MPR.PROD_RNG_NM = 'Leasing & Device rental' THEN ZEROIFNULL(PP.PRICE_VAL) ELSE 0 END) AS PACK_DVC_FEE
# -- FROM ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
# FROM ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
# JOIN  ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
# ON    SPKD.CUST_NUMB = CUST.CUST_NUMB
# AND   CUST.GRUP_CODE > 0               -- Corp & SME
# JOIN  (
#        -- SELECT DISTINCT PRH.RELTS_PROD_ID, MP.PACK_CD, MP.PACK_NM
#        -- FROM  ${TXVDB}.PROD_REL_HIST AS PRH
#        -- JOIN  ${TGTVDB}.MAPP_PROD_RNG AS MPR
#        -- ON    PRH.REL_PROD_ID = MPR.PROD_ID
#        -- AND   MPR.PROD_RNG_NM = 'Leasing & Device rental'
#        -- JOIN  ${TGTVDB}.MAPP_PACK AS MP
#        -- ON    PRH.RELTS_PROD_ID = MP.PROD_ID
#        -- WHERE PRH.REC_END_DT = '9999-12-31 23:59:59'
#        -- AND   MP.OFFER_CLASS_CD IN ('20','30')     -- Additional/Supplementary package
#        -- AND   MP.TEL_TYPE_NM = 'TEL' 

#         SELECT DISTINCT
#             PRH.RELTS_PROD_ID,
#             MP.PACK_CD       ,
#             MP.PACK_NM
#         FROM
#             (
#                 SELECT
#                     'PKPL_02'||TRIM(IM_CS_PKPL_PCN.PACK_CODE) AS RELTS_PROD_ID,
#                     IM_CBS_TS_PODETAIL.ELEMENTID AS REL_PROD_ID     ,
#                     '25'                         AS PROD_REL_RSN_CD ,
#                     '1000-01-01'                 AS REL_START_DT    ,
#                     '9999-12-31'                 AS REC_END_DT
#                 FROM
#                     ${DB_ODS}.DIM_CBS_TS_PODETAIL AS IM_CBS_TS_PODETAIL
#                     INNER JOIN
#                         ${DB_BASE}.DWR_CCB_CS_PKPL_PCN AS IM_CS_PKPL_PCN
#                         ON
#                             IM_CS_PKPL_PCN.OFFR_ID = IM_CBS_TS_PODETAIL.PRODUCTOFFERKEY
#                             AND IM_CS_PKPL_PCN.PACK_TYPE IN ('20','30')
#                 WHERE
#                     (
#                         IM_CBS_TS_PODETAIL.ELEMENTTYPE IN (1,2)
#                         AND IM_CBS_TS_PODETAIL.ELEMENTID IS NOT NULL
#                         AND IM_CBS_TS_PODETAIL.FILE_DATE           = DATE'2021-02-03'
#                     )
#             )
#             AS PRH
#             JOIN
#                 ${DB_AGG}.MAPP_PROD_RNG AS MPR
#                 ON
#                     PRH.REL_PROD_ID     = MPR.PROD_ID
#                     AND MPR.PROD_RNG_NM = 'Leasing & Device rental'
#             JOIN
#                 ${DB_AGG}.MAPP_PACK AS MP
#                 ON
#                     PRH.RELTS_PROD_ID = MP.PROD_ID
#         WHERE
#             MP.OFFER_CLASS_CD IN ('20','30') -- Additional/Supplementary package
#             AND MP.TEL_TYPE_NM = 'TEL'       
#       ) AS IFRS_PKG
# ON    SPKD.PACK_CODE = IFRS_PKG.PACK_CD
# JOIN  ${TXVDB}.PROD_REL_HIST AS PRH
# ON    IFRS_PKG.RELTS_PROD_ID = PRH.RELTS_PROD_ID
# AND   PRH.PROD_REL_RSN_CD = '25'      -- CBS Offer and Product Relationship
# AND   PRH.REC_END_DT = '9999-12-31 23:59:59'
# JOIN  ${TGTVDB}.MAPP_PROD_RNG AS MPR
# ON    PRH.REL_PROD_ID = MPR.PROD_ID
# LEFT  JOIN ${TXVDB}.PROD_PRICE_PLAN AS PP
# ON    PRH.REL_PROD_ID = PP.PROD_ID
# AND   PP.PRICE_PLAN_CLASS_CD = 0      -- Rental Fee
# AND   PP.PRICE_PLAN_SEQ = 1
# AND   PP.END_DATE = '9999-12-31'
# WHERE SPKD.PACK_STRT_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
# AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
# AND   COALESCE(SPKD.SWOF_DTTM,TIMESTAMP'9999-12-31 23:59:59') > SPKD.PACK_STRT_DTTM
# AND   SPKD.PACK_TYPE IN ('20','30')   -- Additional/Supplementary package
# GROUP BY 1,2,3,4,5,6,7,8,9
# )  
# ; 

# -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

# -- Main package
# CREATE LOCAL TEMP TABLE VOL_MAIN_PKG ON COMMIT PRESERVE ROWS  AS  (
# SELECT M.SEQN
#       ,M.CUST_NUMB
#       ,M.SUBR_NUMB
#       ,M.PACK_CODE
#       ,M.PACK_STRT_DTTM
#       ,M.PACK_END_DTTM
#       ,M.PACK_TYPE
#       ,MP.PACK_NM
#       ,M.LEGAL_ENTITY
#       ,SUM(CASE WHEN COALESCE(MPR.PROD_RNG_NM,'') <> 'Leasing & Device rental' THEN ZEROIFNULL(PP.PRICE_VAL) ELSE 0 END) AS PACK_SVC_FEE
#       ,SUM(CASE WHEN MPR.PROD_RNG_NM = 'Leasing & Device rental' THEN ZEROIFNULL(PP.PRICE_VAL) ELSE 0 END) AS PACK_DVC_FEE
# FROM  (SELECT DISTINCT SPKD.SEQN
#              ,SPKD.CUST_NUMB
#              ,SPKD.SUBR_NUMB
#              ,SPKD.PACK_CODE
#              ,'02'||TRIM(SPKD.PACK_CODE) AS OFFER_ID
#              ,SPKD.PACK_STRT_DTTM
#              ,SPKD.PACK_END_DTTM
#              ,SPKD.PACK_TYPE
#              ,VOL.LEGAL_ENTITY
#        FROM  VOL_CORP_LSNG AS VOL
# -- JOIN ${ODSVWDB}.CCB_CS_SPKD_PCN AS SPKD
# JOIN ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
#        ON    VOL.CUST_NUMB = SPKD.CUST_NUMB
#        AND   VOL.SUBR_NUMB = SPKD.SUBR_NUMB
#        WHERE SPKD.PACK_STRT_DTTM <= COALESCE(VOL.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
#        AND   COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59') >= VOL.PACK_STRT_DTTM
#        AND   SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
#        AND   SPKD.PACK_TYPE = '10'      -- Main package
#       ) AS M
# JOIN  ${TGTVDB}.MAPP_PACK AS MP
# ON    M.OFFER_ID = MP.OFFER_ID
# JOIN  ${TXVDB}.OFFER_PROD AS OP
# ON    M.OFFER_ID = OP.OFFER_ID
# AND   OP.END_DATE = '9999-12-31'
# JOIN  ${TGTVDB}.MAPP_PROD_RNG AS MPR
# ON    OP.PROD_ID = MPR.PROD_ID
# LEFT  JOIN ${TXVDB}.PROD_PRICE_PLAN AS PP
# ON    OP.PROD_ID = PP.PROD_ID
# AND   PP.PRICE_PLAN_CLASS_CD = 0    -- Rental Fee
# AND   PP.PRICE_PLAN_SEQ = 1
# AND   PP.END_DATE = '9999-12-31'
# GROUP BY 1,2,3,4,5,6,7,8,9
# )  
# ; 

# -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 
# CREATE TABLE ${STGDB}.TMP_IFRS15_CORP_LSNG_N AS (
# SELECT * FROM VOL_CORP_LSNG
# UNION ALL
# SELECT * FROM VOL_MAIN_PKG
# )  
# ;

# -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
# "`

SCRIPT=`echo "
DROP TABLE IF EXISTS  ${STGDB}.TMP_IFRS15_CORP_LSNG_N CASCADE;

-- Additional/Supplementary
CREATE TABLE ${STGDB}.TMP_IFRS15_CORP_LSNG_N AS 
  SELECT
      SPKD.SEQN                                                       ,
      SPKD.CUST_NUMB                                                  ,
      SPKD.SUBR_NUMB                                                  ,
      SPKD.PACK_CODE                                                  ,
      SPKD.PACK_STRT_DTTM                                             ,
      SPKD.PACK_END_DTTM                                              ,
      SPKD.PACK_TYPE                                                  ,
      IFRS_PKG.PACK_NM                                                ,
      CASE
          WHEN CUST.COMP_CODE = '20' THEN 'DTN'
          WHEN CUST.COMP_CODE = '10' THEN 'DTAC'
      END AS LEGAL_ENTITY,
      TO_CHAR(SUM
          (
              CASE
                  WHEN MPR.PROD_RNG_NM <> 'Leasing & Device rental'
                      THEN ZEROIFNULL(PP.PRC_VAL)
                      ELSE 0
              END
          ),'FM99990.90')
      AS PACK_SVC_FEE,
      TO_CHAR(SUM
          (
              CASE
                  WHEN MPR.PROD_RNG_NM = 'Leasing & Device rental'
                      THEN ZEROIFNULL(PP.PRC_VAL)
                      ELSE 0
              END
          ),'FM99990.90')
      AS PACK_DVC_FEE
  FROM
      ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
      JOIN
          ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
          ON
              SPKD.CUST_NUMB     = CUST.CUST_NUMB
              AND CUST.GRUP_CODE > 0 -- Corp & SME
      JOIN
          (
              SELECT    DISTINCT
                                  PRH.REL_PROD_ID,
                  MPR.PACK_CODE AS PACK_CD        ,
                  MPR.PACK_NAME AS PACK_NM        ,
                  MPR.PROD_RNG_NM                 ,
                  MPR.PACK_TYPE
              FROM
                  (
                      SELECT
                          --        'PKPL_02'||TRIM(IM_CS_PKPL_PCN.PACK_CODE) AS RELTS_PROD_ID,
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
                          AND MPR.PACK_TYPE IN ('20','30') -- Additional/Supplementary package ('20','30')
          )
          AS IFRS_PKG
          ON
              SPKD.PACK_CODE     = IFRS_PKG.PACK_CD
              AND SPKD.PACK_TYPE = IFRS_PKG.PACK_TYPE
      JOIN(
              SELECT
                  B.ELEMENTID AS REL_PROD_ID,
                  A.PACK_CODE               ,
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
      ) AS MPR
      	  ON MPR.PACK_CODE = IFRS_PKG.PACK_CD
      	  AND MPR.PACK_TYPE = IFRS_PKG.PACK_TYPE
              
      LEFT JOIN
          ${DB_BASE}.DWB_PRDCT_PRC_PLN AS PP
          ON
                  MPR.REL_PROD_ID    = PP.PRDCT_ID
              AND PP.PRC_PLN_CLSS_NM = 'Rental Fee'
              AND PP.PRC_PLN_SEQ     = 1
              AND PP.RCRD_END_DT     = '9999-12-31 23:59:59'
  WHERE      
	          SPKD.PACK_STRT_DTTM BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
	      AND SPKD.PACK_STRT_DTTM                                                               < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
	      AND COALESCE(SPKD.SWOF_DTTM,                          TIMESTAMP'9999-12-31 23:59:59') > SPKD.PACK_STRT_DTTM 
  GROUP BY
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9;

-- Main package
INSERT INTO ${STGDB}.TMP_IFRS15_CORP_LSNG_N
  SELECT
      SPKD.SEQN                                                       ,
      SPKD.CUST_NUMB                                                  ,
      SPKD.SUBR_NUMB                                                  ,      
      SPKD.PACK_CODE                                                  ,
      SPKD.PACK_STRT_DTTM                                             ,
      SPKD.PACK_END_DTTM                                              ,
      SPKD.PACK_TYPE                                                  ,
      MPR.PACK_NAME AS PACK_NM                                        ,
      CASE
          WHEN CUST.COMP_CODE = '20' THEN 'DTN'
          WHEN CUST.COMP_CODE = '10' THEN 'DTAC'
      END AS LEGAL_ENTITY,
      TO_CHAR(SUM
          (
              CASE
                  WHEN MPR.PROD_RNG_NM <> 'Leasing & Device rental'
                      THEN ZEROIFNULL(PP.PRC_VAL)
                      ELSE 0
              END
          ),'FM9990.90')
      AS PACK_SVC_FEE,
      TO_CHAR(SUM
          (
              CASE
                  WHEN MPR.PROD_RNG_NM = 'Leasing & Device rental'
                      THEN ZEROIFNULL(PP.PRC_VAL)
                      ELSE 0
              END
          ),'FM9990.90')
      AS PACK_DVC_FEE
  FROM
      ${ODSVWDB}.ODS_CCB_CS_SPKD_PCN AS SPKD
      JOIN
          ${TGTVDB}.ODS_CCB_CS_CUST AS CUST
          ON
              SPKD.CUST_NUMB     = CUST.CUST_NUMB
              AND CUST.GRUP_CODE > 0 -- Corp & SME
      JOIN (
            SELECT CUST_NUMB,SUBR_NUMB,MIN(PACK_STRT_DTTM) AS PACK_STRT_DTTM, MAX(PACK_END_DTTM) AS PACK_END_DTTM
            FROM ${STGDB}.TMP_IFRS15_CORP_LSNG_N
            GROUP BY CUST_NUMB,SUBR_NUMB
--            ORDER BY CUST_NUMB, SUBR_NUMB, PACK_STRT_DTTM, PACK_END_DTTM
            ) AS ADDT
      	  ON ADDT.CUST_NUMB = SPKD.CUST_NUMB
      	  AND ADDT.SUBR_NUMB = SPKD.SUBR_NUMB
      JOIN(
              SELECT
                  B.ELEMENTID AS REL_PROD_ID,
                  A.PACK_CODE               ,
                  C.PROD_RNG_DES AS PROD_RNG_NM,
                  A.PACK_TYPE,
                  A.PACK_DESC    AS PACK_NAME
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
      ) AS MPR
      	  ON MPR.PACK_CODE = SPKD.PACK_CODE
      	  AND MPR.PACK_TYPE = SPKD.PACK_TYPE      	  
      LEFT JOIN
          ${DB_BASE}.DWB_PRDCT_PRC_PLN AS PP
          ON
                  MPR.REL_PROD_ID    = PP.PRDCT_ID
              AND PP.PRC_PLN_CLSS_NM = 'Rental Fee'
              AND PP.PRC_PLN_SEQ     = 1
              AND PP.RCRD_END_DT     = '9999-12-31 23:59:59'
  WHERE      
              SPKD.PACK_STRT_DTTM <= COALESCE(ADDT.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
          AND COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59') >= ADDT.PACK_STRT_DTTM
          AND SPKD.PACK_STRT_DTTM < COALESCE(SPKD.PACK_END_DTTM,TIMESTAMP'9999-12-31 23:59:59')
          AND SPKD.PACK_TYPE = '10'      -- Main package	      
  GROUP BY
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9;
    COMMIT;
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

#-- Export data --#
ExpQry=`echo "
SELECT COALESCE(CAST(TMP.CUST_NUMB AS VARCHAR(255)),'')
      ,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',TMP.SUBR_NUMB) AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.SEQN AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_CODE AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_NM AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_STRT_DTTM AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_END_DTTM AS VARCHAR(255)),'')
      ,COALESCE(TO_CHAR(TMP.PACK_SVC_FEE::DECIMAL(18,2)),'')
      ,COALESCE(TO_CHAR(TMP.PACK_DVC_FEE::DECIMAL(18,2)),'')
      ,COALESCE(CAST(TMP.LEGAL_ENTITY AS VARCHAR(255)),'')
      ,COALESCE(CAST(TMP.PACK_TYPE AS VARCHAR(255)),'')
FROM  ${STGDB}.TMP_IFRS15_CORP_LSNG_N AS TMP
;"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

#Drop Temp table
SCRIPT=`echo "
DROP TABLE IF EXISTS  ${STGDB}.TMP_IFRS15_CORP_LSNG_N CASCADE;
"`
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"
if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Clear temp data FAIL" | tee -a ${LOGFILE}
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

