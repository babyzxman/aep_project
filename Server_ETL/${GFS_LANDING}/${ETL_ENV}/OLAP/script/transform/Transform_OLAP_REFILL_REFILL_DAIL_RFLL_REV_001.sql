 /*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_REV_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_REV.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.DAIL_RFLL_REV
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
#  2.0       Nattawut K.           2024-10-24      TPM240500005 TMN Proserm Improvement
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.DAIL_RFLL_REV
(
    PRP_RFLL_DT date NOT NULL,
    BAL_BF_MAIN numeric(18,4),
    BAL_BF_BONS numeric(18,4),
    PRE_LOAD numeric(18,4),
    PROMO_AFT_PRE_LOAD numeric(18,4),
    DTAC_ECHNL_SALE numeric(18,4),
    DTAC_ECHNL_EXTRA_MAIN numeric(18,4),
    DTAC_ECHNL_EXTRA_BONS numeric(18,4),
    EXCHG_D_TO_M_EXC_FEE numeric(18,4),
    NOKIA_ERFLL_SALE numeric(18,4),
    NOKIA_ERFLL_EXTRA_MAIN numeric(18,4),
    NOKIA_ERFLL_EXTRA_BONUS numeric(18,4),
    LCKY_DRAW numeric(18,4),
    BONS_RFLL_MAIN numeric(18,4),
    BONS_RFLL_BONS numeric(18,4),
    PROB_POSTVE numeric(18,4),
    VCHR_SALE numeric(18,4),
    VCHR_EXTRA_MAIN numeric(18,4),
    VCHR_EXTRA_BONS numeric(18,4),
    CASH_CARD_SALE numeric(18,4),
    CASH_CARD_EXTRA_MAIN numeric(18,4),
    CASH_CARD_EXTRA_BONS numeric(18,4),
    ECASH_CARD_SALE numeric(18,4),
    ECASH_CARD_EXTRA_MAIN numeric(18,4),
    ECASH_CARD_EXTRA_BONS numeric(18,4),
    PRTNR_EVCHR_SALE numeric(18,4),
    PRTNR_EVCHR_EXTRA_MAIN numeric(18,4),
    PRTNR_EVCHR_EXTRA_BONS numeric(18,4),
    POST_TO_PRE_SALE numeric(18,4),
    POST_TO_PRE_EXTRA numeric(18,4),
    CORP_RFLL numeric(18,4),
    CORP_EXTRA numeric(18,4),
    OTHR_CHNL_SALE numeric(18,4),
    OTHR_CHNL_EXTRA numeric(18,4),
    SOS_BORROW numeric(18,4),
    HP_SAVNG_MAIN numeric(18,4),
    HP_SAVNG_BONS numeric(18,4),
    RECUR_BONS numeric(18,4),
    LCKY_DRAW_FROM_VCHR numeric(18,4),
    CASH_CARD_LCKY_DRAW numeric(18,4),
    ECASH_CARD_LCKY_DRAW numeric(18,4),
    VCHR_TEST numeric(18,4),
    CASH_CARD_TEST numeric(18,4),
    ECASH_CARD_TEST numeric(18,4),
    VAS_POCK numeric(18,4),
    OTHR_VCHR numeric(18,4),
    CASH_CARD_OTHR numeric(18,4),
    ECASH_CARD_OTHR numeric(18,4),
    BUFF numeric(18,4),
    UNKN_VCHR numeric(18,4),
    CASH_CARD_UNKN numeric(18,4),
    ECASH_CARD_UNKN numeric(18,4),
    UNKN_NOKIA_ERFLL numeric(18,4),
    CHNG_PROM_FEE numeric(18,4),
    PROB_NEGTVE numeric(18,4),
    DDUC_BACK_SOS_INC_FEE numeric(18,4),
    BAL_TRAN_FEE numeric(18,4),
    JAID_JAKW_INC_FEE numeric(18,4),
    VAS_PACK numeric(18,4),
    MNTH_FEE numeric(18,4),
    EXPRE numeric(18,4),
    BAL_CF_MAIN numeric(18,4),
    BAL_CF_BONS numeric(18,4),
    AIRTM_USG numeric(18,4),
    JAID_JAKW_EXC_FEE numeric(18,4),
    EXCHG_D_TO_M_FEE numeric(18,4),
    EXCHG_D_TO_M_INC_FEE numeric(18,4),
    FEE_FROM_DDUC_BACK_SOS numeric(18,4),
    TTL_GROSS_REV numeric(18,4),
    NET_REV_BEF_DDUC_REV_SHRNG numeric(18,4),
    PROB_MAIN_POSITIVE_REV numeric(18,4),
    PROB_BONUS_POSITIVE_REV numeric(18,4),
    PROB_MAIN_POSITIVE_ARTM numeric(18,4),
    PROB_BONUS_POSITIVE_ARTM numeric(18,4),
    PROB_MAIN_NEGATIVE_REV numeric(18,4),
    PROB_BONUS_NEGATIVE_REV numeric(18,4),
    PROB_MAIN_NEGATIVE_ARTM numeric(18,4),
    PROB_BONUS_NEGATIVE_ARTM numeric(18,4),
    PRE_LOAD_MAIN numeric(18,4),
    PRE_LOAD_BONUS numeric(18,4),
    EXPRE_MAIN numeric(18,4),
    EXPRE_BONUS numeric(18,4),
    HP_SALE numeric(18,4),
    HP_EXTRA_MAIN numeric(18,4),
    HP_EXTRA_BONUS numeric(18,4),
    UNKN_HP numeric(18,4),
    CO_TYPE_CD varchar(2),
    EXPRE_MAIN_MIGT numeric(18,4),
    EXPRE_BONUS_MIGT numeric(18,4),
    EXC_VAT_CARR_BILLG numeric(18,4),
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
)SEGMENTED BY hash(PRP_RFLL_DT) ALL NODES 
PARTITION BY (PRP_RFLL_DT) GROUP BY (CASE WHEN ("datediff"('month', PRP_RFLL_DT, ((now())::timestamptz(6))::date) >= 25) THEN (date_trunc('month', PRP_RFLL_DT))::date ELSE PRP_RFLL_DT END);


-- Step 1 : Balance amount--

 CREATE LOCAL TEMPORARY TABLE T_BALANCE_AMNT ON COMMIT PRESERVE ROWS	 
AS
(
 SELECT  CAST('${DATE_DATE}' AS DATE) AS PRP_RFLL_DT
           ,CO_TYPE_CD

            /**** Balance Before ****/
           ,SUM(CASE WHEN PRP_BAL_DT = CAST( '${DATE_DATE}' AS DATE) - INTERVAL '1' DAY 
                     THEN BAL_SUMR_MAIN 
                     ELSE 0.0000 
                END) * 100.00 / 107.00 AS BAL_BF_MAIN

           ,SUM(CASE WHEN PRP_BAL_DT = CAST( '${DATE_DATE}' AS DATE) - INTERVAL '1' DAY 
                     THEN BAL_SUMR_BONS
                     ELSE 0.0000
                END) * 100.00 / 107.00 AS BAL_BF_BONS
            
            /**** Balance Carry Foward ****/
           ,SUM(CASE WHEN PRP_BAL_DT = CAST( '${DATE_DATE}' AS DATE)
                     THEN BAL_SUMR_MAIN 
                     ELSE 0.0000 
                END) * 100.00 / 107.00 AS BAL_CF_MAIN

           ,SUM(CASE WHEN PRP_BAL_DT = CAST( '${DATE_DATE}' AS DATE)
                     THEN BAL_SUMR_BONS
                     ELSE 0.0000
                END) * 100.00 / 107.00 AS BAL_CF_BONS
   FROM ${DB_AGG}.DAIL_RFLL_STAT_BALC
    WHERE PRP_BAL_DT BETWEEN CAST( '${DATE_DATE}' AS DATE) - INTERVAL '1' DAY AND CAST( '${DATE_DATE}' AS DATE)
       AND SBSCRPN_STAT_TYPE_CD IN ('2','3','4','5') /*2:Active, 3:Active (NCE), 4:Suspend, 5:Suspend (NSE)*/ 
    GROUP BY PRP_RFLL_DT, CO_TYPE_CD
	) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;
	

-- Step 2 : Refill information --

 CREATE LOCAL TEMPORARY TABLE T_RFLL ON COMMIT PRESERVE ROWS	 
AS
(
SELECT  CAST(CRTD_DT AS DATE) AS PRP_RFLL_DT
       ,DRTA.CO_TYPE_CD

       /**** Preload ****/
       ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD = 3 /*3: Preload Bonus*/
                 THEN ZEROIFNULL(TTL_PRICE_LOAD)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS PRE_LOAD

       ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD = 3 /*3: Preload Bonus*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
             END) * 100.00 / 107.00 AS PRE_LOAD_MAIN
       ,0.0000 AS PRE_LOAD_BONUS


       /**** Promotion After Preload ****/
       ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD = 4 /*4: Promotion After Preload*/
                 THEN ZEROIFNULL(TTL_PRICE_LOAD)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS PROMO_AFT_PRE_LOAD

       /**** E-Channel ****/
       --,0.0000 AS DTAC_ECHNL_SALE /*Implement in D3*/       
       ,SUM(CASE WHEN COALESCE(DRTA.RFLL_CHNL_ID, '-1') NOT IN ('0008','0021','0024') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
         THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
         ELSE 0.0000
        END) * 100.00 / 107.00 AS DTAC_ECHNL_SALE
       --,0.0000 AS DTAC_ECHNL_EXTRA_MAIN /*Implement in D3*/
       ,SUM(CASE WHEN COALESCE(DRTA.RFLL_CHNL_ID, '-1') NOT IN ('0008','0021','0024') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
         THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
         ELSE 0.0000
        END) * 100.00 / 107.00 AS DTAC_ECHNL_EXTRA_MAIN
       --,0.0000 AS DTAC_ECHNL_EXTRA_BONS /*Implement in D3*/
       ,SUM(CASE WHEN COALESCE(DRTA.RFLL_CHNL_ID, '-1') NOT IN ('0008','0021','0024') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
         THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
         ELSE 0.0000
        END) * 100.00 / 107.00 AS DTAC_ECHNL_EXTRA_BONS


       /**** E-Refill ****/
       /* Obsoleted */
       ,0.0000 AS NOKIA_ERFLL_SALE
       ,0.0000 AS NOKIA_ERFLL_EXTRA_MAIN
       ,0.0000 AS NOKIA_ERFLL_EXTRA_BONUS
      
       /**** Luckey Drall (E-Channel) ****/
       --,0.0000 AS LCKY_DRAW /*Implement in D3*/
       ,SUM(CASE WHEN DRTA.RFLL_CHNL_ID IN ('0008') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
         THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
         ELSE 0.0000
         END) * 100.00 / 107.00 AS LCKY_DRAW

       /**** Bonus Refill ****/
       ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD = 7 /*Onetime Bonus*/
                      OR DRTA.TXN_ACTY_RSN_CD = 9 /*Accumulative Bonus*/
                      OR DRTA.USG_SRVC_PROD_ID = '3911' /*Adjustment - Bonus*/
                      --OR DRTA.USG_SRVC_PROD_ID = '3906' /*(Adjustment - Normal): to identify bobus form e-refill*/ -- Remove condition by STV
                      OR DRTA.TXN_ACTY_RSN_CD = 814 /*HOL Bonus*/ -- Add condition by STV
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS BONS_RFLL_MAIN 

       ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD = 7 /*Onetime Bonus*/
                      OR DRTA.TXN_ACTY_RSN_CD = 9 /*Accumulative Bonus*/
                      OR DRTA.USG_SRVC_PROD_ID = '3911' /*Adjustment - Bonus*/
                      --OR DRTA.USG_SRVC_PROD_ID = '3906' /*(Adjustment - Normal): to identify bobus form e-refill*/ -- Remove condition by STV
                      OR DRTA.TXN_ACTY_RSN_CD = 814 /*HOL Bonus*/ -- Add condition by STV
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS BONS_RFLL_BONS

       /**** Voucher Card ****/
       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 1  /*1: Voucher Card*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS VCHR_SALE

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 1  /*1: Voucher Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS VCHR_EXTRA_MAIN

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 1  /*1: Voucher Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS VCHR_EXTRA_BONS

       /**** PaySbuy Cash Card ****/
       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  7  /*7: PaySbuy Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS CASH_CARD_SALE

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  7  /*7: PaySbuy Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS CASH_CARD_EXTRA_MAIN

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  7  /*7: PaySbuy Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS CASH_CARD_EXTRA_BONS

       /**** PaySbuy E-Cash Card ****/
       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  12  /*12: E-Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  ECASH_CARD_SALE

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  12  /*12: E-Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  ECASH_CARD_EXTRA_MAIN

       ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  12  /*12: E-Cash Card*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  ECASH_CARD_EXTRA_BONS

       /**** Partner E-Voucher (E-Channel) ****/
       --,0.0000 AS PRTNR_EVCHR_SALE /*Implement in D3*/
       ,SUM(CASE WHEN DRTA.RFLL_CHNL_ID IN ('0021') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  PRTNR_EVCHR_SALE
       --,0.0000 AS PRTNR_EVCHR_EXTRA_MAIN /*Implement in D3*/
       ,SUM(CASE WHEN DRTA.RFLL_CHNL_ID IN ('0021') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  PRTNR_EVCHR_EXTRA_MAIN
       --,0.0000 AS PRTNR_EVCHR_EXTRA_BONS /*Implement in D3*/
       ,SUM(CASE WHEN DRTA.RFLL_CHNL_ID IN ('0021') AND DRTA.USG_SRVC_PROD_ID = '1707' /*E-Channel*/
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS  PRTNR_EVCHR_EXTRA_BONS

       /**** Post to Pre refill ****/
       ,SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 5 /*5: Postpaid refill to Prepaid*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS POST_TO_PRE_SALE

       ,(SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 5 /*5: Postpaid refill to Prepaid*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00
        )
        - (SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 5 /*5: Postpaid refill to Prepaid*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                  ELSE 0.0000
             END) * 100.00 / 107.00
        ) AS POST_TO_PRE_EXTRA

       /**** Coperate refill ****/
       ,SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 6 /*6: Corporate Cafe*/
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS CORP_RFLL

       ,(SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 6 /*6: Corporate Cafe*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00
        )
        - (SUM(CASE WHEN DRTA.RECHRG_TYPE_CD = 6 /*6: Corporate Cafe*/
                    THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                    ELSE 0.0000
             END) * 100.00 / 107.00
        ) AS CORP_EXTRA

        /**** Other channel (E-Channel) ****/
      
    ,SUM(CASE WHEN ((DRTA.RFLL_CHNL_ID IN ('0024') AND DRTA.USG_SRVC_PROD_ID = '1707') /*E-Channel*/
                       --OR DRTA.USG_SRVC_PROD_ID = '3906') /*Adjustment - Normal*/
                       OR (DRTA.USG_SRVC_PROD_ID = '3906' AND DRTA.RECHRG_TYPE_CD IN ('11','14') /*11: AirtimeBulk , 14: ADjust Proserm*/)) /*Adjustment - Normal*/ -- Modify condition by STV /* TPM240500005 TMN Proserm Improvement */
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS OTHR_CHNL_SALE
        --,0.0000 AS OTHR_CHNL_EXTRA /*Implement in D3*/
    ,SUM(CASE WHEN ((DRTA.RFLL_CHNL_ID IN ('0024') AND DRTA.USG_SRVC_PROD_ID = '1707') /*E-Channel*/
                       --OR DRTA.USG_SRVC_PROD_ID = '3906') /*Adjustment - Normal*/
                       OR (DRTA.USG_SRVC_PROD_ID = '3906' AND DRTA.RECHRG_TYPE_CD IN ('11','14') /*11: AirtimeBulk , 14: ADjust Proserm*/)) /*Adjustment - Normal*/ -- Modify condition by STV /* TPM240500005 TMN Proserm Improvement */
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS OTHR_CHNL_EXTRA

        /**** SOS Borrow ****/
        ,SUM(CASE WHEN DRTA.USG_SRVC_PROD_ID  in  ('1700') /*1700: Loan - Money*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS SOS_BORROW

        /**** Happy Saving ****/
        ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD =  5 /*Happy Bank Birthday Bonus*/
                       AND DRTA.TXN_ACTY_RSN_CD =  6 /*Accumulative - Happy Bank Bonus*/
                  THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS HP_SAVNG_MAIN

        ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD =  5 /*Happy Bank Birthday Bonus*/
                       AND DRTA.TXN_ACTY_RSN_CD =  6 /*Accumulative - Happy Bank Bonus*/
                  THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS HP_SAVNG_BONS

         /**** Recurring Bonus ****/
        ,SUM(CASE WHEN DRTA.TXN_ACTY_RSN_CD =  8 /*Recurring Bonus*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS RECUR_BONS

         /**** Luckey Drall ****/
        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 2 /*2: Lucky Draw from Voucher Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS LCKY_DRAW_FROM_VCHR

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 8 /*8: Lucky Draw from PaySbuy Cash Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS CASH_CARD_LCKY_DRAW
        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 14 /*14: Lucky Draw from E-Cash Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS  ECASH_CARD_LCKY_DRAW

         /**** Refill Test ****/
        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 3 /*3: Voucher Test*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS  VCHR_TEST

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD =  9 /*9: PaySbuy Cash Card Voucher Test*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS  CASH_CARD_TEST

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 13 /*13: E-Cash Card Voucher Test*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS ECASH_CARD_TEST


         /**** Other Refill ****/
        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 5 /*5: Other Voucher Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS OTHR_VCHR

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 10 /*10: Other PaySbuy CashCard*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS CASH_CARD_OTHR

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 15 /*15: Other PaySbuy E-CashCard*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS  ECASH_CARD_OTHR

         /**** Unknown Refill ****/
        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 6 /*6: Unknown Voucher Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS UNKN_VCHR

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 11 /*11: Unknown PaySbuy Cash Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS CASH_CARD_UNKN

        ,SUM(CASE WHEN DRTA.RECHRG_VCHR_TYPE_CD = 16 /*16: Unknown PaySbuy E-Cash Card*/
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS ECASH_CARD_UNKN

        ,SUM(CASE WHEN DRTA.USG_SRVC_PROD_ID = 1704 /*1704: Happy Online (E-Refill)*/
                       AND DRTA.PRICE_SELL IS NULL  
                  THEN ZEROIFNULL(DRTA.TTL_PRICE_LOAD)
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS UNKN_NOKIA_ERFLL

         /**** PaySBuy Happy Online ****/
       ,SUM(CASE --WHEN DRTA.USG_SRVC_PROD_ID = 1704 /*1704: Happy Online (E-Refill)*/
                 -- [Start] Modify condition by STV
                 WHEN DRTA.USG_SRVC_PROD_ID IN ('1704', '3906')  /*1704: Happy Online (E-Refill), 3906 : Adjustment*/
                      AND DRTA.RECHRG_TYPE_CD IN ('2', '12') /* 2: PAYSBUY Happy Online, 12: Proserm Happy Online*/
                 -- [End] Modify condition by STV
                 THEN ZEROIFNULL(DRTA.TTL_PRICE_SELL)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS HP_SALE 

       ,SUM(CASE --WHEN DRTA.USG_SRVC_PROD_ID = 1704 /*1704: Happy Online (E-Refill)*/
                 -- [Start] Modify condition by STV
                 WHEN DRTA.USG_SRVC_PROD_ID IN ('1704', '3906')  /*1704: Happy Online (E-Refill), 3906 : Adjustment*/
                      AND DRTA.RECHRG_TYPE_CD IN ('2', '12') /* 2: PAYSBUY Happy Online, 12: Proserm Happy Online*/
                 -- [End] Modify condition by STV
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_MAIN_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS HP_EXTRA_MAIN

       ,SUM(CASE --WHEN DRTA.USG_SRVC_PROD_ID = 1704 /*1704: Happy Online (E-Refill)*/
                 -- [Start] Modify condition by STV
                 WHEN DRTA.USG_SRVC_PROD_ID IN ('1704', '3906')  /*1704: Happy Online (E-Refill), 3906 : Adjustment*/
                      AND DRTA.RECHRG_TYPE_CD IN ('2', '12') /* 2: PAYSBUY Happy Online, 12: Proserm Happy Online*/
                 -- [End] Modify condition by STV
                 THEN ZEROIFNULL(DRTA.TTL_RSRC_IMPT_BONS_BONS_AMNT)
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS HP_EXTRA_BONUS

         ,0.0000 AS UNKN_HP /*GAP*/
FROM ${DB_AGG}.DAIL_RFLL_TRAN_AMNT AS DRTA
WHERE CRTD_DT = '${DATE_DATE}'
GROUP BY 1,2
	) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;

-- Step 3 : Fee & Adjust amount --

 CREATE LOCAL TEMPORARY TABLE T_FEE_AND_ADJ ON COMMIT PRESERVE ROWS	 
AS
(
SELECT   CAST(PRP_ADJ_DT AS DATE) AS PRP_RFLL_DT
        ,CO_TYPE_CD

        /**** Problem (Positive) ****/
        ,SUM(CASE WHEN POS_NEG_BALC = 'POSITIVE'
                      AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                      AND REVN_FLAG IS NOT NULL
                 THEN PRP_ADJ_AMT
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS PROB_POSTVE

        /**** Problem (Negative) ****/
        ,SUM(CASE WHEN POS_NEG_BALC = 'NEGATIVE'
                      AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                      AND REVN_FLAG IS NOT NULL
                 THEN PRP_ADJ_AMT
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS PROB_NEGTVE

        /**** Change promotion fee (excluded buffet) ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'CHNG_PROM_CBS' 
                 THEN PRP_ADJ_AMT
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS CHNG_PROM_FEE  /*Remove *(-1)*/

        /**** Buffet ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'BUFF_DDUC_CBS' 
                  THEN PRP_ADJ_AMT
                  ELSE 0.000
             END) * 100.00 / 107.00 AS BUFF   /*Remove *(-1)*/         

        /**** deducted back SOS ****/
        ,(SUM(CASE WHEN ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
                   THEN PRP_ADJ_AMT
                   ELSE 0.0000
              END) * 100.00 / 107.00 )   /*Remove *(-1)*/
        + (SUM(CASE WHEN ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
                    THEN PRP_FEE_AMNT
                    ELSE 0.0000
               END) * 100.00 / 107.00 ) AS DDUC_BACK_SOS_INC_FEE   /*Remove *(-1)*/

        ,SUM(CASE WHEN ADJUST_TYPE IN ('SOS_CHRG_BACK_CBS', 'JAID_BB_CBS')
                 THEN PRP_FEE_AMNT
                 ELSE 0.0000
            END) * 100.00 / 107.00  AS FEE_FROM_DDUC_BACK_SOS   /*Remove *(-1)*/

        /**** Balance Transfer Fee ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'ADJ_BALC_TRAN_CBS'
                  THEN PRP_FEE_AMNT
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS BAL_TRAN_FEE    /*Remove *(-1)*/

        /**** Jaidee Jaekwan included fee ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'JAID_JAKW_CBS'
                  THEN PRP_ADJ_AMT
                  ELSE 0.0000
             END) * 100.00 / 107.00  AS JAID_JAKW_INC_FEE         

        /**** Monthly Fee ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'MNTH_FEE_DDUC_CBS'
                  THEN PRP_ADJ_AMT
                  ELSE 0.0000
             END) * 100.00 / 107.00 AS MNTH_FEE   /*Remove *(-1)*/

        /**** Positive Problem Main (Revenue) / Positive Problem Bonus (Revenue) / Positive Problem Main(Free Airtime) / Positive Problem Bonus(Free Airtime) ****/
        ,SUM(CASE WHEN REVN_FLAG = 'Y' AND POS_NEG_BALC = 'POSITIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN MAIN_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_MAIN_POSITIVE_REV

        ,SUM(CASE WHEN REVN_FLAG = 'Y' AND POS_NEG_BALC = 'POSITIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN BONUS_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_BONUS_POSITIVE_REV

        ,SUM(CASE WHEN REVN_FLAG = 'N' AND POS_NEG_BALC = 'POSITIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN MAIN_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_MAIN_POSITIVE_ARTM

        ,SUM(CASE WHEN REVN_FLAG = 'N' AND POS_NEG_BALC = 'POSITIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN BONUS_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_BONUS_POSITIVE_ARTM

        /**** Negative Problem Main(Revenue) / Negative Problem Bonus (Revenue) / Negative Problem Main(Free Airtime) / Negative Problem Bonus(Free Airtime) ***/
        ,SUM(CASE WHEN REVN_FLAG = 'Y' AND POS_NEG_BALC = 'NEGATIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN MAIN_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_MAIN_NEGATIVE_REV

        ,SUM(CASE WHEN REVN_FLAG = 'Y' AND POS_NEG_BALC = 'NEGATIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN BONUS_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_BONUS_NEGATIVE_REV

        ,SUM(CASE WHEN REVN_FLAG = 'N' AND POS_NEG_BALC = 'NEGATIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN MAIN_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_MAIN_NEGATIVE_ARTM

        ,SUM(CASE WHEN REVN_FLAG = 'N' AND POS_NEG_BALC = 'NEGATIVE' AND ADJUST_TYPE = 'PROB_ADJ_TRAN_CBS'
                  THEN BONUS_POCK_AMNT 
                  ELSE 0 
             END) * 100.00 / 107.00  AS PROB_BONUS_NEGATIVE_ARTM   

        /**** Expire Main / Expire Bonus ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'BAL_LOST_FROM_SUBR_CBS'
                 THEN MAIN_POCK_AMNT
                 ELSE 0.0000
            END) * 100.00 / 107.00  AS EXPRE_MAIN    /*Remove *(-1)*/

        ,SUM(CASE WHEN ADJUST_TYPE = 'BAL_LOST_FROM_SUBR_CBS'
                  THEN BONUS_POCK_AMNT
                  ELSE 0.0000
             END) * 100.00 / 107.00  AS EXPRE_BONUS  /*Remove *(-1)*/
             
        /**** EXPIRE MIGRATION FROM DTAC TO DTN ****/
        ,SUM(CASE WHEN ADJUST_TYPE = 'EXPRE_MAIN_BONUS_MIGT_CBS'
                 THEN MAIN_POCK_AMNT
                 ELSE 0.0000
            END) * 100.00 / 107.00 AS EXPRE_MAIN_MIGT /*GAP*/

        ,SUM(CASE WHEN ADJUST_TYPE = 'EXPRE_MAIN_BONUS_MIGT_CBS'
                  THEN BONUS_POCK_AMNT
                  ELSE 0.0000
             END) * 100.00 / 107.00  AS EXPRE_BONUS_MIGT /*GAP*/

FROM ${DB_AGG}.DAIL_RFLL_ADJ_TRAN
WHERE  PRP_ADJ_DT = '${DATE_DATE}'
GROUP BY CAST(PRP_ADJ_DT AS DATE),CO_TYPE_CD
	) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;

-- Step 4 : Mapp iRobot --

 CREATE LOCAL TEMPORARY TABLE T_IROBOT ON COMMIT PRESERVE ROWS	 
AS
(
SELECT  UAUD.NTWK_ACTY_START_DT AS PRP_RFLL_DT,
        COMP_CD AS CO_TYPE_CD,
        COALESCE(SUM((NTWK_ACTY_CHRG_AMT*0.07)*100)/107,0) AS EXC_VAT_CARR_BILLG
FROM ${DB_COMMON}.USG_A_USAGE_DAILY UAUD
INNER JOIN ${DB_AGG}.MAPP_SRVC_PROFL AS MSP     
ON UAUD.CONTNT_ITEM_PROD_ID = MSP.SRVC_PROD_ID
WHERE UAUD.NTWK_ACTY_START_DT = '${DATE_DATE}'
AND  UAUD.PRE_PST_NOW_PMT_CD = 1  /* Prepaid */
AND  MSP.TAX_PCT = 0
GROUP BY 1,2
	) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;


-- Step 5 : Mapp balance amount & refill amont & adjust amount --

 CREATE LOCAL TEMPORARY TABLE T_DAIL_RFLL_REV_ALL ON COMMIT PRESERVE ROWS	 
AS
(
 SELECT MAIN.PRP_RFLL_DT
  ,      MAIN.CO_TYPE_CD
  --,      MAIN.COMP_SHRT_NM
  ,      COALESCE(BAL.BAL_BF_MAIN, 0)                    AS BAL_BF_MAIN
  ,      COALESCE(BAL.BAL_BF_BONS, 0)                    AS BAL_BF_BONS
  ,      COALESCE(RFLL.PRE_LOAD, 0)                      AS PRE_LOAD
  ,      COALESCE(RFLL.PROMO_AFT_PRE_LOAD, 0)            AS PROMO_AFT_PRE_LOAD
  ,      COALESCE(RFLL.DTAC_ECHNL_SALE, 0)               AS DTAC_ECHNL_SALE
  ,      COALESCE(RFLL.DTAC_ECHNL_EXTRA_MAIN, 0)         AS DTAC_ECHNL_EXTRA_MAIN
  ,      COALESCE(RFLL.DTAC_ECHNL_EXTRA_BONS, 0)         AS DTAC_ECHNL_EXTRA_BONS
  ,      COALESCE(RFLL.NOKIA_ERFLL_SALE, 0)              AS NOKIA_ERFLL_SALE
  ,      COALESCE(RFLL.NOKIA_ERFLL_EXTRA_MAIN, 0)        AS NOKIA_ERFLL_EXTRA_MAIN
  ,      COALESCE(RFLL.NOKIA_ERFLL_EXTRA_BONUS, 0)       AS NOKIA_ERFLL_EXTRA_BONUS
  ,      COALESCE(RFLL.LCKY_DRAW, 0)                     AS LCKY_DRAW
  ,      COALESCE(RFLL.BONS_RFLL_MAIN, 0)                AS BONS_RFLL_MAIN
  ,      COALESCE(RFLL.BONS_RFLL_BONS, 0)                AS BONS_RFLL_BONS
  ,      COALESCE(ADJ.PROB_POSTVE, 0)                    AS PROB_POSTVE
  ,      COALESCE(RFLL.VCHR_SALE, 0)                     AS VCHR_SALE
  ,      COALESCE(RFLL.VCHR_EXTRA_MAIN, 0)               AS VCHR_EXTRA_MAIN 
  ,      COALESCE(RFLL.VCHR_EXTRA_BONS, 0)               AS VCHR_EXTRA_BONS 
  ,      COALESCE(RFLL.CASH_CARD_SALE, 0)          AS CASH_CARD_SALE 
  ,      COALESCE(RFLL.CASH_CARD_EXTRA_MAIN, 0)    AS CASH_CARD_EXTRA_MAIN 
  ,      COALESCE(RFLL.CASH_CARD_EXTRA_BONS, 0)    AS CASH_CARD_EXTRA_BONS 
  ,      COALESCE(RFLL.ECASH_CARD_SALE, 0)         AS ECASH_CARD_SALE 
  ,      COALESCE(RFLL.ECASH_CARD_EXTRA_MAIN, 0)   AS ECASH_CARD_EXTRA_MAIN 
  ,      COALESCE(RFLL.ECASH_CARD_EXTRA_BONS, 0)   AS ECASH_CARD_EXTRA_BONS 
  ,      COALESCE(RFLL.PRTNR_EVCHR_SALE, 0)              AS PRTNR_EVCHR_SALE
  ,      COALESCE(RFLL.PRTNR_EVCHR_EXTRA_MAIN, 0)        AS PRTNR_EVCHR_EXTRA_MAIN
  ,      COALESCE(RFLL.PRTNR_EVCHR_EXTRA_BONS, 0)        AS PRTNR_EVCHR_EXTRA_BONS
  ,      COALESCE(RFLL.POST_TO_PRE_SALE, 0)              AS POST_TO_PRE_SALE
  ,      COALESCE(RFLL.POST_TO_PRE_EXTRA, 0)             AS POST_TO_PRE_EXTRA
  ,      COALESCE(RFLL.CORP_RFLL, 0)                     AS CORP_RFLL
  ,      COALESCE(RFLL.CORP_EXTRA, 0)                    AS CORP_EXTRA
  ,      COALESCE(RFLL.OTHR_CHNL_SALE, 0)                AS OTHR_CHNL_SALE
  ,      COALESCE(RFLL.OTHR_CHNL_EXTRA, 0)               AS OTHR_CHNL_EXTRA
  ,      COALESCE(RFLL.SOS_BORROW, 0)                    AS SOS_BORROW
  ,      COALESCE(RFLL.HP_SAVNG_MAIN, 0)                 AS HP_SAVNG_MAIN
  ,      COALESCE(RFLL.HP_SAVNG_BONS, 0)                 AS HP_SAVNG_BONS
  ,      COALESCE(RFLL.RECUR_BONS, 0)                    AS RECUR_BONS
  ,      COALESCE(RFLL.LCKY_DRAW_FROM_VCHR, 0)           AS LCKY_DRAW_FROM_VCHR
  ,      COALESCE(RFLL.CASH_CARD_LCKY_DRAW, 0)     AS CASH_CARD_LCKY_DRAW 
  ,      COALESCE(RFLL.ECASH_CARD_LCKY_DRAW, 0)    AS ECASH_CARD_LCKY_DRAW 
  ,      COALESCE(RFLL.VCHR_TEST, 0)                     AS VCHR_TEST
  ,      COALESCE(RFLL.CASH_CARD_TEST, 0)          AS CASH_CARD_TEST 
  ,      COALESCE(RFLL.ECASH_CARD_TEST, 0)         AS ECASH_CARD_TEST 
  ,      0.0000                                          AS VAS_POCK /*Obsoleted*/
  ,      0.0000                                          AS VAS_PACK /*Obsoleted*/
  ,      COALESCE(RFLL.OTHR_VCHR, 0)                     AS OTHR_VCHR
  ,      COALESCE(RFLL.CASH_CARD_OTHR, 0)          AS CASH_CARD_OTHR 
  ,      COALESCE(RFLL.ECASH_CARD_OTHR, 0)         AS ECASH_CARD_OTHR 
  ,      COALESCE(ADJ.BUFF, 0)                           AS BUFF
  ,      COALESCE(RFLL.UNKN_VCHR, 0)                     AS UNKN_VCHR
  ,      COALESCE(RFLL.CASH_CARD_UNKN, 0)          AS CASH_CARD_UNKN 
  ,      COALESCE(RFLL.ECASH_CARD_UNKN, 0)         AS ECASH_CARD_UNKN 
  ,      COALESCE(RFLL.UNKN_NOKIA_ERFLL, 0)              AS UNKN_NOKIA_ERFLL
  ,      COALESCE(ADJ.CHNG_PROM_FEE, 0)                  AS CHNG_PROM_FEE
  ,      COALESCE(ADJ.PROB_NEGTVE, 0)                    AS PROB_NEGTVE
  ,      COALESCE(ADJ.BAL_TRAN_FEE, 0)                   AS BAL_TRAN_FEE
  ,      COALESCE(ADJ.DDUC_BACK_SOS_INC_FEE, 0)          AS DDUC_BACK_SOS_INC_FEE
  ,      COALESCE(ADJ.FEE_FROM_DDUC_BACK_SOS, 0)         AS FEE_FROM_DDUC_BACK_SOS
  ,      COALESCE(ADJ.JAID_JAKW_INC_FEE, 0)              AS JAID_JAKW_INC_FEE
  ,      COALESCE(ADJ.MNTH_FEE, 0)                       AS MNTH_FEE
  ,      COALESCE(BAL.BAL_CF_MAIN, 0)                    AS BAL_CF_MAIN
  ,      COALESCE(BAL.BAL_CF_BONS, 0)                    AS BAL_CF_BONS
  ,      COALESCE(ADJ.PROB_MAIN_POSITIVE_REV, 0)         AS PROB_MAIN_POSITIVE_REV
  ,      COALESCE(ADJ.PROB_BONUS_POSITIVE_REV, 0)        AS PROB_BONUS_POSITIVE_REV
  ,      COALESCE(ADJ.PROB_MAIN_POSITIVE_ARTM, 0)        AS PROB_MAIN_POSITIVE_ARTM
  ,      COALESCE(ADJ.PROB_BONUS_POSITIVE_ARTM, 0)       AS PROB_BONUS_POSITIVE_ARTM
  ,      COALESCE(ADJ.PROB_MAIN_NEGATIVE_REV, 0)         AS PROB_MAIN_NEGATIVE_REV
  ,      COALESCE(ADJ.PROB_BONUS_NEGATIVE_REV, 0)        AS PROB_BONUS_NEGATIVE_REV
  ,      COALESCE(ADJ.PROB_MAIN_NEGATIVE_ARTM, 0)        AS PROB_MAIN_NEGATIVE_ARTM
  ,      COALESCE(ADJ.PROB_BONUS_NEGATIVE_ARTM, 0)       AS PROB_BONUS_NEGATIVE_ARTM
  ,      COALESCE(RFLL.PRE_LOAD_MAIN, 0)                 AS PRE_LOAD_MAIN
  ,      COALESCE(RFLL.PRE_LOAD_BONUS, 0)                AS PRE_LOAD_BONUS
  ,      COALESCE(ADJ.EXPRE_MAIN, 0)                     AS EXPRE_MAIN
  ,      COALESCE(ADJ.EXPRE_BONUS, 0)                    AS EXPRE_BONUS
  ,      COALESCE(RFLL.HP_SALE, 0)                 AS HP_SALE 
  ,      COALESCE(RFLL.HP_EXTRA_MAIN, 0)           AS HP_EXTRA_MAIN 
  ,      COALESCE(RFLL.HP_EXTRA_BONUS, 0)          AS HP_EXTRA_BONUS 
  ,      COALESCE(RFLL.UNKN_HP, 0)                 AS UNKN_HP  
  ,      COALESCE(ADJ.EXPRE_MAIN_MIGT, 0)                AS EXPRE_MAIN_MIGT
  ,      COALESCE(ADJ.EXPRE_BONUS_MIGT, 0)               AS EXPRE_BONUS_MIGT
  ,      COALESCE(IROBOT.EXC_VAT_CARR_BILLG, 0)               AS EXC_VAT_CARR_BILLG
  
  FROM   
  (SELECT CAST('${DATE_DATE}' AS DATE) AS PRP_RFLL_DT
         ,CO_TYPE_CD
  FROM   ${DB_AGG}.DIM_CO_TYPE
  )
  MAIN
  LEFT JOIN T_BALANCE_AMNT AS BAL
  ON     MAIN.PRP_RFLL_DT = BAL.PRP_RFLL_DT
  AND    MAIN.CO_TYPE_CD  = BAL.CO_TYPE_CD

  LEFT JOIN T_RFLL AS RFLL
  ON     MAIN.PRP_RFLL_DT = RFLL.PRP_RFLL_DT
  AND    MAIN.CO_TYPE_CD  = RFLL.CO_TYPE_CD

  LEFT JOIN T_FEE_AND_ADJ AS ADJ
  ON     MAIN.PRP_RFLL_DT = ADJ.PRP_RFLL_DT
  AND    MAIN.CO_TYPE_CD  = ADJ.CO_TYPE_CD
  LEFT JOIN T_IROBOT AS IROBOT
  ON     MAIN.PRP_RFLL_DT = IROBOT.PRP_RFLL_DT
  AND    MAIN.CO_TYPE_CD  = IROBOT.CO_TYPE_CD
  	) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;
  
CREATE LOCAL TEMPORARY TABLE T_DAIL_RFLL_REV ON COMMIT PRESERVE ROWS	 
AS
(
SELECT
    PRP_RFLL_DT,
    CO_TYPE_CD,
    BAL_BF_MAIN,
    BAL_BF_BONS,
    PRE_LOAD,
    PROMO_AFT_PRE_LOAD,
    DTAC_ECHNL_SALE,
    DTAC_ECHNL_EXTRA_MAIN,
    DTAC_ECHNL_EXTRA_BONS,
    EXCHG_D_TO_M_EXC_FEE,
    NOKIA_ERFLL_SALE,
    NOKIA_ERFLL_EXTRA_MAIN,
    NOKIA_ERFLL_EXTRA_BONUS,
    LCKY_DRAW,
    BONS_RFLL_MAIN,
    BONS_RFLL_BONS,
    PROB_POSTVE,
    VCHR_SALE,
    VCHR_EXTRA_MAIN,
    VCHR_EXTRA_BONS,
    CASH_CARD_SALE,
    CASH_CARD_EXTRA_MAIN,
    CASH_CARD_EXTRA_BONS,
    ECASH_CARD_SALE,
    ECASH_CARD_EXTRA_MAIN,
    ECASH_CARD_EXTRA_BONS,
    PRTNR_EVCHR_SALE,
    PRTNR_EVCHR_EXTRA_MAIN,
    PRTNR_EVCHR_EXTRA_BONS,
    POST_TO_PRE_SALE,
    POST_TO_PRE_EXTRA,
    CORP_RFLL,
    CORP_EXTRA,
    OTHR_CHNL_SALE,
    OTHR_CHNL_EXTRA,
    SOS_BORROW,
    HP_SAVNG_MAIN,
    HP_SAVNG_BONS,
    RECUR_BONS,
    LCKY_DRAW_FROM_VCHR,
    CASH_CARD_LCKY_DRAW,
    ECASH_CARD_LCKY_DRAW,
    VCHR_TEST,
    CASH_CARD_TEST, 
    ECASH_CARD_TEST, 
    VAS_POCK,
    OTHR_VCHR,
    CASH_CARD_OTHR,
    ECASH_CARD_OTHR, 
    BUFF,
    UNKN_VCHR,
    CASH_CARD_UNKN, 
    ECASH_CARD_UNKN, 
    UNKN_NOKIA_ERFLL,
    CHNG_PROM_FEE,
    PROB_NEGTVE,
    DDUC_BACK_SOS_INC_FEE,
    BAL_TRAN_FEE,
    JAID_JAKW_INC_FEE,
    VAS_PACK,
    MNTH_FEE,
    EXPRE,
    BAL_CF_MAIN,
    BAL_CF_BONS,
    AIRTM_USG,
    JAID_JAKW_EXC_FEE,
    EXCHG_D_TO_M_FEE,
    EXCHG_D_TO_M_INC_FEE,
    FEE_FROM_DDUC_BACK_SOS,
    PROB_MAIN_POSITIVE_REV,
    PROB_BONUS_POSITIVE_REV,
    PROB_MAIN_POSITIVE_ARTM,
    PROB_BONUS_POSITIVE_ARTM,
    PROB_MAIN_NEGATIVE_REV,
    PROB_BONUS_NEGATIVE_REV,
    PROB_MAIN_NEGATIVE_ARTM,
    PROB_BONUS_NEGATIVE_ARTM,
    PRE_LOAD_MAIN,
    PRE_LOAD_BONUS,
    EXPRE_MAIN,
    EXPRE_BONUS,
    HP_SALE,
    HP_EXTRA_MAIN,
    HP_EXTRA_BONUS,
    UNKN_HP,
    EXPRE_MAIN_MIGT,
    EXPRE_BONUS_MIGT,
    EXC_VAT_CARR_BILLG,
----- Total gross revenue
 CAST (AIRTM_USG + 
     0.0 +
     JAID_JAKW_INC_FEE +
     0.0 +
     CHNG_PROM_FEE + 
     BAL_TRAN_FEE + 
     FEE_FROM_DDUC_BACK_SOS + 
     MNTH_FEE +
     EXPRE_MAIN +
     EXPRE_BONUS +
     EXPRE_MAIN_MIGT +  -- Add new Harmony
     EXPRE_BONUS_MIGT   -- Add new Harmony
     AS DECIMAL(18,4)) AS TTL_GROSS_REV,
----- Net Revenue before deducted revenue sharing
     CAST ( CAST (AIRTM_USG + 
     0.0 +
     JAID_JAKW_INC_FEE +
     0.0 +
     CHNG_PROM_FEE + 
     BAL_TRAN_FEE + 
     FEE_FROM_DDUC_BACK_SOS + 
     MNTH_FEE +
     EXPRE_MAIN +
     EXPRE_BONUS +
     EXPRE_MAIN_MIGT +  -- Add new Harmony
     EXPRE_BONUS_MIGT   -- Add new Harmony
     AS DECIMAL(18,4)) - 
    (DTAC_ECHNL_EXTRA_MAIN + 
     DTAC_ECHNL_EXTRA_BONS + 
     NOKIA_ERFLL_EXTRA_MAIN +
     NOKIA_ERFLL_EXTRA_BONUS+
     HP_EXTRA_MAIN+
     HP_EXTRA_BONUS+
     VCHR_EXTRA_MAIN +
     VCHR_EXTRA_BONS +
     CASH_CARD_EXTRA_MAIN + 
     CASH_CARD_EXTRA_BONS + 
     ECASH_CARD_EXTRA_MAIN +
     ECASH_CARD_EXTRA_BONS + 
     PRTNR_EVCHR_EXTRA_MAIN + 
     PRTNR_EVCHR_EXTRA_BONS + 
     POST_TO_PRE_EXTRA + 
     CORP_EXTRA + 
     OTHR_CHNL_EXTRA + 
     PROMO_AFT_PRE_LOAD + 
     0.0 + 
     LCKY_DRAW + 
     PRE_LOAD + 
     BONS_RFLL_MAIN + 
     BONS_RFLL_BONS + 
     (
            PROB_MAIN_POSITIVE_ARTM +
            PROB_BONUS_POSITIVE_ARTM
         ) +
         (
            PROB_MAIN_NEGATIVE_ARTM +
            PROB_BONUS_NEGATIVE_ARTM
         )+
         UNKN_VCHR + 
         CASH_CARD_UNKN + 
         ECASH_CARD_UNKN + 
         UNKN_NOKIA_ERFLL + 
         UNKN_HP +
         HP_SAVNG_MAIN + 
         HP_SAVNG_BONS + 
         RECUR_BONS + 
         LCKY_DRAW_FROM_VCHR + 
         CASH_CARD_LCKY_DRAW + 
         ECASH_CARD_LCKY_DRAW + 
         VCHR_TEST + 
         CASH_CARD_TEST + 
         ECASH_CARD_TEST +
         VAS_POCK + 
         OTHR_VCHR + 
         CASH_CARD_OTHR +
         ECASH_CARD_OTHR 
) AS DECIMAL(18,4)) AS NET_REV_BEF_DDUC_REV_SHRNG
FROM
(
SELECT  
PRP_RFLL_DT,
CO_TYPE_CD,
BAL_BF_MAIN,
BAL_BF_BONS,
PRE_LOAD,
PROMO_AFT_PRE_LOAD,
DTAC_ECHNL_SALE,
DTAC_ECHNL_EXTRA_MAIN,
DTAC_ECHNL_EXTRA_BONS,
0.00 AS EXCHG_D_TO_M_EXC_FEE,
NOKIA_ERFLL_SALE,
NOKIA_ERFLL_EXTRA_MAIN,
NOKIA_ERFLL_EXTRA_BONUS,
LCKY_DRAW,
BONS_RFLL_MAIN,
BONS_RFLL_BONS,
PROB_POSTVE,
VCHR_SALE,
VCHR_EXTRA_MAIN,
VCHR_EXTRA_BONS,
CASH_CARD_SALE,
CASH_CARD_EXTRA_MAIN,
CASH_CARD_EXTRA_BONS,
ECASH_CARD_SALE,
ECASH_CARD_EXTRA_MAIN,
ECASH_CARD_EXTRA_BONS,
PRTNR_EVCHR_SALE,
PRTNR_EVCHR_EXTRA_MAIN,
PRTNR_EVCHR_EXTRA_BONS,
POST_TO_PRE_SALE,
POST_TO_PRE_EXTRA,
CORP_RFLL,
CORP_EXTRA,
OTHR_CHNL_SALE,
OTHR_CHNL_EXTRA,
SOS_BORROW,
HP_SAVNG_MAIN,
HP_SAVNG_BONS,
RECUR_BONS,
LCKY_DRAW_FROM_VCHR,
CASH_CARD_LCKY_DRAW,
ECASH_CARD_LCKY_DRAW,
VCHR_TEST,
CASH_CARD_TEST,
ECASH_CARD_TEST,
VAS_POCK,
OTHR_VCHR,
CASH_CARD_OTHR,
ECASH_CARD_OTHR,
BUFF,
UNKN_VCHR,
CASH_CARD_UNKN,
ECASH_CARD_UNKN,
UNKN_NOKIA_ERFLL,
CHNG_PROM_FEE,
PROB_NEGTVE,
DDUC_BACK_SOS_INC_FEE,
BAL_TRAN_FEE,
JAID_JAKW_INC_FEE,
VAS_PACK,
MNTH_FEE,
EXPRE_MAIN+EXPRE_BONUS AS EXPRE,
BAL_CF_MAIN,
BAL_CF_BONS,
----- Airtim Usage
CAST( BAL_BF_MAIN + 
     BAL_BF_BONS + 
     PRE_LOAD + 
     PROMO_AFT_PRE_LOAD + 
     DTAC_ECHNL_SALE + 
     DTAC_ECHNL_EXTRA_MAIN + 
     DTAC_ECHNL_EXTRA_BONS + 
     0.0  + 
     NOKIA_ERFLL_SALE + 

     NOKIA_ERFLL_EXTRA_MAIN+
     NOKIA_ERFLL_EXTRA_BONUS+
     HP_SALE+
     HP_EXTRA_MAIN+
     HP_EXTRA_BONUS+
     LCKY_DRAW + 
     BONS_RFLL_MAIN + 
     BONS_RFLL_BONS + 

     (
     PROB_MAIN_POSITIVE_REV +
     PROB_BONUS_POSITIVE_REV +
     PROB_MAIN_POSITIVE_ARTM +
     PROB_BONUS_POSITIVE_ARTM
     )+
     VCHR_SALE + 
     VCHR_EXTRA_MAIN + 
     VCHR_EXTRA_BONS + 
     CASH_CARD_SALE + 
     CASH_CARD_EXTRA_MAIN + 
     CASH_CARD_EXTRA_BONS + 
     ECASH_CARD_SALE + 
     ECASH_CARD_EXTRA_MAIN + 
     ECASH_CARD_EXTRA_BONS +
     PRTNR_EVCHR_SALE + 
     PRTNR_EVCHR_EXTRA_MAIN + 
     PRTNR_EVCHR_EXTRA_BONS + 
     POST_TO_PRE_SALE + 
     POST_TO_PRE_EXTRA + 
     CORP_RFLL + 
     CORP_EXTRA + 
     OTHR_CHNL_SALE + 
     OTHR_CHNL_EXTRA + 
     SOS_BORROW + 
     HP_SAVNG_MAIN + 
     HP_SAVNG_BONS + 
     RECUR_BONS + 
     LCKY_DRAW_FROM_VCHR + 
     VCHR_TEST + 
     CASH_CARD_TEST +   
     ECASH_CARD_TEST +
     VAS_POCK + 
     OTHR_VCHR + 
     CASH_CARD_OTHR + 
     ECASH_CARD_OTHR +
     BUFF + 
     UNKN_VCHR + 
     CASH_CARD_UNKN + 
     ECASH_CARD_UNKN + 
     UNKN_NOKIA_ERFLL +
     EXC_VAT_CARR_BILLG + -- 2013-09-01, iRobot
     UNKN_HP - 
     (CHNG_PROM_FEE + 
     (
     (PROB_MAIN_NEGATIVE_REV+
      PROB_BONUS_NEGATIVE_REV+
      PROB_MAIN_NEGATIVE_ARTM+
      PROB_BONUS_NEGATIVE_ARTM)*(-1)
     )+
     BAL_TRAN_FEE + 
     DDUC_BACK_SOS_INC_FEE + 
     JAID_JAKW_INC_FEE + 
     VAS_PACK + 
     MNTH_FEE + 
     BUFF + 
     EXPRE_MAIN +
     EXPRE_MAIN_MIGT +   -- 2013-07-24, Add new Harmony
     EXPRE_BONUS +
     EXPRE_BONUS_MIGT +  -- 2013-07-24, Add new Harmony
     BAL_CF_MAIN + 
     BAL_CF_BONS
 ) AS DECIMAL(18,4)) AS AIRTM_USG,
0.00 AS JAID_JAKW_EXC_FEE,
0.00 AS EXCHG_D_TO_M_FEE,
0.00 AS EXCHG_D_TO_M_INC_FEE,
FEE_FROM_DDUC_BACK_SOS,

PROB_MAIN_POSITIVE_REV,
PROB_BONUS_POSITIVE_REV,
PROB_MAIN_POSITIVE_ARTM,
PROB_BONUS_POSITIVE_ARTM,
PROB_MAIN_NEGATIVE_REV,
PROB_BONUS_NEGATIVE_REV,
PROB_MAIN_NEGATIVE_ARTM,
PROB_BONUS_NEGATIVE_ARTM,
PRE_LOAD_MAIN,
PRE_LOAD_BONUS,
EXPRE_MAIN,
EXPRE_BONUS,
HP_SALE,
HP_EXTRA_MAIN,
HP_EXTRA_BONUS,
UNKN_HP,
EXPRE_MAIN_MIGT,
EXPRE_BONUS_MIGT,
EXC_VAT_CARR_BILLG

FROM T_DAIL_RFLL_REV_ALL 
) A
) SEGMENTED BY hash(PRP_RFLL_DT, CO_TYPE_CD)  ALL NODES;



-- Step 6 : Populate to target --

SELECT DROP_PARTITIONS ('${DB_TRG}.DAIL_RFLL_REV', '${DATE_DATE}'::DATE,  '${DATE_DATE}'::DATE);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	PRP_RFLL_DT,
	CO_TYPE_CD,
	--COMP_SHRT_NM,
	BAL_BF_MAIN,
	BAL_BF_BONS,
	PRE_LOAD,
	PROMO_AFT_PRE_LOAD,
	DTAC_ECHNL_SALE,
	DTAC_ECHNL_EXTRA_MAIN,
	DTAC_ECHNL_EXTRA_BONS,
	EXCHG_D_TO_M_EXC_FEE,
	NOKIA_ERFLL_SALE,
	NOKIA_ERFLL_EXTRA_MAIN,
	NOKIA_ERFLL_EXTRA_BONUS,
	LCKY_DRAW,
	BONS_RFLL_MAIN,
	BONS_RFLL_BONS,
	PROB_POSTVE,
	VCHR_SALE,
	VCHR_EXTRA_MAIN,
	VCHR_EXTRA_BONS,
	CASH_CARD_SALE,
	CASH_CARD_EXTRA_MAIN,
	CASH_CARD_EXTRA_BONS,
	ECASH_CARD_SALE,
	ECASH_CARD_EXTRA_MAIN,
	ECASH_CARD_EXTRA_BONS,
	PRTNR_EVCHR_SALE,
	PRTNR_EVCHR_EXTRA_MAIN,
	PRTNR_EVCHR_EXTRA_BONS,
	POST_TO_PRE_SALE,
	POST_TO_PRE_EXTRA,
	CORP_RFLL,
	CORP_EXTRA,
	OTHR_CHNL_SALE,
	OTHR_CHNL_EXTRA,
	SOS_BORROW,
	HP_SAVNG_MAIN,
	HP_SAVNG_BONS,
	RECUR_BONS,
	LCKY_DRAW_FROM_VCHR,
	CASH_CARD_LCKY_DRAW,
	ECASH_CARD_LCKY_DRAW,
	VCHR_TEST,
	CASH_CARD_TEST, 
	ECASH_CARD_TEST, 
	VAS_POCK,
	OTHR_VCHR,
	CASH_CARD_OTHR,
	ECASH_CARD_OTHR, 
	BUFF,
	UNKN_VCHR,
	CASH_CARD_UNKN, 
	ECASH_CARD_UNKN, 
	UNKN_NOKIA_ERFLL,
	CHNG_PROM_FEE,
	PROB_NEGTVE,
	DDUC_BACK_SOS_INC_FEE,
	BAL_TRAN_FEE,
	JAID_JAKW_INC_FEE,
	VAS_PACK,
	MNTH_FEE,
	EXPRE,
	BAL_CF_MAIN,
	BAL_CF_BONS,
	AIRTM_USG,
	JAID_JAKW_EXC_FEE,
	EXCHG_D_TO_M_FEE,
	EXCHG_D_TO_M_INC_FEE,
	FEE_FROM_DDUC_BACK_SOS,
	TTL_GROSS_REV,
	NET_REV_BEF_DDUC_REV_SHRNG,
	PROB_MAIN_POSITIVE_REV,
	PROB_BONUS_POSITIVE_REV,
	PROB_MAIN_POSITIVE_ARTM,
	PROB_BONUS_POSITIVE_ARTM,
	PROB_MAIN_NEGATIVE_REV,
	PROB_BONUS_NEGATIVE_REV,
	PROB_MAIN_NEGATIVE_ARTM,
	PROB_BONUS_NEGATIVE_ARTM,
	PRE_LOAD_MAIN,
	PRE_LOAD_BONUS,
	EXPRE_MAIN,
	EXPRE_BONUS,
	HP_SALE,
	HP_EXTRA_MAIN,
	HP_EXTRA_BONUS,
	UNKN_HP,
	EXPRE_MAIN_MIGT,
	EXPRE_BONUS_MIGT,
	EXC_VAT_CARR_BILLG,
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
	 PRP_RFLL_DT,
	 CO_TYPE_CD,
	 BAL_BF_MAIN,
	 BAL_BF_BONS,
	 PRE_LOAD,
	 PROMO_AFT_PRE_LOAD,
	 DTAC_ECHNL_SALE,
	 DTAC_ECHNL_EXTRA_MAIN,
	 DTAC_ECHNL_EXTRA_BONS,
	 EXCHG_D_TO_M_EXC_FEE,
	 NOKIA_ERFLL_SALE,
	 NOKIA_ERFLL_EXTRA_MAIN,
	 NOKIA_ERFLL_EXTRA_BONUS,
	 LCKY_DRAW,
	 BONS_RFLL_MAIN,
	 BONS_RFLL_BONS,
	 PROB_POSTVE,
	 VCHR_SALE,
	 VCHR_EXTRA_MAIN,
	 VCHR_EXTRA_BONS,
	 CASH_CARD_SALE,
	 CASH_CARD_EXTRA_MAIN,
	 CASH_CARD_EXTRA_BONS,
	 ECASH_CARD_SALE,
	 ECASH_CARD_EXTRA_MAIN,
	 ECASH_CARD_EXTRA_BONS, 
	 PRTNR_EVCHR_SALE,
	 PRTNR_EVCHR_EXTRA_MAIN,
	 PRTNR_EVCHR_EXTRA_BONS,
	 POST_TO_PRE_SALE,
	 POST_TO_PRE_EXTRA,
	 CORP_RFLL,
	 CORP_EXTRA,
	 OTHR_CHNL_SALE,
	 OTHR_CHNL_EXTRA,
	 SOS_BORROW,
	 HP_SAVNG_MAIN,
	 HP_SAVNG_BONS,
	 RECUR_BONS,
	 LCKY_DRAW_FROM_VCHR,
	 CASH_CARD_LCKY_DRAW,
	 ECASH_CARD_LCKY_DRAW,
	 VCHR_TEST,
	 CASH_CARD_TEST, 
	 ECASH_CARD_TEST, 
	 VAS_POCK,
	 OTHR_VCHR,
	 CASH_CARD_OTHR,	
	 ECASH_CARD_OTHR, 
	 BUFF,
	 UNKN_VCHR,
	 CASH_CARD_UNKN, 
	 ECASH_CARD_UNKN, 
	 UNKN_NOKIA_ERFLL,
	 CHNG_PROM_FEE,
	 PROB_NEGTVE,
	 DDUC_BACK_SOS_INC_FEE,
	 BAL_TRAN_FEE,
	 JAID_JAKW_INC_FEE,
	 VAS_PACK,
	 MNTH_FEE,
	 EXPRE,
	 BAL_CF_MAIN,
	 BAL_CF_BONS,
	 AIRTM_USG,
	 JAID_JAKW_EXC_FEE,
	 EXCHG_D_TO_M_FEE,
	 EXCHG_D_TO_M_INC_FEE,
	 FEE_FROM_DDUC_BACK_SOS,
	 TTL_GROSS_REV,
	 NET_REV_BEF_DDUC_REV_SHRNG,
	 PROB_MAIN_POSITIVE_REV,
	 PROB_BONUS_POSITIVE_REV,
	 PROB_MAIN_POSITIVE_ARTM,
	 PROB_BONUS_POSITIVE_ARTM,
	 PROB_MAIN_NEGATIVE_REV,
	 PROB_BONUS_NEGATIVE_REV,
	 PROB_MAIN_NEGATIVE_ARTM,
	 PROB_BONUS_NEGATIVE_ARTM,
	 PRE_LOAD_MAIN,
	 PRE_LOAD_BONUS,
	 EXPRE_MAIN,
	 EXPRE_BONUS,
	 HP_SALE,                  
	 HP_EXTRA_MAIN,      
	 HP_EXTRA_BONUS,    
	 UNKN_HP,                  
	 EXPRE_MAIN_MIGT,
	 EXPRE_BONUS_MIGT,
	 EXC_VAT_CARR_BILLG,
	 '${DATE_DATE}' :: DATE AS BUSINESS_DATE,
	 CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT   ,
     CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT,
	 0 AS REC_DELETED_FLAG,
	 0 AS CTL_ID,
	 NULL AS INS_PROC_NAME,
	 NULL AS INS_TXF_BATCHID,
	 NULL AS UPD_PROC_NAME,
	 NULL AS UPD_TXF_BATCHID     
FROM T_DAIL_RFLL_REV;
  