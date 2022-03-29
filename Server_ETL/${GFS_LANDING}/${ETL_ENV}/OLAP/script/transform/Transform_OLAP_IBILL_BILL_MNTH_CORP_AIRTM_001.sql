/*BILL_MNTH_CORP_AIRTM_001.sql*/
/*-----------------------------------------
---- Usage (CDR) ----
-----------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_USG_BILL_DAY;
CREATE TABLE ${DB_STAGE}.VOL_USG_BILL_DAY AS
SELECT BDI.BILL_DAY_INSTC_ID
FROM  ${DB_COMMON}.BILL_D_BILL_DAY_INSTC BDI
INNER JOIN ${DB_COMMON}.BILL_DAY BD
ON    BDI.BILL_DAY_ID = BD.BILL_DAY
WHERE BDI.BILL_MTH_VAL = '${PREV_MONTH_ID}'
AND   BD.BILL_CYC_ID = ${CYCLE_NO}
AND   BDI .BILL_RUN_STAT_CD = 3
;

SELECT MIN(BILL_DAY_INSTC_ID),  MAX(BILL_DAY_INSTC_ID) FROM ${DB_STAGE}.VOL_USG_BILL_DAY;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_USG_NTWK_ACTY_RATED_USG;
CREATE TABLE ${DB_STAGE}.VOL_USG_NTWK_ACTY_RATED_USG AS
SELECT *
FROM (
SELECT USG.NTWRK_ACTVTY_ID as NTWK_ACTY_ID
      ,CAST(USG.NTWK_ACTY_START_DTTM AS TIMESTAMP) as NTWK_ACTY_START_DTTM
      ,USG.BLL_CYCL_ID AS BILL_DAY_INSTC_ID
      ,USG.CHRGD_ACCT_ID
      ,USG.CHRGD_SBSCRPN_ID
      ,USG.CHRGD_ACCS_METH_ID
      ,USG.PRIM_DEFND_VAL_ID DEFND_VAL_ID
      ,USG.USG_SRVC_PROD_ID
      ,USG.GPRS_CHRG_ID
      ,USG.GGSN_IP_ADDR
      ,USG.PRIM_OFFER_ID
      ,USG.PRIM_PROD_ID
      ,USG.DATA_DT
      ,USG.NCALL
      ,ROW_NUMBER() OVER (PARTITION BY NTWRK_ACTVTY_ID ORDER BY ACTVTY_TMSTMP DESC) AS XROW_NUM
FROM  ${DB_COMMON}.USG_A_USAGE_DAILY AS USG
WHERE USG.PRE_PST_NOW_PMT_CD = '1'
AND   (   USG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-3),'yyyyMMdd')
       OR USG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-2),'yyyyMMdd')
       OR USG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-1),'yyyyMMdd')
       OR USG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-0),'yyyyMMdd')
      )
--AND   CAST(USG.BLL_CYCL_ID AS BIGINT)>= (SELECT MIN(BILL_DAY_INSTC_ID) FROM ${DB_STAGE}.VOL_USG_BILL_DAY)
--AND   CAST(USG.BLL_CYCL_ID AS BIGINT) <= (SELECT MAX(BILL_DAY_INSTC_ID) FROM ${DB_STAGE}.VOL_USG_BILL_DAY)
)AAA
WHERE AAA.XROW_NUM =1;

SELECT COUNT(*) FROM ${DB_STAGE}.VOL_USG_NTWK_ACTY_RATED_USG;

--DROP TABLE IF EXISTS ${DB_STAGE}.VOL_NTWK_ACTY_START_DTTM;
--CREATE TABLE ${DB_STAGE}.VOL_NTWK_ACTY_START_DTTM AS
--SELECT 1 AS ID
--      ,MIN(RATE_USG.NTWK_ACTY_START_DTTM) AS MIN_NTWK_ACTY_START_DTTM
--      ,MAX(RATE_USG.NTWK_ACTY_START_DTTM) AS MAX_NTWK_ACTY_START_DTTM
--FROM  ${DB_STAGE}.VOL_USG_NTWK_ACTY_RATED_USG RATE_USG
--WHERE RATE_USG.NTWK_ACTY_START_DTTM IS NOT NULL;

--SELECT * FROM ${DB_STAGE}.VOL_NTWK_ACTY_START_DTTM;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG_01;
CREATE TABLE ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG_01 as
SELECT* FROM (
SELECT USG_CHRG.NTWK_ACTY_ID
      ,USG_CHRG.NTWK_ACTY_START_DTTM
      ,USG_CHRG.CHRGD_ACCT_ID
      ,USG_CHRG.CHRGD_SBSCRPN_ID
      ,USG_CHRG.CHRGD_ACCS_METH_ID
      ,USG_CHRG.DEFND_VAL_ID
      ,USG_CHRG.USG_SRVC_PROD_ID
      ,USG_CHRG.MAIN_OFFER_ID
      ,USG_CHRG.CHRGD_PROD_ID
      ,USG_CHRG.DATA_DT
     -- ,ROW_NUMBER() OVER(PARTITION BY NTWK_ACTY_ID ORDER BY NTWK_ACTY_STAT_DTTM DESC) AS XROW_NUM
      ,ROW_NUMBER() OVER(PARTITION BY NTWK_ACTY_ID, DEFND_VAL_ID ORDER BY NTWK_ACTY_STAT_DTTM DESC) AS XROW_NUM
FROM  ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY AS USG_CHRG
WHERE USG_CHRG.PRE_PST_NOW_PMT_CD = '1'  /* Postpaid */
--AND   USG_CHRG.NTWK_ACTY_START_DTTM >= (SELECT MIN_NTWK_ACTY_START_DTTM FROM ${DB_STAGE}.VOL_NTWK_ACTY_START_DTTM WHERE ID = 1)
--AND   USG_CHRG.NTWK_ACTY_START_DTTM <= (SELECT MAX_NTWK_ACTY_START_DTTM FROM ${DB_STAGE}.VOL_NTWK_ACTY_START_DTTM WHERE ID = 1)
--AND   CAST(USG_CHRG.BLL_CYCL_ID AS BIGINT) >= (SELECT MIN(BILL_DAY_INSTC_ID) FROM ${DB_STAGE}.VOL_USG_BILL_DAY)
--AND   CAST(USG_CHRG.BLL_CYCL_ID AS BIGINT) <= (SELECT MAX(BILL_DAY_INSTC_ID) FROM ${DB_STAGE}.VOL_USG_BILL_DAY)
AND   (   USG_CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-3),'yyyyMMdd')
       OR USG_CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-2),'yyyyMMdd')
       OR USG_CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-1),'yyyyMMdd')
       OR USG_CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-0),'yyyyMMdd')
      )
)xxx
WHERE XROW_NUM=1;

SELECT COUNT(*) FROM ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG_01;

--VOL_USG_NTWK_USG_CHRG
TRUNCATE TABLE ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG;
INSERT INTO ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG
SELECT USG.NTWK_ACTY_ID
      ,USG.BILL_DAY_INSTC_ID
      ,USG.GPRS_CHRG_ID
      ,USG.GGSN_IP_ADDR
      ,USG.NCALL
/*
 ----------- Add Coalesce funciton for support case left join --------------
      ,USG_CHRG.CHRGD_ACCT_ID
      ,CAST(USG_CHRG.CHRGD_SBSCRPN_ID AS DECIMAL(19,0)) AS CHRGD_SBSCRPN_ID  -- for external table
      ,USG_CHRG.CHRGD_ACCS_METH_ID
      ,USG_CHRG.DEFND_VAL_ID
      ,USG_CHRG.USG_SRVC_PROD_ID
      ,USG_CHRG.MAIN_OFFER_ID 
 ----------------------- LEFT JOIN Because missed non charged record for content -----------------
*/
      ,COALESCE(USG_CHRG.CHRGD_ACCT_ID, USG.CHRGD_ACCT_ID) AS CHRGD_ACCT_ID
      ,CAST(COALESCE(USG_CHRG.CHRGD_SBSCRPN_ID,USG.CHRGD_SBSCRPN_ID)  AS DECIMAL(19,0)) AS CHRGD_SBSCRPN_ID /*for external table*/
      ,COALESCE(USG_CHRG.CHRGD_ACCS_METH_ID, USG.CHRGD_ACCS_METH_ID) AS CHRGD_ACCS_METH_ID
      ,COALESCE(USG_CHRG.DEFND_VAL_ID , USG.DEFND_VAL_ID) AS DEFND_VAL_ID
      ,COALESCE(USG_CHRG.USG_SRVC_PROD_ID, CAST(USG.USG_SRVC_PROD_ID AS INT) ) USG_SRVC_PROD_ID
      ,COALESCE(USG_CHRG.MAIN_OFFER_ID, USG.PRIM_OFFER_ID) AS MAIN_OFFER_ID
      ,USG_CHRG.CHRGD_PROD_ID
FROM  ${DB_STAGE}.VOL_USG_NTWK_ACTY_RATED_USG AS USG
LEFT JOIN ${DB_STAGE}.VOL_USG_NTWK_USG_CHRG_01 AS USG_CHRG
ON    USG.NTWK_ACTY_ID = USG_CHRG.NTWK_ACTY_ID
AND   USG.NTWK_ACTY_START_DTTM = USG_CHRG.NTWK_ACTY_START_DTTM
AND   USG.DATA_DT = USG_CHRG.DATA_DT
;
/*
+----------------------------------------------------------------------------------------+
| result                                                                                 |
+----------------------------------------------------------------------------------------+
| CREATE TABLE dtphtt.vol_usg_ntwk_usg_chrg (                                            |
|   ntwk_acty_id VARCHAR(100),                                                           |
|   bill_day_instc_id VARCHAR(50),                                                       |
|   gprs_chrg_id VARCHAR(100),                                                           |
|   ggsn_ip_addr VARCHAR(100),                                                           |
|   chrgd_acct_id STRING,                                                                |
|   chrgd_sbscrpn_id DECIMAL(19,0),                                                      |
|   chrgd_accs_meth_id STRING,                                                           |
|   defnd_val_id STRING,                                                                 |
|   usg_srvc_prod_id INT,                                                                |
|   main_offer_id STRING,                                                                |
|   chrgd_prod_id STRING                                                                 |
| )                                                                                      |
| STORED AS PARQUET                                                                      |
| LOCATION 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/vol_usg_ntwk_usg_chrg' |
|                                                                                        |
+----------------------------------------------------------------------------------------+
*/

