/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_PRP_REV_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_PRP_REV.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.DAIL_PRP_REV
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
#  2.0  	 Kosin Y.			   2022-11-15	   Add Data of Content-Partial Charge
#  3.0       Nattawut K.           2024-10-24      TPM240500005 TMN Proserm Improvement
#  4.0       Nattavee T.           2025-07-29      Phoenix Migration - Add DIM_CBS_ACCOUNT_TYPE_TMP
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.DAIL_PRP_REV
(
    MNTH_ID int,
    PRP_REV_DT date NOT NULL,
    SBSCRPN_CLASS_CD varchar(1),
    CO_TYPE_CD varchar(2),
    DEFND_VAL_ID varchar(100),
    RSRC_CD int,
    CAT_GRP varchar(20),
    CAT_TYPE varchar(100),
    NO_TXN int,
    AMT_EXCL_VAT numeric(18,4),
    AMT_INCL_VAT numeric(18,4),
    EDW_DEFND_VAL_ID int,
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
) SEGMENTED BY hash(PRP_REV_DT, SBSCRPN_CLASS_CD, DEFND_VAL_ID, CAT_GRP, CAT_TYPE) ALL NODES 
PARTITION BY (PRP_REV_DT) GROUP BY (CASE WHEN ("datediff"('month', PRP_REV_DT, ((now())::timestamptz(6))::date) >= 25) THEN (date_trunc('month', PRP_REV_DT))::date ELSE PRP_REV_DT END);

CREATE LOCAL TEMPORARY TABLE DIM_CBS_ACCOUNT_TYPE_TMP ON COMMIT PRESERVE ROWS AS 
	SELECT 
		BALANCE_TYPE_ID AS ACCOUNTTYPE,
		101 AS MEASUREID,
		FILE_DATE AS FILE_DATE
	FROM ${DB_ODS}.DIM_PHX_CBS_CM_BALANCE_TYPE CM
	WHERE CM.EFFECTIVE_TIME + INTERVAL '7 hours' <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP)
	AND  CM.EXPIRATION_TIME + INTERVAL '7 hours' >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP)
	AND CM.FILE_DATE = '${DATE_DATE}'
;
  
--STEP 2 INSERT DATA TO TEMPORARY TABLE--
   
 CREATE LOCAL TEMPORARY TABLE T_DAIL_PRP_REV ON COMMIT PRESERVE ROWS	 
AS
(
----------------------------------------------------------------------------------------------------
----------------------    (Free - Bonus Refill)  --------------------------------------------
----------------------------------------------------------------------------------------------------
SELECT
	 ADJ_BONS.MNTH_ID
	,ADJ_BONS.PRP_REV_DT
	,ADJ_BONS.SBSCRPN_CLASS_CD
	,ADJ_BONS.CO_TYPE_CD
	,ADJ_BONS.DEFND_VAL_ID
	,ADJ_BONS.RSRC_CD
	,ADJ_BONS.CAT_GRP
	,ADJ_BONS.CAT_TYPE
	,ADJ_BONS.NO_TXN
	,CASE WHEN ADJ_BONS.DEFND_VAL_ID IN ('2502','2503','2504','2505') THEN ADJ_BONS.AMT_INCL_VAT ELSE ADJ_BONS.AMT_INCL_VAT * 100.00 / 107.00  END  AS AMT_EXCL_VAT
	,ADJ_BONS.AMT_INCL_VAT
FROM(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD   AS CO_TYPE_CD
,      DRTA.DEFND_VAL_ID AS DEFND_VAL_ID
,      CAST(DRTA.RSRC_CD  AS SMALLINT)          AS RSRC_CD
,      CAST ( 'FREE' AS VARCHAR(100))                     AS CAT_GRP
,      CAST ( 'Bonus Refill' AS VARCHAR(100))            AS CAT_TYPE
,      CAST ( ZEROIFNULL(SUM(DRTA.NO_OF_TRANS)) AS INTEGER) AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT) + ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
AND (DRTA.TXN_ACTY_RSN_CD IN (6,7,8,9,814, 826, 827, 828, 829) 
OR USG_SRVC_PROD_ID = '3911' /*Adjustment - Bonus*/  )
GROUP BY 1,2,3,4,5,6,7,8
) ADJ_BONS
)
SEGMENTED BY hash(PRP_REV_DT, SBSCRPN_CLASS_CD, CO_TYPE_CD, DEFND_VAL_ID, RSRC_CD, CAT_GRP, CAT_TYPE) ALL NODES;

----------------------------------------------------------------------------------------------------
-------------------  (Free -Extra From Recharge) ------------------------------------
----------------------------------------------------------------------------------------------------

INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)    AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Extra From Recharge'                                         AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT) + ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT) + ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA

WHERE 
  ( DRTA.USG_SRVC_PROD_ID = 1704 /*1704: Happy Online (E-Refill)*/
OR
DRTA.RECHRG_VCHR_TYPE_CD IS NOT NULL /*Voucher*/
OR
DRTA.RECHRG_TYPE_CD IN (5,6,7,11,12) /*5: Postpaid refill to Prepaid, 6: Corporate Cafe, 7:E-Channel, 11:AirtimeBulk, 12:Proserm Happy Online */
OR
DRTA.TXN_ACTY_RSN_CD = 5 /*Happy bank -Birthday bonus*/ )
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);
----------------------------------------------------------------------------------------------------
--------------------------- (Free -First Activation) ---------------------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS 	DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'First Activation'                                            AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT) + ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT) + ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.TXN_ACTY_RSN_CD IN (3,4)
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
-------------- (Free - Lucky Draw from Voucher Card) ---------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Lucky Draw from Voucher Card'                                AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.RECHRG_VCHR_TYPE_CD IN (2,8,14)
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8 
);

----------------------------------------------------------------------------------------------------
------------------------- (Free - Voucher Card Test) ----------------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Voucher Card Test'                                           AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.RECHRG_VCHR_TYPE_CD IN (3,9,13)
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
) ;

----------------------------------------------------------------------------------------------------
------------------------- (Free - Other Voucher Card) ---------------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                                      AS CAT_GRP
,      'Other Voucher Card'                                          AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_MAIN_MAIN_AMNT)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_RSRC_IMPT_MAIN_MAIN_AMNT))  AS DECIMAL(18,4))  AS AMT_INCL_VAT
--------------------------------------------------
FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.RECHRG_VCHR_TYPE_CD IN (5,10,15)
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
----------------------- (Free - Unknown Voucher Card) -----------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Unknown Voucher Card'                                        AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.RECHRG_VCHR_TYPE_CD IN (6,11,16,17)
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8 
);

----------------------------------------------------------------------------------------------------
-------------------- (Free - Positive Problem (Free Airtime)) ---------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Positive Problem (Free Airtime)'                             AS CAT_TYPE
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,      SUM(ZEROIFNULL(DRAT.MAIN_POCK_AMNT) + ZEROIFNULL(DRAT.BONUS_POCK_AMNT)) * 100.00 / 107.00 AS AMT_EXCL_VAT
,      SUM(ZEROIFNULL(DRAT.MAIN_POCK_AMNT) + ZEROIFNULL(DRAT.BONUS_POCK_AMNT))             AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT
WHERE  DRAT.POS_NEG_BALC = 'POSITIVE'
AND    DRAT.ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
AND    DRAT.REVN_FLAG = 'N'
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
------------------ (Free - Negative Problem (Free Airtime)) ---------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'FREE'                                                        AS CAT_GRP
,      'Negative Problem (Free Airtime)'                             AS CAT_TYPE
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,      SUM(ZEROIFNULL(DRAT.MAIN_POCK_AMNT) + ZEROIFNULL(DRAT.BONUS_POCK_AMNT)) * 100.00 / 107.00 AS AMT_EXCL_VAT
,      SUM(ZEROIFNULL(DRAT.MAIN_POCK_AMNT) + ZEROIFNULL(DRAT.BONUS_POCK_AMNT))             AS AMT_INCL_VAT
--------------------------------------------------
FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT
WHERE  DRAT.POS_NEG_BALC = 'NEGATIVE'
AND    DRAT.ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
AND    DRAT.REVN_FLAG = 'N'
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
--------------------------- (Charge - Adjustment Transaction) ---------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'CHARGE'                                                      AS CAT_GRP
,      CASE WHEN DRAT.ADJUST_TYPE IN ('CHNG_PROM_CBS', 'BUFF_DDUC_CBS')   THEN 'Change Promotion Fee'
            WHEN DRAT.ADJUST_TYPE = 'MNTH_FEE_DDUC_CBS'               THEN 'Subscription Others Package Fee'
            WHEN DRAT.ADJUST_TYPE = 'JAID_JAKW_CBS'                   THEN 'Jaidee Jaekwan Fee'
            WHEN DRAT.ADJUST_TYPE = 'ADJ_BALC_TRAN_CBS'               THEN 'Jaidee Haiown Fee'
            WHEN DRAT.ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS') THEN 'Jaidee Haiyuem Fee' END AS CAT_TYPE
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,      SUM(CASE WHEN ADJUST_TYPE IN ('CHNG_PROM_CBS', 'BUFF_DDUC_CBS')
                THEN ZEROIFNULL(PRP_ADJ_AMT) * 100.00 / 107.00
           WHEN ADJUST_TYPE = 'MNTH_FEE_DDUC_CBS'
                 THEN ZEROIFNULL(PRP_ADJ_AMT) * 100.00 / 107.00
           WHEN ADJUST_TYPE = 'JAID_JAKW_CBS'
                 THEN ZEROIFNULL(PRP_ADJ_AMT) * 100.00 / 107.00
           WHEN ADJUST_TYPE = 'ADJ_BALC_TRAN_CBS'
                 THEN ZEROIFNULL(PRP_FEE_AMNT) * 100.00 / 107.00 
           WHEN ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
                THEN ZEROIFNULL(PRP_FEE_AMNT) * 100.00 / 107.00
END ) AS AMT_EXCL_VAT
,    SUM(CASE WHEN ADJUST_TYPE IN ('CHNG_PROM_CBS', 'BUFF_DDUC_CBS')
                THEN ZEROIFNULL(PRP_ADJ_AMT)
           WHEN ADJUST_TYPE = 'MNTH_FEE_DDUC_CBS'
                 THEN ZEROIFNULL(PRP_ADJ_AMT) 
           WHEN ADJUST_TYPE = 'JAID_JAKW_CBS'
                 THEN ZEROIFNULL(PRP_ADJ_AMT) 
           WHEN ADJUST_TYPE = 'ADJ_BALC_TRAN_CBS'
                 THEN ZEROIFNULL(PRP_FEE_AMNT) 
           WHEN ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
                THEN ZEROIFNULL(PRP_FEE_AMNT)
END )  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT
WHERE  DRAT.ADJUST_TYPE IN ('CHNG_PROM_CBS', 'BUFF_DDUC_CBS', 'MNTH_FEE_DDUC_CBS', 'JAID_JAKW_CBS' , 'ADJ_BALC_TRAN_CBS', 'SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
-------------- (Balance - Balance Before in Main and Bonus) ----------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRSB.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRSB.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRSB.DEFND_VAL_ID			AS 		 DEFND_VAL_ID
,      DRSB.RSRC_CD                                                  AS RSRC_CD
,      'BALANCE'                                                     AS CAT_GRP
,      CASE WHEN DRSB.DEFND_VAL_ID  = '2000'        THEN 'Balance B/F Main'
            WHEN DRSB.DEFND_VAL_ID  = '2200'        THEN 'Balance B/F Loan'
             WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B'  THEN 'Balance B/F Bonus' END AS CAT_TYPE --Add 2502,2503 
,      ZEROIFNULL(SUM(DRSB.NO_TXN))                                  AS NO_TXN
,     (ZEROIFNULL(SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN (  '2000' , '2200') THEN ZEROIFNULL(DRSB.BAL_SUMR_MAIN)
                WHEN (MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' AND DRSB.DEFND_VAL_ID  NOT IN ('2502', '2503', '2504', '2505')) /*Happy for free*/ THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END) * 100.00 / 107.00))
      + ZEROIFNULL(SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN ('2502', '2503', '2504', '2505')  THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END)) AS AMT_EXCL_VAT                
              
,      SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN (  '2000' , '2200')        THEN ZEROIFNULL(DRSB.BAL_SUMR_MAIN)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B'  THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END) AS AMT_INCL_VAT  --Add 2502,2503 

FROM   ${DB_AGG}.DAIL_RFLL_STAT_BALC DRSB
   
LEFT JOIN ${DB_AGG}.MAPP_POCKET MAPP_POC
ON DRSB.DEFND_VAL_ID = MAPP_POC.DEFND_VAL_ID

WHERE  DRSB.SBSCRPN_STAT_TYPE_CD IN ('2', '3', '4', '5')
AND    DRSB.PRP_BAL_DT = CAST('${DATE_DATE}' AS DATE) - INTERVAL '1' DAY
AND ( DRSB.DEFND_VAL_ID IN (  '2000' , '2200')
OR MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' )
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
-------------- (Balance - Balance Current in Main and Bonus) ----------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRSB.PRP_BAL_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST(DRSB.PRP_BAL_DT AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRSB.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRSB.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRSB.DEFND_VAL_ID			AS 		 DEFND_VAL_ID
,      DRSB.RSRC_CD                                                  AS RSRC_CD
,      'BALANCE'                                                     AS CAT_GRP
,      CASE WHEN DRSB.DEFND_VAL_ID = '2000'        THEN 'Balance C/F Main'
            WHEN DRSB.DEFND_VAL_ID = '2200'        THEN 'Balance C/F Loan'
            WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B'   THEN 'Balance C/F Bonus' END AS CAT_TYPE  --add '2502', '2503'
,      ZEROIFNULL(SUM(DRSB.NO_TXN))                                  AS NO_TXN
  
,     (ZEROIFNULL(SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN ( '2000' , '2200')  THEN ZEROIFNULL(DRSB.BAL_SUMR_MAIN)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' AND DRSB.DEFND_VAL_ID  NOT IN ('2502', '2503', '2504', '2505') /*Happy for free*/  THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END) * 100.00 / 107.00))
      + ZEROIFNULL(SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN ('2502', '2503', '2504', '2505') THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END)) AS AMT_EXCL_VAT      
                       
,      SUM(CASE WHEN DRSB.DEFND_VAL_ID  IN ( '2000' , '2200')        THEN ZEROIFNULL(DRSB.BAL_SUMR_MAIN)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B'   THEN ZEROIFNULL(DRSB.BAL_SUMR_BONS) END) AS AMT_INCL_VAT  --Add '2502', '2503'

FROM   ${DB_AGG}.DAIL_RFLL_STAT_BALC DRSB
   
LEFT JOIN ${DB_AGG}.MAPP_POCKET MAPP_POC
ON DRSB.DEFND_VAL_ID = MAPP_POC.DEFND_VAL_ID
   
WHERE  DRSB.SBSCRPN_STAT_TYPE_CD IN ('2', '3', '4', '5')
AND    DRSB.PRP_BAL_DT = CAST('${DATE_DATE}' AS DATE)
AND ( DRSB.DEFND_VAL_ID IN (  '2000' , '2200')
OR MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' )
GROUP BY 1,2,3,4,5,6,7,8
);

----------------------------------------------------------------------------------------------------
---------------------------------- (Balance - Expire) --------------------------------------
----------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID			AS 		 DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'BALANCE'                                                     AS CAT_GRP
,      CASE
            WHEN DRAT.DEFND_VAL_ID  = '2000'       THEN 'Expire Main' -- Add 2200 : 2015-10-01 By Kosin Y.
	    WHEN DRAT.DEFND_VAL_ID  = '2200'       THEN 'Expire Loan' -- Add 2200 : 2015-10-14 By Maytavee J.
            WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN 'Expire Bonus' END AS CAT_TYPE --Add '2502', '2503'
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,			(ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN ('2000', '2200')        THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' AND DRAT.DEFND_VAL_ID  NOT IN ('2502', '2503', '2504', '2505') /*Happy for free*/  THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END) * 100.00 / 107.00))
			+ ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN ('2502', '2503', '2504', '2505') THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END)) AS AMT_EXCL_VAT       
			         
,      SUM(CASE WHEN DRAT.DEFND_VAL_ID IN ('2000', '2200')       THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END) AS AMT_INCL_VAT --Add '2502', '2503'

FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT

LEFT JOIN ${DB_AGG}.MAPP_POCKET MAPP_POC
ON DRAT.DEFND_VAL_ID = MAPP_POC.DEFND_VAL_ID

WHERE  DRAT.ADJUST_TYPE = 'BAL_LOST_FROM_SUBR_CBS'
AND ( DRAT.DEFND_VAL_ID IN ('2000', '2200')
OR MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' )
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8
);

--------------------------------------------------------------------------------------------------------
-- DTAC - Expire Main Transfer to DTN, Expire Bonus Transfer to DTN
--------------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                             AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID			AS 		 DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'BALANCE'                                                     AS CAT_GRP
,      CASE WHEN  DRAT.DEFND_VAL_ID = '2000'       THEN 'Balance B/F Main (Migrate)'
            WHEN  DRAT.DEFND_VAL_ID = '2200'       THEN 'Balance B/F Loan (Migrate)'
            WHEN  MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN 'Balance B/F Bonus (Migrate)' END AS CAT_TYPE --Add '2502', '2503'
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,		(ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN (  '2000' , '2200')         THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' AND DRAT.DEFND_VAL_ID  NOT IN ('2502', '2503', '2504', '2505') /*Happy for free*/  THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END) * 100.00 / 107.00))
			+ ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN ('2502', '2503', '2504', '2505')   THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END)) AS AMT_EXCL_VAT     
                
,      SUM(CASE WHEN DRAT.DEFND_VAL_ID IN (  '2000' , '2200')        THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT) 
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END)  AS AMT_INCL_VAT --Add '2502', '2503'

                FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT
   
LEFT JOIN ${DB_AGG}.MAPP_POCKET MAPP_POC
ON DRAT.DEFND_VAL_ID = MAPP_POC.DEFND_VAL_ID

WHERE  DRAT.ADJUST_TYPE =  'EXPRE_MAIN_BONUS_MIGT_CBS'
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
AND ( DRAT.DEFND_VAL_ID IN (  '2000' , '2200')
OR MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' )
GROUP BY 1,2,3,4,5,6,7,8
);

---------------------------------------------------------------------------------------------------------------
-- DTN  - Balance - Expire bf Main (Migrate)   ,  Balance B/F Bonus (Migrate)
---------------------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR(DRAT.PRP_ADJ_DT, 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      DRAT.PRP_ADJ_DT                                               AS PRP_REV_DT
,      COALESCE(DRAT.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRAT.CO_TYPE_CD                                             AS CO_TYPE_CD
,	   DRAT.DEFND_VAL_ID			AS 		 DEFND_VAL_ID
,      DRAT.RSRC_CD                                                  AS RSRC_CD
,      'BALANCE'                                                     AS CAT_GRP
,      CASE WHEN  DRAT.DEFND_VAL_ID = '2000'       THEN 'Balance B/F Main (Migrate)'
            WHEN  DRAT.DEFND_VAL_ID = '2200'       THEN 'Balance B/F Loan (Migrate)'
            WHEN  MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN 'Balance B/F Bonus (Migrate)' END AS CAT_TYPE --Add '2502', '2503'
,      ZEROIFNULL(SUM(DRAT.NO_ADJ_TRAN))                             AS NO_TXN
,		(ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN (  '2000' , '2200')         THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT)
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' AND DRAT.DEFND_VAL_ID  NOT IN ('2502', '2503', '2504', '2505') /*Happy for free*/  THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END) * 100.00 / 107.00))
			+ ZEROIFNULL(SUM(CASE WHEN DRAT.DEFND_VAL_ID  IN ('2502', '2503', '2504', '2505')   THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END)) AS AMT_EXCL_VAT     
                
,      SUM(CASE WHEN DRAT.DEFND_VAL_ID IN (  '2000' , '2200')        THEN ZEROIFNULL(DRAT.MAIN_POCK_AMNT) 
                WHEN MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' THEN ZEROIFNULL(DRAT.BONUS_POCK_AMNT) END)  AS AMT_INCL_VAT --Add '2502', '2503'

FROM   ${DB_AGG}.DAIL_RFLL_ADJ_TRAN DRAT
   
LEFT JOIN ${DB_AGG}.MAPP_POCKET MAPP_POC
ON DRAT.DEFND_VAL_ID = MAPP_POC.DEFND_VAL_ID

WHERE  DRAT.ADJUST_TYPE =  'EXPRE_MAIN_BONUS_MIGT_CBS'
AND    DRAT.PRP_ADJ_DT = CAST('${DATE_DATE}' AS DATE)
AND ( DRAT.DEFND_VAL_ID IN (  '2000' , '2200')
OR MAPP_POC.DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' )
GROUP BY 1,2,3,4,5,6,7,8
);

---------------------------------------------------------------------------------------------------------------
-- Subscription Fee by Detail Q106030 Bundle and Non-Bundle Revenue
---------------------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT 
	CAST(TO_CHAR(ACT.DAY_ID, 'YYYYMM') AS INTEGER) AS MNTH_ID
	,ACT.DAY_ID AS PRP_REV_DT 
	,CASE
        WHEN
            SN.SBSCRPN_CLASS_CD IS NULL
        THEN
            'N'
        ELSE  
            SN.SBSCRPN_CLASS_CD
     END                    AS SBSCRPN_CLASS_CD
	,ACT.COMP_CD AS CO_TYPE_CD
	,POCKT_CD AS DEFND_VAL_ID 
	,NULL AS RSRC_CD
	,'CHARGE_DETL' AS CAT_GRP
	,CASE WHEN MP.SERV_TYPE = 'Main Offer (Prepaid)' THEN
		CASE 
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N') = 'Y' THEN 'Main Offer (Prepaid) - Bundle'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'Voice' THEN 'Main Offer (Prepaid) - Non-Bundle-Voice'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'Data' THEN 'Main Offer (Prepaid) - Non-Bundle-Data'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'MMS' THEN 'Main Offer (Prepaid) - Non-Bundle-MMS'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'SMS' THEN 'Main Offer (Prepaid) - Non-Bundle-SMS'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') NOT IN ('Voice', 'Data', 'MMS', 'SMS')  THEN 'Main Offer (Prepaid) - Non-Bundle-Others'
		ELSE 'Main Offer (Prepaid) - Unknown'
		END 
		ELSE  MP.SERV_TYPE
    	END AS  CAT_TYPE 
	,SUM(ACT.NO_OF_TXN) AS NO_TXN
	,SUM(ACT.CHRG_AMT * 100.00 / 107.00) AS AMT_EXCL_VAT 
	,SUM(ACT.CHRG_AMT) AS AMT_INCL_VAT 

FROM ${DB_COMMON}.FINANCE_A_CHARGE_POCKET_DAILY AS ACT

LEFT JOIN
     ${DB_COMMON}.sub_d_key_map_daily SN    
ON 
    ACT.SBSCRPN_ID = SN.SBSCRPN_ID
      AND SN.DAY_ID =  DATE '${DATE_DATE}'

LEFT JOIN DIM_CBS_ACCOUNT_TYPE_TMP AS DCAT
      ON ACT.POCKT_CD = DCAT.ACCOUNTTYPE
   
LEFT JOIN ${DB_AGG}.MAPP_PACK AS MP
	ON ACT.OFFRNG_ID = MP.OFFER_ID
LEFT JOIN ${DB_AGG}.DIM_OFFER AS DIM_O
    ON ACT.OFFRNG_ID = DIM_O.OFFER_ID
  
WHERE ACT.DAY_ID = DATE '${DATE_DATE}'
AND ACT.CHRG_TYPE_DESC <> 'Change Main Package'  
AND ACT.SUBR_TYPE = 'Prepaid'
AND ( DCAT.MEASUREID = 101  OR POCKT_CD = 0)
AND ACT.FEE_TYPE IN ('Consume', 'Tax') 
    
GROUP BY 1,2,3,4,5,6,7,8
);

INSERT INTO T_DAIL_PRP_REV
(
SELECT 
	CAST(TO_CHAR(ACT.DAY_ID, 'YYYYMM') AS INTEGER) AS MNTH_ID
	,ACT.DAY_ID AS PRP_REV_DT 
	,CASE
        WHEN
            SN.SBSCRPN_CLASS_CD IS NULL
        THEN
            'N'
        ELSE  
            SN.SBSCRPN_CLASS_CD
     END                    AS SBSCRPN_CLASS_CD
	,ACT.COMP_CD AS CO_TYPE_CD
	,POCKT_CD AS DEFND_VAL_ID 
	,NULL AS RSRC_CD
	,'CHARGE_DETL' AS CAT_GRP
	,CASE WHEN MP.SERV_TYPE = 'Main Offer (Prepaid)' THEN
		CASE 
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N') = 'Y' THEN 'Main Offer (Prepaid) - Bundle'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'Voice' THEN 'Main Offer (Prepaid) - Non-Bundle-Voice'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'Data' THEN 'Main Offer (Prepaid) - Non-Bundle-Data'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'MMS' THEN 'Main Offer (Prepaid) - Non-Bundle-MMS'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') = 'SMS' THEN 'Main Offer (Prepaid) - Non-Bundle-SMS'
			WHEN COALESCE(DIM_O.PKG_SRVC_BNDL_FLG, 'N')  = 'N' AND COALESCE(DIM_O.SRVC_TYPE, 'NA') NOT IN ('Voice', 'Data', 'MMS', 'SMS')  THEN 'Main Offer (Prepaid) - Non-Bundle-Others'
		ELSE 'Main Offer (Prepaid) - Unknown'
		END 
		ELSE  MP.SERV_TYPE
    	END AS  CAT_TYPE 
	,SUM(ACT.NO_OF_TXN) AS NO_TXN
	,SUM(ACT.RETURN_AMT * 100.00 / 107.00) AS AMT_EXCL_VAT 
	,SUM(ACT.RETURN_AMT) AS AMT_INCL_VAT 

FROM ${DB_COMMON}.FINANCE_A_RETURN_POCKET_DAILY AS ACT

LEFT JOIN
     ${DB_COMMON}.sub_d_key_map_daily SN    
ON 
    ACT.SBSCRPN_ID = SN.SBSCRPN_ID
    AND SN.DAY_ID =  DATE '${DATE_DATE}'

LEFT JOIN DIM_CBS_ACCOUNT_TYPE_TMP AS DCAT
      ON ACT.POCKT_CD = DCAT.ACCOUNTTYPE

LEFT JOIN ${DB_AGG}.MAPP_PACK AS MP
	ON ACT.OFFRNG_ID = MP.OFFER_ID
LEFT JOIN ${DB_AGG}.DIM_OFFER AS DIM_O
    ON ACT.OFFRNG_ID = DIM_O.OFFER_ID
  
WHERE ACT.DAY_ID = DATE '${DATE_DATE}'
AND ACT.USG_SRVC_TYPE_CD = '1601'
AND ACT.SUBR_TYPE = 'Prepaid'
AND ( DCAT.MEASUREID = 101  OR POCKT_CD = 0)

    
GROUP BY 1,2,3,4,5,6,7,8 );


---------------------------------------------------------------------------------------------------------------
-- Content-Partial Charge
---------------------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT  
	CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INTEGER) AS MNTH_ID
	,A.DAY_ID AS PRP_REV_DT  
	,COALESCE(A.SUBR_CLASSF_CD ,'N') AS SBSCRPN_CLASS_CD 
	,A.COMP_CD AS CO_TYPE_CD
	,A.POCKT_CD AS DEFND_VAL_ID
	,CAST(NULL AS INT) AS RSRC_CD  
	,'CONTENT_PARTIAL' AS CAT_GRP
	,'CPA Charge Back' AS CAT_TYPE
	,SUM(A.NO_OF_TXN) AS NO_TXN
	,SUM(A.RETURN_AMT * 100.00 / 107.00) AS AMT_EXCL_VAT 
	,SUM(A.RETURN_AMT) AS AMT_INCL_VAT 
FROM ${DB_COMMON}.FINANCE_A_RETURN_POCKET_DAILY AS A
LEFT JOIN ${DB_BASE}.DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST AS B 
	ON SPLIT_PART(A.SRVC_PROD_CD, '_', 2) = B.TARIFF_CODE_FOR_TRX_USAGE_FEE
	AND DATE '${DATE_DATE}' BETWEEN CAST(B.SUBSCRIBE_START_TIME AS DATE) AND CAST(B.SUBSCRIBE_END_TIME AS DATE) 
	AND DATE '${DATE_DATE}' BETWEEN CAST(B.RCRD_STRT_DT AS DATE) AND CAST(B.RCRD_END_DT AS DATE)
WHERE A.DAY_ID = DATE '${DATE_DATE}' 
AND A.RETURN_TYPE_DESC = 'Content'
AND B.TARIFF_CODE_FOR_TRX_USAGE_FEE IS NULL 
GROUP BY 1,2,3,4,5,6,7,8
);

---------------------------------------------------------------------------------------------------------------
-- Adjust Proserm /* TPM240500005 TMN Proserm Improvement */
---------------------------------------------------------------------------------------------------------------
INSERT INTO T_DAIL_PRP_REV
(
SELECT CAST(TO_CHAR( DATE  '${DATE_DATE}', 'YYYYMM') AS INTEGER)           AS MNTH_ID
,      CAST( '${DATE_DATE}' AS DATE)                                 AS PRP_REV_DT
,      COALESCE(DRTA.SBSCRPN_CLASS_CD, 'N')                          AS SBSCRPN_CLASS_CD
,      DRTA.CO_TYPE_CD                                               AS CO_TYPE_CD
,	   DRTA.DEFND_VAL_ID	AS DEFND_VAL_ID
,      DRTA.RSRC_CD                                                  AS RSRC_CD
,      'Proserm'                                                        AS CAT_GRP
,      'Adjust Proserm'                                AS CAT_TYPE
,      ZEROIFNULL(SUM(DRTA.NO_OF_TRANS))                             AS NO_TXN
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD)) * 100.00 / 107.00  AS DECIMAL(18,4))  AS AMT_EXCL_VAT
,      CAST( SUM( ZEROIFNULL(DRTA.TTL_PRICE_LOAD))  AS DECIMAL(18,4))  AS AMT_INCL_VAT

FROM   ${DB_AGG}.DAIL_RFLL_TRAN_AMNT DRTA
WHERE  DRTA.RECHRG_VCHR_TYPE_CD = 18
AND    DRTA.CRTD_DT = CAST('${DATE_DATE}' AS DATE)
GROUP BY 1,2,3,4,5,6,7,8 
);

-- DELETE DATA BEFORE INSERT --
----------------------------------

SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_PRP_REV', '${DATE_DATE}'::DATE,  '${DATE_DATE}'::DATE,'true');

--STEP 3 INSERT DATA TO TARGET TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 (
	 MNTH_ID 
	 ,PRP_REV_DT
	 ,SBSCRPN_CLASS_CD
 	 ,CO_TYPE_CD
 	 ,DEFND_VAL_ID
	 ,RSRC_CD
	 ,CAT_GRP
	 ,CAT_TYPE
	 ,NO_TXN
	 ,AMT_EXCL_VAT
	 ,AMT_INCL_VAT
	 ,BUSINESS_DATE
     ,REC_START_DT
     ,REC_END_DT
     ,REC_DELETED_FLAG
     ,CTL_ID
     ,INS_PROC_NAME
     ,INS_TXF_BATCHID
     ,UPD_PROC_NAME
     ,UPD_TXF_BATCHID)
SELECT
	 MAX(MNTH_ID) AS MNTH_ID
	 ,PRP_REV_DT
	 ,SBSCRPN_CLASS_CD
 	 ,CO_TYPE_CD
 	 ,DEFND_VAL_ID
	 ,RSRC_CD
	 ,CAT_GRP
	 ,CAT_TYPE
	 ,SUM(NO_TXN) AS NO_TXN
	 ,SUM(AMT_EXCL_VAT) AS AMT_EXCL_VAT
	 ,SUM(AMT_INCL_VAT) AS AMT_INCL_VAT
     ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
	 ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   
     ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	 ,0 AS REC_DELETED_FLAG
	 ,0 AS CTL_ID
	 ,NULL AS INS_PROC_NAME
	 ,NULL AS INS_TXF_BATCHID
	 ,NULL AS UPD_PROC_NAME
	 ,NULL AS UPD_TXF_BATCHID                             
FROM T_DAIL_PRP_REV
GROUP BY PRP_REV_DT
	 ,SBSCRPN_CLASS_CD
 	 ,CO_TYPE_CD
 	 ,DEFND_VAL_ID
	 ,RSRC_CD
	 ,CAT_GRP
	 ,CAT_TYPE;
