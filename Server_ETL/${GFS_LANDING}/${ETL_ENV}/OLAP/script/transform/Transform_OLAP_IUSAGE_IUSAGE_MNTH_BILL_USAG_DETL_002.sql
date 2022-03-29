/* #######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_002.sql
#  Project       :  DTAC - AEP
#  Process name  :  IUSAGE_MNTH_BILL_USAG_DETL
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :
#  Description   :  Prepare cdr bill usage
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IUSAGE_MNTH_BILL_USAG_DETL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-03-08        Initial Version
#  2.0       Watcharin KO.    2022-03-04        Change condition find BLL_CYCL_ID 
#  ---------------------------------------------------------------------
######################################################################## */

-----------------------------------------------------------
-- START PREPARE DATA FROM CDR USAGE CHARGE 
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T02;

CREATE TABLE ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T02 
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
SELECT *
FROM 
(
SELECT CHRG.NTWK_ACTY_ID
      ,CHRG.USG_SRVC_PROD_ID
      ,CAST(CHRG.MAIN_OFFER_ID AS VARCHAR(50)) AS MAIN_OFFER_ID
      ,CAST(CASE WHEN CHRG.MAIN_OFFER_ID <> CHRG.CHRGD_PROD_ID THEN CHRG.CHRGD_PROD_ID END AS VARCHAR(50)) AS CHRGD_PROD_ID
      ,CAST(CHRG.DEFND_VAL_ID AS VARCHAR(50)) AS DEFND_VAL_ID
      ,CAST(CASE WHEN CHRG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Second' THEN CHRG.DEFND_VAL_CHRG_DUR_MEAS
                 WHEN CHRG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Items'  THEN (CHRG.DEFND_VAL_CHRG_DUR_MEAS * 60.0000) 
                 ELSE 0.0000 
            END AS DECIMAL(18,4)) / 60.0000 AS CHRG_DUR_MIN
      ,CAST(CASE WHEN CHRG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Byte' THEN CHRG.DEFND_VAL_CHRG_DUR_MEAS ELSE 0.0000 END AS DECIMAL(18,4)) / 1024.0000  AS CHRG_VOL
      ,CHRG.CHRGD_ACCT_ID
      ,CHRG.CHRGD_ACCS_METH_ID
      ,CHRG.NTWK_ACTY_START_DTTM
      ,CHRG.NTWK_ACTY_STAT_DTTM
      ,CHRG.CHRGD_SBSCRPN_ID
      --,CHRG.NTWRK_ACTY_CHRG_AMT
      ,CASE WHEN CHRG.SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN CHRG.SUB_ACCT_CHRG_AMT END AS NTWRK_ACTY_CHRG_AMT
      --,CASE WHEN ZEROIFNULL(CHRG.NTWRK_ACTY_CHRG_AMT) >= 0 THEN 'N' ELSE 'Y' END AS REFUND_FLAG
      ,CASE WHEN ZEROIFNULL(CHRG.SUB_ACCT_CHRG_AMT) >= 0 THEN 'N' ELSE 'Y' END AS REFUND_FLAG
      ,ROW_NUMBER() OVER(PARTITION BY CHRG.NTWK_ACTY_ID ORDER BY CHRG.NTWK_ACTY_STAT_DTTM DESC) AS NTWK_ACTY_SEQN_ID
      ,CASE WHEN CHRG.DEFND_VAL_ID = '3000' THEN COALESCE(RNK.RANK_CD,'4') ELSE RNK.RANK_CD END AS RANK_CD
FROM  ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY AS CHRG
LEFT  JOIN 
(
SELECT CAST(DEFND_VAL_ID AS VARCHAR(50)) AS DEFND_VAL_ID
      --,DEFND_VAL_CLASS_TYPE_GRP_NM
      --,DEFND_VAL_CLASS_TYPE_GRP_DESC
      ,CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'F' THEN '1'
            WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'P' THEN '2'
            WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN '3'
            WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' THEN '4'
            WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'O' THEN '5'
            ELSE '6' END RANK_CD
FROM  ${DB_AGG}.MAPP_POCKET
GROUP BY 1,2
) AS RNK
ON    CAST(CHRG.DEFND_VAL_ID AS VARCHAR(50)) = RNK.DEFND_VAL_ID
WHERE CHRG.PRE_PST_NOW_PMT_CD = '1'  /* POSTPAID */
AND   (--   CHRG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-3),'yyyyMMdd')
       --OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-2),'yyyyMMdd')
       --OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-1),'yyyyMMdd')
       --OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP( ADDDATE(ADD_MONTHS('${DATE_DATE}', -1),-0),'yyyyMMdd')

          CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(to_date(CONCAT(FROM_TIMESTAMP( ADD_MONTHS('${DATE_DATE}', -1) ,'yyyy-MM'),'-',FROM_TIMESTAMP('${DATE_DATE}', 'dd'))),-3), 'yyyyMMdd')
       OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(to_date(CONCAT(FROM_TIMESTAMP( ADD_MONTHS('${DATE_DATE}', -1) ,'yyyy-MM'),'-',FROM_TIMESTAMP('${DATE_DATE}', 'dd'))),-2), 'yyyyMMdd')
       OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(to_date(CONCAT(FROM_TIMESTAMP( ADD_MONTHS('${DATE_DATE}', -1) ,'yyyy-MM'),'-',FROM_TIMESTAMP('${DATE_DATE}', 'dd'))),-1), 'yyyyMMdd')
       OR CHRG.BLL_CYCL_ID = FROM_TIMESTAMP(ADDDATE(to_date(CONCAT(FROM_TIMESTAMP( ADD_MONTHS('${DATE_DATE}', -1) ,'yyyy-MM'),'-',FROM_TIMESTAMP('${DATE_DATE}', 'dd'))),-0), 'yyyyMMdd')
      )

) CHRG
WHERE NTWK_ACTY_SEQN_ID = 1
);

SELECT COUNT(*) FROM ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T02;
REFRESH ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL_T02;

