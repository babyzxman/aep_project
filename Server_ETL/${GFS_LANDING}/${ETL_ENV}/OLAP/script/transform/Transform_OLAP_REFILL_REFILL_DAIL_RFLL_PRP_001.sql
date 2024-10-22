/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_PRP_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_PRP.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_RFLL_PRP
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
#  2.0       Nattawut K.           2024-10-24      TPM240500005 TMN Proserm Improvement:: Add column 4 column
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_PRP
(
    PRP_RFLL_DT date NOT NULL,
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID varchar(30),
    ACCS_METH_VAL varchar(30),
    COMP_CD varchar(2),
    COMP_SHRT_NM varchar(50),
    PRICE_SELL numeric(18,4),
    PRICE_LOAD numeric(18,4),
    DAY_LOAD int,
    VCHR_CNT int,
    VCHR_AMT numeric(18,4),
    VCHR_AMT_IN_MAIN numeric(18,4),
    VCHR_AMT_IN_BONS numeric(18,4),
    ECHNL_CNT int,
    ECHNL_AMT numeric(18,4),
    ECHNL_AMT_IN_MAIN numeric(18,4),
    ECHNL_AMT_IN_BONS numeric(18,4),
    POP2PRP_CNT int,
    POP2PRP_AMT numeric(18,4),
    POP2PRP_AMT_IN_MAIN numeric(18,4),
    POP2PRP_AMT_IN_BONS numeric(18,4),
    AIR_BULK_CNT int,
    AIR_BULK_AMT numeric(18,4),
    AIR_BULK_AMT_IN_MAIN numeric(18,4),
    AIR_BULK_AMT_IN_BONS numeric(18,4),
    CORP_CNT int,
    CORP_AMT numeric(18,4),
    CORP_AMT_IN_MAIN numeric(18,4),
    CORP_AMT_IN_BONS numeric(18,4),
    VCHR_OTH_CNT int,
    VCHR_OTH_AMT numeric(18,4),
    VCHR_OTH_AMT_IN_MAIN numeric(18,4),
    VCHR_OTH_AMT_IN_BONS numeric(18,4),
    CASH_CNT int,
    CASH_AMT numeric(18,4),
    CASH_AMT_IN_MAIN numeric(18,4),
    CASH_AMT_IN_BONS numeric(18,4),
    CASH_OTH_CNT int,
    CASH_OTH_AMT numeric(18,4),
    CASH_OTH_AMT_IN_MAIN numeric(18,4),
    CASH_OTH_AMT_IN_BONS numeric(18,4),
    ECASH_CNT int,
    ECASH_AMT numeric(18,4),
    ECASH_AMT_IN_MAIN numeric(18,4),
    ECASH_AMT_IN_BONS numeric(18,4),
    ECASH_OTH_CNT int,
    ECASH_OTH_AMT numeric(18,4),
    ECASH_OTH_AMT_IN_MAIN numeric(18,4),
    ECASH_OTH_AMT_IN_BONS numeric(18,4),
    DTAC_ONLINE_CNT numeric(18,4),
    DTAC_ONLINE_AMT numeric(18,4),
    DTAC_ONLINE_AMT_IN_MAIN numeric(18,4),
    DTAC_ONLINE_AMT_IN_BONS numeric(18,4),
    PRSRM_ERFLL_CNT int,
    PRSRM_ERFLL_AMT numeric(18,4),
    PRSRM_ERFLL_AMT_IN_MAIN numeric(18,4),
    PRSRM_ERFLL_AMT_IN_BONS numeric(18,4),
	ADJ_PRSRM_CNT numeric(18,4),
	ADJ_PRSRM_AMT numeric(18,4),
	ADJ_PRSRM_AMT_IN_MAIN numeric(18,4),
	ADJ_PRSRM_AMT_IN_BONS numeric(18,4),
    EDW_ACCS_METH_ID INTEGER,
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
    DW_LAST_UPDATE_TIME timestamp(0)
);

 --STEP 2 DELETE BEFORE INSERT--

SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_RFLL_PRP','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PRP_RFLL_DT,
 PARTY_ID,
 ACCT_ID,
 SBSCRPN_ID,
 ACCS_METH_ID,
 ACCS_METH_VAL,
 COMP_CD,
 COMP_SHRT_NM,
 PRICE_SELL,
 PRICE_LOAD,
 DAY_LOAD,
 VCHR_CNT,
 VCHR_AMT,
 VCHR_AMT_IN_MAIN,
 VCHR_AMT_IN_BONS,
 ECHNL_CNT,
 ECHNL_AMT,
 ECHNL_AMT_IN_MAIN,
 ECHNL_AMT_IN_BONS,
 POP2PRP_CNT,
 POP2PRP_AMT,
 POP2PRP_AMT_IN_MAIN,
 POP2PRP_AMT_IN_BONS,
 AIR_BULK_CNT,
 AIR_BULK_AMT,
 AIR_BULK_AMT_IN_MAIN,
 AIR_BULK_AMT_IN_BONS,
 CORP_CNT,
 CORP_AMT,
 CORP_AMT_IN_MAIN,
 CORP_AMT_IN_BONS,
 VCHR_OTH_CNT,
 VCHR_OTH_AMT,
 VCHR_OTH_AMT_IN_MAIN,
 VCHR_OTH_AMT_IN_BONS,
 CASH_CNT,
 CASH_AMT,
 CASH_AMT_IN_MAIN,
 CASH_AMT_IN_BONS,
 CASH_OTH_CNT,
 CASH_OTH_AMT,
 CASH_OTH_AMT_IN_MAIN,
 CASH_OTH_AMT_IN_BONS,
 ECASH_CNT,
 ECASH_AMT,
 ECASH_AMT_IN_MAIN,
 ECASH_AMT_IN_BONS,
 ECASH_OTH_CNT,
 ECASH_OTH_AMT,
 ECASH_OTH_AMT_IN_MAIN,
 ECASH_OTH_AMT_IN_BONS,
 DTAC_ONLINE_CNT,
 DTAC_ONLINE_AMT,
 DTAC_ONLINE_AMT_IN_MAIN,
 DTAC_ONLINE_AMT_IN_BONS,
 PRSRM_ERFLL_CNT, /* TPM240500005 TMN Proserm Improvement */
 PRSRM_ERFLL_AMT, /* TPM240500005 TMN Proserm Improvement */
 PRSRM_ERFLL_AMT_IN_MAIN, /* TPM240500005 TMN Proserm Improvement */
 PRSRM_ERFLL_AMT_IN_BONS, /* TPM240500005 TMN Proserm Improvement */
 ADJ_PRSRM_CNT,/*ADD Newcolumn TPM240500005 TMN Proserm Improvement */
 ADJ_PRSRM_AMT,/*ADD Newcolumn TPM240500005 TMN Proserm Improvement */
 ADJ_PRSRM_AMT_IN_MAIN,/*ADD Newcolumn TPM240500005 TMN Proserm Improvement */
 ADJ_PRSRM_AMT_IN_BONS,/*ADD Newcolumn TPM240500005 TMN Proserm Improvement */
 EDW_ACCS_METH_ID,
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
       RECHRG_DT AS PRP_RFLL_DT
      ,RARD.PRMRY_ACCT_ID AS PARTY_ID
      ,CAST(RARD.ACCT_ID AS INT) AS ACCT_ID
      ,RARD.SBSCRPN_ID AS SBSCRPN_ID
      ,RARD.MSISDN AS ACCS_METH_ID
      ,RARD.MSISDN AS ACCS_METH_VAL
      ,CO_TYPE.CO_TYPE_SRC_CD AS COMP_CD
      ,CO_TYPE.CO_TYPE_SHRT_NM AS COMP_SHRT_NM     
      ,RARD.RECHRG_PRICE_SELL     AS PRICE_SELL
      ,RARD.RECHRG_PRICE_LOAD      AS PRICE_LOAD
      ,RARD.VLDY_DAY_ADD      AS DAY_LOAD
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 1
             THEN NO_OF_TXN
        ELSE 0
        END)      AS VCHR_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 1
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS VCHR_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 1 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS VCHR_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 1 -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS VCHR_AMT_IN_BONS

      --,0      AS ECHNL_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('1707') /*1707: E-Channel   */ AND RARD.RECHRG_TYPE_CD IN ('7') /*7: E-Channel*/
             THEN NO_OF_TXN
        ELSE 0
        END)      AS ECHNL_CNT
      --,0      AS ECHNL_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('1707') /*1707: E-Channel   */ AND RARD.RECHRG_TYPE_CD IN ('7') /*7: E-Channel*/
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS ECHNL_AMT
      --,0      AS ECHNL_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('1707') /*1707: E-Channel*/ AND RARD.RECHRG_TYPE_CD IN ('7') /*7: E-Channel*/
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS ECHNL_AMT_IN_MAIN
      --,0      AS ECHNL_AMT_IN_BONS
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('1707') /*1707: E-Channel*/ AND RARD.RECHRG_TYPE_CD IN ('7') /*7: E-Channel*/
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS ECHNL_AMT_IN_BONS
      
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1702','3940')   /*Post Refill to Pre-Recurring*/
             THEN NO_OF_TXN
        ELSE 0
        END)      AS POP2PRP_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1702','3940')  /*Post Refill to Pre-Recurring*/
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS POP2PRP_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1702','3940')   -- Main account  /*Post Refill to Pre-Recurring*/
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS POP2PRP_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1702','3940')  -- Bonus account  /*Post Refill to Pre-Recurring*/
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS POP2PRP_AMT_IN_BONS

      --,0      AS AIR_BULK_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('3906') /*3906:  Airtime Bulk*/ AND RARD.RECHRG_TYPE_CD IN ('11') /*11:  Airtime Bulk*/
             THEN NO_OF_TXN
        ELSE 0
        END)      AS AIR_BULK_CNT
      --,0      AS AIR_BULK_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('3906') /*3906:  Airtime Bulk*/ AND RARD.RECHRG_TYPE_CD IN ('11') /*11:  Airtime Bulk*/
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS AIR_BULK_AMT
      --,0      AS AIR_BULK_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('3906') /*3906:  Airtime Bulk*/ AND RARD.RECHRG_TYPE_CD IN ('11') /*11:  Airtime Bulk*/
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS AIR_BULK_AMT_IN_MAIN
      --,0      AS AIR_BULK_AMT_IN_BONS
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE  IN  ('3906') /*3906:  Airtime Bulk*/ AND RARD.RECHRG_TYPE_CD IN ('11') /*11:  Airtime Bulk*/
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS AIR_BULK_AMT_IN_BONS

      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1708' AND RARD.RECHRG_TYPE_CD = '6'
             THEN NO_OF_TXN
        ELSE 0
        END)      AS CORP_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1708' AND RARD.RECHRG_TYPE_CD = '6'
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS CORP_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1708' AND RARD.RECHRG_TYPE_CD = '6'  -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS CORP_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1708' AND RARD.RECHRG_TYPE_CD = '6'  -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS CORP_AMT_IN_BONS
      
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 5
             THEN NO_OF_TXN
        ELSE 0
        END)      AS VCHR_OTH_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 5
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS VCHR_OTH_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 5 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS VCHR_OTH_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 5 -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS VCHR_OTH_AMT_IN_BONS
   
   ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 7
             THEN NO_OF_TXN
        ELSE 0
        END)      AS CASH_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 7
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS CASH_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 7 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS CASH_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 7 -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS CASH_AMT_IN_BONS
  
    ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 10
             THEN NO_OF_TXN
        ELSE 0
        END)      AS CASH_OTH_CNT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 10
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS CASH_OTH_AMT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 10 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS CASH_OTH_AMT_IN_MAIN
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 10  -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS CASH_OTH_AMT_IN_BONS
  
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 12
             THEN NO_OF_TXN
        ELSE 0
        END)      AS ECASH_CNT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 12
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS ECASH_AMT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 12 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS ECASH_AMT_IN_MAIN
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 12 -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS ECASH_AMT_IN_BONS
  
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 15
             THEN NO_OF_TXN
        ELSE 0
        END)      AS ECASH_OTH_CNT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 15
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS ECASH_OTH_AMT
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 15 -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS ECASH_OTH_AMT_IN_MAIN
       ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE IN ('1705', '1706') AND RARD.RECHRG_TYPE_CD IN ('3','4') AND RVT.RECHRG_VCHR_TYPE_CD = 15  -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS ECASH_OTH_AMT_IN_BONS
  
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1704' AND RARD.RECHRG_TYPE_CD = '2'
             THEN NO_OF_TXN
        ELSE 0
        END)      AS DTAC_ONLINE_CNT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1704' AND RARD.RECHRG_TYPE_CD = '2'
             THEN RARD.RECHRG_IN_MAIN_AMT
        ELSE 0
        END)      AS DTAC_ONLINE_AMT
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1704' AND RARD.RECHRG_TYPE_CD = '2'  -- Main account
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT
        ELSE 0
        END)      AS DTAC_ONLINE_AMT_IN_MAIN
      ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '1704' AND RARD.RECHRG_TYPE_CD = '2' -- Bonus account
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT
        ELSE 0
        END)      AS DTAC_ONLINE_AMT_IN_BONS
  -- [Start] Add new column by STV
  ,SUM(
     CASE WHEN RARD.USG_SRVC_TYPE = '3906'         --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '12'     -- 12 : Proserm Happy Online
    THEN NO_OF_TXN
  ELSE 0
  END ) AS PRSRM_ERFLL_CNT
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '3906'         --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '12'     -- 12 : Proserm Happy Online
    THEN RARD.RECHRG_IN_MAIN_AMT
  ELSE 0
  END ) AS PRSRM_ERFLL_AMT
  ,SUM(
     CASE WHEN RARD.USG_SRVC_TYPE = '3906'     --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '12' -- 12 : Proserm Happy Online
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT  -- Main account
        ELSE 0
   END ) AS PRSRM_ERFLL_AMT_IN_MAIN
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '3906'     --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '12' -- 12 : Proserm Happy Online
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT  -- Bonus account
        ELSE 0
   END ) PRSRM_ERFLL_AMT_IN_BONS 
   -- Adjust Proserm 
   /* TPM240500005 TMN Proserm Improvement*/
  ,SUM(
     CASE WHEN RARD.USG_SRVC_TYPE = '3906'         --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '14'     -- 14 : Adjust Proserm
    THEN NO_OF_TXN
  ELSE 0
  END ) AS ADJ_PRSRM_CNT
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '3906'         --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '14'     -- 14 : Adjust Proserm
    THEN RARD.RECHRG_IN_MAIN_AMT
  ELSE 0
  END ) AS ADJ_PRSRM_AMT
  ,SUM(
     CASE WHEN RARD.USG_SRVC_TYPE = '3906'     --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '14' -- 14 : Adjust Proserm
             THEN RARD.RECHRG_IN_MAIN_AMT + RARD.BONUS_IN_MAIN_AMT  -- Main account
        ELSE 0
   END ) AS ADJ_PRSRM_AMT_IN_MAIN
  ,SUM(
        CASE WHEN RARD.USG_SRVC_TYPE = '3906'     --  3906 : Adjustment 
            AND RARD.RECHRG_TYPE_CD = '14' -- 14 : Adjust Proserm
             THEN RARD.RECHRG_IN_BONUS_AMT + RARD.BONUS_IN_BONUS_AMT  -- Bonus account
        ELSE 0
   END ) ADJ_PRSRM_AMT_IN_BONS 
   , NULL AS EDW_ACCS_METH_ID
   ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID     
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID        
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID   
FROM ${DB_COMMON}.REFILL_A_RECHARGE_DAILY RARD
LEFT JOIN ${DB_AGG}.RECHRG_VCHR_TYPE  RVT
ON RARD.RECHRG_VCHR_TYPE_DESC  = RVT.RECHRG_VCHR_TYPE_DESC 
LEFT JOIN ${DB_AGG}.dim_co_type CO_TYPE
ON CO_TYPE.CO_TYPE_SRC_CD  = RARD.COMP_CD 
WHERE RARD.USG_SRVC_TYPE  IN ('1702','1704','1705','1706', '1708','1707','3906','3940')
 AND (COALESCE(RARD.RECHRG_TYPE_CD,'-1') IN ('-1','2','5','6','7','11','12','14') /* TPM240500005 TMN Proserm Improvement */
	OR (RARD.RECHRG_TYPE_CD IN ('3','4') AND COALESCE(RVT.RECHRG_VCHR_TYPE_CD,'-1') IN ('1','5','7','10','12','15') )
			      )
AND RARD.RECHRG_DT = '${DATE_DATE}'::DATE 
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,64,65