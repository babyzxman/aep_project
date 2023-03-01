/* #######################################################################
#  Script        :  Transform_OLAP_USAGE_USAGE_DAIL_USG_5G_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  USAGE_DAIL_USG_5G
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :
#  Description   :
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA.USAGE_DAIL_USG_5G
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-06-07         Initial Version
#  2.0       Naruebej H.      2023-02-27         Add join condition PLMN for mast_cell_site
#  ---------------------------------------------------------------------
######################################################################## */

-----------------------------------------------------------
-- PREPARE DATA FROM COMMON USAGE 
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_5G;
CREATE EXTERNAL TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_5G
(
      SUBR_NUMB VARCHAR(12),
      CALL_STRT_DTTM  VARCHAR(30),
      ORGT_SWID VARCHAR(15),
      IMEI_NUMB VARCHAR(20),
      MD_DURN INTEGER,
      DURN INTEGER,
      ROWNUMBER INTEGER
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/iusage_dail_usg_5g/*.parq'
PARQUET (allow_no_match='true');

CREATE LOCAL TEMPORARY TABLE VOL_CDR_USG
 ON COMMIT PRESERVE ROWS AS
SELECT SL.SUBR_ID
      ,SL.CURR_SBSCRPN_ID AS SBSCRPN_ID
      ,CAST(USG.CALL_STRT_DTTM AS TIMESTAMP) AS CALL_STRT_DTTM
      ,CASE WHEN SUBSTR(TRIM(USG.ORGT_SWID),1,5) IN ('52018','52005','52047') THEN TRIM(USG.ORGT_SWID) END AS CELL_SITE_ID
      ,USG.ORGT_SWID
      ,CELL.SITE_ID    
      ,CELL.PROVINCE_EN AS PROVINCE  
      ,CELL.AMPHUR_EN AS AMPHUR  
      ,CELL.TUMBON_EN AS TAMBON
      ,USG.IMEI_NUMB
      ,USG.MD_DURN AS DUR_MEAS
      ,USG.DURN AS TTL_DATA_VOL_NUM
FROM  ${DB_STAGE}.IUSAGE_DAIL_USG_5G AS USG
LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON   USG.SUBR_NUMB = SL.MSISDN
AND  CAST(USG.CALL_STRT_DTTM AS TIMESTAMP) BETWEEN SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT
LEFT JOIN ${DB_BASE}.DWR_NW_MAST_CELL_SITE AS CELL
ON   CAST(SUBSTR(TRIM(USG.ORGT_SWID),11,5) AS INT) = CAST(CELL.CI AS INT)
AND  CAST(SUBSTR(TRIM(USG.ORGT_SWID),6,5) AS INT)  = CELL.LAC
AND  CAST(SUBSTR(TRIM(USG.ORGT_SWID),1,5) AS INT)  = CELL.PLMN
WHERE USG.ROWNUMBER = 1
--AND  CELL.FILE_DATE = DATE '${DATE_DATE}'
LIMIT 1 OVER(PARTITION BY SL.SUBR_ID,SL.CURR_SBSCRPN_ID,USG.CALL_STRT_DTTM,USG.ORGT_SWID,USG.IMEI_NUMB ORDER BY CELL.BUSINESS_DATE DESC)
SEGMENTED BY HASH (SUBR_ID,SBSCRPN_ID,CALL_STRT_DTTM) ALL NODES;

CREATE LOCAL TEMPORARY TABLE VOL_USG_5G
 ON COMMIT PRESERVE ROWS AS
SELECT
    USG.SUBR_ID
   ,USG.SBSCRPN_ID
   ,CAST(USG.CALL_STRT_DTTM AS DATE) AS CALL_DT
   ,EXTRACT(HOUR FROM USG.CALL_STRT_DTTM) AS CALL_HR
   ,USG.MAIN_PKG_CD
   ,USG.CELL_SITE_ID  
   ,USG.ORGT_SWID 
   ,USG.SITE_ID     
   ,USG.PROVINCE  
   ,USG.AMPHUR  
   ,USG.TAMBON  
   ,USG.IMEI_NUMB
   ,COUNT(1) AS NO_TXN
   ,SUM(USG.TTL_DATA_VOL_NUM)/1024.0000 AS DATA_KB
   ,SUM(USG.DUR_MEAS) AS DURN
FROM
(
SELECT
    USG.SUBR_ID
   ,USG.SBSCRPN_ID
   ,USG.CALL_STRT_DTTM
   ,SPKD.PACK_CODE AS MAIN_PKG_CD
   ,USG.CELL_SITE_ID
   ,USG.ORGT_SWID
   ,USG.SITE_ID
   ,USG.PROVINCE
   ,USG.AMPHUR
   ,USG.TAMBON
   ,USG.IMEI_NUMB
   ,USG.TTL_DATA_VOL_NUM
   ,USG.DUR_MEAS

FROM  VOL_CDR_USG AS USG
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SPKD_PCN SPKD
ON    SPKD.SBSCRPN_ID =  USG.SBSCRPN_ID
AND   SPKD.PACK_STRT_DTTM <= USG.CALL_STRT_DTTM
AND   CASE WHEN SPKD.PACK_END_DTTM IS NULL
           THEN CASE WHEN SPKD.SWOF_DTTM IS NOT NULL THEN SPKD.SWOF_DTTM
                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
                END
           ELSE CASE WHEN SPKD.SWOF_DTTM IS NULL THEN SPKD.PACK_END_DTTM
                     WHEN SPKD.SWOF_DTTM IS NOT NULL AND SPKD.EXPR_FLAG = 1 THEN SPKD.SWOF_DTTM
                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
                END
      END >=  USG.CALL_STRT_DTTM
WHERE  SPKD.PACK_TYPE = '10' -- Main Package
AND    CASE WHEN SPKD.PACK_END_DTTM IS NULL
           THEN CASE WHEN SPKD.SWOF_DTTM IS NOT NULL THEN SPKD.SWOF_DTTM
                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
                END
           ELSE CASE WHEN SPKD.SWOF_DTTM IS NULL THEN SPKD.PACK_END_DTTM
                     WHEN SPKD.SWOF_DTTM IS NOT NULL AND SPKD.EXPR_FLAG = 1 THEN SPKD.SWOF_DTTM
                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
                END
      END >= SPKD.PACK_STRT_DTTM
LIMIT 1 OVER(PARTITION BY USG.SUBR_ID,USG.SBSCRPN_ID,USG.CALL_STRT_DTTM,USG.ORGT_SWID,USG.IMEI_NUMB ORDER BY SPKD.PACK_STRT_DTTM  DESC)
) USG
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12
SEGMENTED BY HASH (SUBR_ID,SBSCRPN_ID,CALL_DT,CALL_HR) ALL NODES;


-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
--DELETE FROM ${TGTVWDB}.DAIL_USG_5G 
--WHERE  DT =  DATE '${DATE_DATE}' 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
       DT
      ,CALL_DT
      ,CALL_HR
      ,SUBR_ID
      ,SBSCRPN_ID
      ,MAIN_PKG_CD
      ,CELL_SITE_ID 
      ,ORGT_SWID
      ,SITE_ID 
      ,PROVINCE 
      ,AMPHUR  
      ,TAMBON   
      ,IMEI_NUMB
      ,NO_TXN
      ,DATA_KB
      ,DURN
      ,REC_START_DT 
      ,REC_END_DT 
      ,REC_DELETED_FLAG 
      ,CTL_ID  
      ,INS_PROC_NAME  
      ,INS_TXF_BATCHID  
      ,UPD_PROC_NAME 
      ,UPD_TXF_BATCHID 
      ,BUSINESS_DATE
)
SELECT DATE '${DATE_DATE}' AS DT
      ,CALL_DT
      ,CALL_HR
      ,SUBR_ID
      ,SBSCRPN_ID
      ,MAIN_PKG_CD
      ,CELL_SITE_ID
      ,ORGT_SWID
      ,SITE_ID
      ,PROVINCE
      ,AMPHUR
      ,TAMBON
      ,IMEI_NUMB
      ,NO_TXN
      ,DATA_KB
      ,DURN
      ,'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_USG_5G
;

