/* #######################################################################
#  Script        :  Transform_OLAP_MINING_MINING_BS_INTR_BAL_IVR_MNTH_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  MINING_BS_INTR_BAL_IVR_MNTH
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :  
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA_MN.BS_INTR_BAL_IVR_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-02-24         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

DROP TABLE IF EXISTS ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH;
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_VOICE_FEE_USAGE;

CREATE EXTERNAL TABLE ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH
(
       NTWRK_ACTVTY_ID VARCHAR(100)
      ,CHRGD_SBSCRPN_ID DECIMAL(38,4)
      ,TRMNG_ACCS_METH_ID VARCHAR(100)
      ,KEY_MNTH VARCHAR(10)
)
 AS 
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/imining_bs_intr_bal_ivr_mnth/*/*.parq' 
PARQUET (hive_partition_cols='KEY_MNTH',allow_no_match='true') ;

CREATE TABLE ${DB_STAGE}.MINING_VOICE_FEE_USAGE  AS 
(
SELECT
       KEY_MNTH::INT
      ,NTWRK_ACTVTY_ID::VARCHAR(100)
      ,CHRGD_SBSCRPN_ID::DECIMAL(38,4)
      --,${DB_BASE}.secureaccess('AlphaNumeric',TRMNG_ACCS_METH_ID::VARCHAR(100)) AS TRMNG_ACCS_METH_ID
      ,TRMNG_ACCS_METH_ID::VARCHAR(100)
FROM  ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH
WHERE KEY_MNTH = '${MONTH_ID}'    
) ;
 
CREATE LOCAL TEMPORARY TABLE V_BS_INTR_BAL_IVR_MNTH
 ON COMMIT PRESERVE ROWS AS
SELECT 
       _twmVC0.SUBR_ID  AS  ROOT_SBSCRPN_ID 
      ,_twmVC1.CURR_SBSCRPN_ID AS  CURR_SBSCRPN_ID 
      ,_twmVC1.KEY_MNTH  AS  KEY_MNTH 
      ,_twmVC1.FULL_MNTH_FLG AS  FULL_MNTH_FLG 
      ,COUNT(_twmVC2.NTWRK_ACTVTY_ID ) AS CHK_BAL_IVR_CNT 
FROM  ${DB_AGG_MN}.BS_CUST_MNTH  AS  _twmVC1 
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC  AS _twmVC0 
ON    _twmVC1.ROOT_SBSCRPN_ID  =  _twmVC0.SUBR_ID 
AND   CAST('${MONTH_FDATE} 00:00:00' AS TIMESTAMP) <=  _twmVC0.SBSCRPN_END_DT 
AND   CAST('${MONTH_LDATE} 23:59:59' AS TIMESTAMP) >=  _twmVC0.SBSCRPN_START_DT 
INNER JOIN 
( 
SELECT 
       _twmVC1.CHRGD_SBSCRPN_ID  AS  CHRGD_SBSCRPN_ID 
     , _twmVC1.NTWRK_ACTVTY_ID  AS NTWRK_ACTVTY_ID 
FROM  ${DB_STAGE}.MINING_VOICE_FEE_USAGE  AS _twmVC1 
WHERE _twmVC1.TRMNG_ACCS_METH_ID LIKE '*1001%'
OR    _twmVC1.TRMNG_ACCS_METH_ID LIKE '66*1001%'
OR    _twmVC1.TRMNG_ACCS_METH_ID LIKE '*1811%'
OR    _twmVC1.TRMNG_ACCS_METH_ID LIKE '66*1811%'
GROUP BY 1, 2
) AS  _twmVC2 
ON    _twmVC0.CURR_SBSCRPN_ID  =  _twmVC2.CHRGD_SBSCRPN_ID 
WHERE _twmVC1.KEY_MNTH  = ${MONTH_ID}
GROUP BY 1, 2, 3, 4
;

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       ROOT_SBSCRPN_ID
      ,CURR_SBSCRPN_ID
      ,KEY_MNTH
      ,FULL_MNTH_FLG
      ,CHK_BAL_IVR_CNT
      ,START_DATE
      ,END_DATE
      ,RECORD_DELETED_FLAG
      ,CTL_ID
      --,PROCESS_NAME
      ,PROCESS_ID
      ,UPDATE_PROCESS_NAME
      ,UPDATE_PROCESS_ID
      ,START_TS
      ,END_TS
      ,BUSINESS_DATE
)
SELECT
       ROOT_SBSCRPN_ID
      ,CURR_SBSCRPN_ID
      ,KEY_MNTH
      ,FULL_MNTH_FLG
      ,CHK_BAL_IVR_CNT
      ,CAST('${MONTH_LDATE}' AS DATE) AS START_DATE
      ,CAST('9999-12-31' AS DATE) AS END_DATE
      ,'0' AS RECORD_DELETED_FLAG
      ,NULL  AS CTL_ID
      --,NULL  AS PROCESS_NAME
      ,NULL AS PROCESS_ID
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID
      ,CAST('${MONTH_LDATE} 00:00:00' AS TIMESTAMP(0)) AS START_TS
      ,'9999-12-31 23:59:59' AS END_TS
      ,CAST('${MONTH_LDATE}' AS DATE) AS BUSINESS_DATE
FROM  V_BS_INTR_BAL_IVR_MNTH ;

/* -------------------------------------------------------------
 --Clear Space
----------------------------------------------------------------*/
--SELECT RELEASE_JVM_MEMORY();
DROP TABLE IF EXISTS ${DB_STAGE}.IMINING_BS_INTR_BAL_IVR_MNTH;
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_VOICE_FEE_USAGE;

