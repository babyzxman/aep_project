/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_BONS_PRP_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_BONS_PRP.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.DAIL_RFLL_BONS_PRP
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_BONS_PRP
(
    PRP_BONS_DT date NOT NULL,
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID int,
    ACCS_METH_VAL varchar(30),
    PRELODE_CNT int,
    PRELODE_AMT numeric(18,4),
    PRELODE_AMT_IN_MAIN numeric(18,4),
    PRELODE_AMT_IN_BONS numeric(18,4),
    BONS_CNT int,
    BONS_AMT numeric(18,4),
    BONS_AMT_IN_MAIN numeric(18,4),
    BONS_AMT_IN_BONS numeric(18,4),
    HPSV_CNT int,
    HPSV_AMT numeric(18,4),
    HPSV_AMT_IN_MAIN numeric(18,4),
    HPSV_AMT_IN_BONS numeric(18,4),
    RECURR_CNT int,
    RECURR_AMT numeric(18,4),
    RECURR_AMT_IN_MAIN numeric(18,4),
    RECURR_AMT_IN_BONS numeric(18,4),
    LUKDRW_CNT int,
    LUKDRW_AMT numeric(18,4),
    LUKDRW_AMT_IN_MAIN numeric(18,4),
    LUKDRW_AMT_IN_BONS numeric(18,4),
    PROMO_CNT int,
    PROMO_AMT numeric(18,4),
    PROMO_AMT_IN_MAIN numeric(18,4),
    PROMO_AMT_IN_BONS numeric(18,4),
    DAY_LOAD_AMT int,
    COMP_CD varchar(2),
    COMP_SHRT_NM varchar(50),
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    REC_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0));

 --STEP 2 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_RFLL_BONS_PRP','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PRP_BONS_DT,
 PARTY_ID,
 ACCT_ID,
 SBSCRPN_ID,
 ACCS_METH_ID,
 ACCS_METH_VAL,
 COMP_CD,
 COMP_SHRT_NM,
 PRELODE_CNT,
 PRELODE_AMT,
 PRELODE_AMT_IN_MAIN,
 PRELODE_AMT_IN_BONS,
 BONS_CNT,
 BONS_AMT,
 BONS_AMT_IN_MAIN,
 BONS_AMT_IN_BONS,
 HPSV_CNT,
 HPSV_AMT,
 HPSV_AMT_IN_MAIN,
 HPSV_AMT_IN_BONS,
 RECURR_CNT,
 RECURR_AMT,
 RECURR_AMT_IN_MAIN,
 RECURR_AMT_IN_BONS,
 LUKDRW_CNT,
 LUKDRW_AMT,
 LUKDRW_AMT_IN_MAIN,
 LUKDRW_AMT_IN_BONS,
 PROMO_CNT,
 PROMO_AMT,
 PROMO_AMT_IN_MAIN,
 PROMO_AMT_IN_BONS,
 DAY_LOAD_AMT,
 BUSINESS_DATE,
 REC_START_DT,
 REC_END_DT,
 REC_DELETED_FLAG,
 CTL_ID,
 INS_PROC_NAME,
 INS_TXF_BATCHID,
 UPD_PROC_NAME,
 UPD_TXF_BATCHID
 )
SELECT  
      RABD.BONUS_DT PRP_BONS_DT,
      RABD.PRMRY_ACCT_ID      AS PARTY_ID,
     CAST(RABD.ACCT_ID AS INT)      AS ACCT_ID, 
     CAST(RABD.SBSCRPN_ID AS INT)      AS SBSCRPN_ID,
      RABD.MSISDN ACCS_METH_ID,
      RABD.MSISDN ACCS_METH_VAL, 
      RABD.COMP_CD AS COMP_CD,
      CO_TYPE.CO_TYPE_SHRT_NM  AS COMP_SHRT_NM,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT > 0
               THEN RABD.NO_OF_TXN ELSE 0
         END
      ) AS PRELODE_CNT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT > 0
               THEN RABD.BONUS_IN_MAIN_AMT + RABD.BONUS_IN_BONUS_AMT  ELSE 0
         END
      ) AS PRELODE_AMT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT > 0
         THEN RABD.BONUS_IN_MAIN_AMT ELSE 0
         END
      ) AS PRELODE_AMT_IN_MAIN,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT > 0
               THEN RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS PRELODE_AMT_IN_BONS,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC IN ('Onetime Bonus', 'Bonus of Campaign')
               THEN RABD.NO_OF_TXN ELSE 0
         END
      ) AS BONS_CNT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC IN ('Onetime Bonus', 'Bonus of Campaign')
               THEN RABD.BONUS_IN_MAIN_AMT + RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS BONS_AMT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC IN ('Onetime Bonus', 'Bonus of Campaign')
         THEN RABD.BONUS_IN_MAIN_AMT ELSE 0
         END
      ) AS BONS_AMT_IN_MAIN,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC IN ('Onetime Bonus', 'Bonus of Campaign')
               THEN RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS BONS_AMT_IN_BONS,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC LIKE '%Happy Bank%'
               THEN RABD.NO_OF_TXN ELSE 0
         END
      ) AS HPSV_CNT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC LIKE '%Happy Bank%'
               THEN RABD.BONUS_IN_MAIN_AMT + RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS HPSV_AMT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC LIKE '%Happy Bank%'
         THEN RABD.BONUS_IN_MAIN_AMT ELSE 0
         END
      ) AS HPSV_AMT_IN_MAIN,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC LIKE '%Happy Bank%'
               THEN RABD.BONUS_IN_BONUS_AMT ELSE 0
      	END
      ) AS HPSV_AMT_IN_BONS,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Recurring Bonus'
               THEN RABD.NO_OF_TXN ELSE 0
         END
      ) AS RECURR_CNT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Recurring Bonus'
               THEN RABD.BONUS_IN_MAIN_AMT + RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS RECURR_AMT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Recurring Bonus'
         THEN RABD.BONUS_IN_MAIN_AMT ELSE 0
         END
      ) AS RECURR_AMT_IN_MAIN,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Recurring Bonus'
               THEN RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS RECURR_AMT_IN_BONS,
      0 AS LUKDRW_CNT,
      0 AS LUKDRW_AMT,
      0 AS LUKDRW_AMT_IN_MAIN,
      0 AS LUKDRW_AMT_IN_BONS,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of First Activation'
               THEN RABD.NO_OF_TXN ELSE 0
         END
      ) AS PROMO_CNT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of First Activation'
               THEN RABD.BONUS_IN_MAIN_AMT+ RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS PROMO_AMT,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of First Activation'
         THEN RABD.BONUS_IN_MAIN_AMT ELSE 0
      END
      ) AS PROMO_AMT_IN_MAIN,
      SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of First Activation'
               THEN RABD.BONUS_IN_BONUS_AMT ELSE 0
         END
      ) AS PROMO_AMT_IN_BONS,
        SUM(CASE WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT > 0
                 THEN RABD.VLDY_DAY_ADD
                 WHEN RABD.BONUS_TYPE_DESC = 'Bonus of Preload' AND RABD.BONUS_IN_MAIN_AMT <= 0 THEN 0
            ELSE RABD.VLDY_DAY_ADD END  ) AS DAY_LOAD_AMT
	  ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID     
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID        
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID   
 FROM ${DB_COMMON}.REFILL_A_BONUS_DAILY RABD
LEFT JOIN ${DB_AGG}.dim_co_type CO_TYPE
ON CO_TYPE.CO_TYPE_SRC_CD  = RABD.COMP_CD 
WHERE RABD.BONUS_DT =  to_timestamp('${DATE_DATE}', 'yyyy-MM-dd')   
AND RABD.BONUS_IN_MAIN_AMT+ RABD.BONUS_IN_BONUS_AMT > 0
GROUP BY 1,2,3,4,5,6,7,8,34,35;