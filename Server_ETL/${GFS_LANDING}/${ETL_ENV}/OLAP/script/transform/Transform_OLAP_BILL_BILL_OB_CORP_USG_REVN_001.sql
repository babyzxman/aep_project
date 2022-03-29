/* #######################################################################
#  Script        :  Transform_OLAP_BILL_OB_CORP_USG_REVN_001.sql
#  /gfs_landing1/dtac/OLAP/script/transform/Transform_OLAP_BILL_BILL_OB_CORP_USG_REVN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Khachornpop Wongphakam
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.TEMP_IC_CALLER_DAIL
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
#  Version   Changed By            Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Khachornpop W.        2020-10-26         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

----------------------------------------------------------------------------------------------------------------------------------
------- VALIDATE SOURCE DATA PERIODS
----------------------------------------------------------------------------------------------------------------------------------
--SELECT DISTINCT BILL_CYC_ID
--FROM ${DB_AGG}.MNTH_BILL_CHRG_DETL
--WHERE INV_MNTH = ${MONTH_ID};
--
--.IF ERRORCODE <> 0 THEN .QUIT
--.IF ACTIVITYCOUNT <> 7 THEN .QUIT 8

--SELECT CASE WHEN COUNT(DISTINCT BILL_CYC_ID) <> 7 THEN THROW_ERROR('Failure!!! THERE ARE NO DATA IN ${????????G_MNTH}????????')
--ELSE 'SUCCESS' END
--FROM ${DB_AGG}.MNTH_BILL_CHRG_DETL
--WHERE INV_MNTH = ${MONTH_ID};

----------------------------------------------------------------------------------------------------------------------------------
------- 0. CREATE PROFILE
----------------------------------------------------------------------------------------------------------------------------------

--VOL_BILL_PROF:
CREATE LOCAL TEMPORARY TABLE VOL_BILL_PROF
ON COMMIT PRESERVE ROWS AS (
SELECT INV.INV_ACCT_ID AS ACCT_ID
      ,INV.PRIMARY_ACCT_ID
      ,INV.SBSCRPN_ID
      ,INV.BILL_TYPE_CD AS BILL_TYPE
      ,MAX(INV.INV_ID) AS BILL_STMT_ID
      ,MIN(CAST(INV.INV_STRT_DATE || ' 00:00:00.000000' AS TIMESTAMP(6))) BILL_STRT_DATE2
      ,MAX(CAST(INV.INV_END_DATE || ' 23:59:59.000000' AS TIMESTAMP(6))) BILL_END_DATE2
      ,MIN(INV.INV_STRT_DATE) AS BILL_STRT_DATE
      ,MAX(INV.INV_END_DATE) AS BILL_END_DATE
      ,SUM(INV_AMT) AS BILLING_AMNT
      ,SUM(INV_TAX_AMT) AS SLED_TAX_AMNT 
FROM  ${DB_COMMON}.BILL_T_INVOICE AS INV
WHERE INV.BILL_MNTH = ${PREV_MONTH_ID}
AND   (INV.CORP_GRP_NO IS NOT NULL        /* Corporate */
       OR INV.BILL_TYPE_CD = '2')         /* Dual bill */
GROUP BY 1,2,3,4
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;

--VOL_BILL_PROF_SUBR:
CREATE LOCAL TEMPORARY TABLE VOL_BILL_PROF_SUBR
ON COMMIT PRESERVE ROWS AS (
SELECT BS.ACCT_ID
      ,BS.BILL_TYPE
      ,BS.BILL_STMT_ID
      ,BS.ACCT_ID AS PRI_ACCT_ID
      ,BS.BILL_STRT_DATE
      ,BS.BILL_END_DATE
      ,BS.BILLING_AMNT
      ,BS.SLED_TAX_AMNT
      ,LKP.SKEY_SUB_ID AS SBSCRPN_ID
      ,'02'||FIRST_VALUE(SPKD.PACK_CODE) OVER (PARTITION BY BS.ACCT_ID, LKP.SKEY_SUB_ID ORDER BY SPKD.PACK_STRT_DTTM DESC ) AS LAST_OFFER_ID
FROM  VOL_BILL_PROF AS BS
INNER JOIN ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS LKP
ON    BS.ACCT_ID = LKP.SUB_ID
AND   BS.BILL_END_DATE2 >= LKP.START_DATE
AND   BS.BILL_STRT_DATE2 <= LKP.END_DATE
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SPKD_PCN AS SPKD
ON    LKP.SKEY_SUB_ID = SPKD.SBSCRPN_ID
AND   BS.BILL_END_DATE >= SPKD.PACK_STRT_DTTM
AND   BS.BILL_STRT_DATE <= COALESCE(SPKD.PACK_END_DTTM, '9999-12-31 23:59:59')
AND   SPKD.PACK_TYPE = '10'          -- Main package
WHERE BS.BILL_TYPE <> '2'
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;


INSERT INTO VOL_BILL_PROF_SUBR
SELECT BS.ACCT_ID
      ,BS.BILL_TYPE
      ,BS.BILL_STMT_ID
      ,BS.PRIMARY_ACCT_ID AS PRI_ACCT_ID
      ,BS.BILL_STRT_DATE
      ,BS.BILL_END_DATE
      ,BS.BILLING_AMNT
      ,BS.SLED_TAX_AMNT
      ,BS.SBSCRPN_ID
      ,'02'||FIRST_VALUE(SPKD.PACK_CODE) OVER (PARTITION BY BS.ACCT_ID, BS.SBSCRPN_ID ORDER BY SPKD.PACK_STRT_DTTM DESC ) AS LAST_OFFER_ID
FROM  VOL_BILL_PROF AS BS
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SPKD_PCN AS SPKD
ON    BS.SBSCRPN_ID = SPKD.SBSCRPN_ID
AND   BS.BILL_END_DATE >= SPKD.PACK_STRT_DTTM
AND   BS.BILL_STRT_DATE <= COALESCE(SPKD.PACK_END_DTTM, '9999-12-31 23:59:59')
AND   SPKD.PACK_TYPE = '10'          -- Main package
WHERE BS.BILL_TYPE = '2'
;

/* Patch lost subscription of account  */
INSERT INTO VOL_BILL_PROF_SUBR
SELECT BS.ACCT_ID
      ,BS.BILL_TYPE
      ,BS.BILL_STMT_ID
      ,CASE WHEN BS.BILL_TYPE NOT IN ('2') THEN BS.PRIMARY_ACCT_ID END AS PRI_ACCT_ID
      ,BS.BILL_STRT_DATE
      ,BS.BILL_END_DATE
      ,BS.BILLING_AMNT
      ,BS.SLED_TAX_AMNT
      ,BLMP.SBSCRPN_ID
      ,BLMP.MAIN_OFFER_ID AS LAST_OFFER_ID
FROM  VOL_BILL_PROF AS BS
LEFT  JOIN (SELECT DISTINCT BILL_STMT_ID FROM VOL_BILL_PROF_SUBR) AS B
ON    BS.BILL_STMT_ID = B.BILL_STMT_ID
LEFT  JOIN ${DB_AGG}.BILL_LAST_MAIN_PACK AS BLMP
ON    BS.BILL_STMT_ID = BLMP.BILL_STMT_ID
AND   BLMP.LVEL = 'D'
WHERE B.BILL_STMT_ID IS NULL
AND   BS.BILLING_AMNT <> 0
;

--/* Check data for Profile table */
--SELECT A.ACCT_ID
--      ,A.BILL_STMT_ID
--FROM  VOL_BILL_PROF AS A
--LEFT  JOIN (SELECT DISTINCT BILL_STMT_ID FROM VOL_BILL_PROF_SUBR) AS B
--ON    A.BILL_STMT_ID = B.BILL_STMT_ID
--WHERE B.BILL_STMT_ID IS NULL
--AND   A.BILLING_AMNT <> 0
--;
--
--.IF ERRORCODE <> 0 THEN .QUIT
--.IF ACTIVITYCOUNT <> 0 THEN .QUIT 8

-- Delete Dual bill account that do not have Primary account
DELETE FROM VOL_BILL_PROF_SUBR
WHERE ACCT_ID IN (SELECT VOL_DUAL.ACCT_ID
                  FROM  (SELECT ACCT_ID, PRI_ACCT_ID
                         FROM   VOL_BILL_PROF_SUBR
                         WHERE  BILL_TYPE = '2' /* Dual bill */
                         GROUP  BY 1,2
                        ) VOL_DUAL
                  LEFT  JOIN (SELECT ACCT_ID, PRI_ACCT_ID
                              FROM   VOL_BILL_PROF_SUBR
                              WHERE  BILL_TYPE <> '2' /* Corporate */
                              GROUP  BY 1,2
                             ) VOL_CORP
                      ON VOL_DUAL.PRI_ACCT_ID = VOL_CORP.PRI_ACCT_ID
                      WHERE VOL_CORP.ACCT_ID IS NULL
);

----------------------------------------------------------------------------------------------------------------------------------
------- 1.
----------------------------------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_MAPP_PACK
ON COMMIT PRESERVE ROWS AS (
SELECT OFFER_ID, PACK_CD, PACK_TYPE_GRP_NM, PACK_TYPE_NM, PACK_NM
            FROM ${DB_AGG}.MAPP_PACK
            /*QUALIFY ROW_NUMBER() OVER (PARTITION BY OFFER_ID ORDER BY OFFER_ID DESC) = 1*/
            LIMIT 1 OVER(PARTITION BY OFFER_ID ORDER BY OFFER_ID DESC)
)SEGMENTED BY HASH(OFFER_ID) ALL NODES;

/*Build key profie*/
--VOL_UNIQ_SUBR_PACK:
CREATE LOCAL TEMPORARY TABLE VOL_UNIQ_SUBR_PACK
ON COMMIT PRESERVE ROWS AS (
SELECT PRI_ACCT_ID
      ,BILL_TYPE
          ,MAPP_PACK.PACK_CD
      ,COUNT(DISTINCT SBSCRPN_ID) AS UNIQ_SUBR_PACK
          ,CASE WHEN BILL_TYPE = 2 THEN SUM(BILLING_AMNT) ELSE MAX(BILLING_AMNT) END AS BILLING_AMNT2
      ,CASE WHEN BILL_TYPE = 2 THEN SUM(SLED_TAX_AMNT) ELSE MAX(SLED_TAX_AMNT) END AS SLED_TAX_AMNT2
FROM  VOL_BILL_PROF_SUBR
LEFT  JOIN VOL_MAPP_PACK MAPP_PACK
ON    VOL_BILL_PROF_SUBR.LAST_OFFER_ID = MAPP_PACK.OFFER_ID
GROUP BY 1,2,3
)SEGMENTED BY HASH(PRI_ACCT_ID) ALL NODES;


--VOL_UNIQ_SUBR_BILL:
CREATE LOCAL TEMPORARY TABLE VOL_UNIQ_SUBR_BILL
ON COMMIT PRESERVE ROWS AS (
SELECT DISTINCT PRI_ACCT_ID
      ,BILL_TYPE
      ,MAPP_PACK.PACK_CD
      ,COUNT( SBSCRPN_ID) OVER (PARTITION BY  PRI_ACCT_ID,BILL_TYPE) AS NO_SURB_IN_BILL
FROM  VOL_BILL_PROF_SUBR
LEFT  JOIN VOL_MAPP_PACK AS MAPP_PACK
ON VOL_BILL_PROF_SUBR.LAST_OFFER_ID = MAPP_PACK.OFFER_ID
)SEGMENTED BY HASH(PRI_ACCT_ID) ALL NODES;

--VOL_CORP_GROUP:
CREATE LOCAL TEMPORARY TABLE VOL_CORP_GROUP
ON COMMIT PRESERVE ROWS AS (
SELECT DISTINCT VOL_BILL_PROF_SUBR.PRI_ACCT_ID
      ,BILL_STMT.CORP_GRP_NO /*CORP_GRP_PARTY_ID defect*/  as CORP_GRP_PARTY_ID
FROM  VOL_BILL_PROF_SUBR VOL_BILL_PROF_SUBR
--LEFT  JOIN ${TXVDB}.BILL_STMT BILL_STMT defect
LEFT  JOIN ${DB_COMMON}.BILL_T_INVOICE BILL_STMT
--ON    VOL_BILL_PROF_SUBR.BILL_STMT_ID = BILL_STMT.BILL_STMT_ID /*Defect*/
ON    VOL_BILL_PROF_SUBR.BILL_STMT_ID = BILL_STMT.INV_ID
--WHERE BILL_STMT.CORP_GRP_PARTY_ID IS NOT NULL  /*Defect*/
WHERE BILL_STMT.CORP_GRP_NO IS NOT NULL
)SEGMENTED BY HASH(PRI_ACCT_ID) ALL NODES;

----------------------------------------------------------------------------------------------------------------------------------
------- 2. MNTH_BILL_CHRG_DETL
----------------------------------------------------------------------------------------------------------------------------------

/*
 PROD_RNG_SRC_CD        PROD_RNG_NM
1       Monthly Fee
2       Fixed pay
3       Leasing & Device rental
5       WiFi Installment
6       Deezer Installment
7       BB BIS
8       BB BES
9       Bundle service SDP
14      Software & Other Item (Corporate)
15      Internal Postpaid Product
16      Global Product
*/

--VOL_BILL_CHRG_DETL:
CREATE LOCAL TEMPORARY TABLE VOL_BILL_CHRG_DETL
ON COMMIT PRESERVE ROWS AS (
SELECT BS.CHRG_ACCT_ID AS ACCT_ID
      ,BS.CHRG_SBSCRPN_ID AS SBSCRPN_ID
      ,SUM(BS.AFTR_DISC_AMT) AS CHRG_AMNT
      ,SUM(CASE WHEN COALESCE(BS.OFFER_RANGE_NM, 'N/A') <> 'Main Offer (Postpaid)' AND COALESCE(MPR.PROD_RNG_SRC_CD, '-1') NOT IN (3, 7,8)
                    THEN BS.AFTR_DISC_AMT ELSE 0.00 END) MNTH_FEE_AMNT
      ,SUM(CASE WHEN COALESCE(BS.OFFER_RANGE_NM, 'N/A') = 'Main Offer (Postpaid)'
                    THEN BS.AFTR_DISC_AMT ELSE 0.00 END) FIX_PMNT_AMNT
      ,SUM(CASE WHEN COALESCE(BS.OFFER_RANGE_NM, 'N/A') <> 'Main Offer (Postpaid)' AND COALESCE(MPR.PROD_RNG_SRC_CD, '-1') IN (3, 7,8)
                    THEN BS.AFTR_DISC_AMT ELSE 0.00 END) MBIL_LES_AMNT
FROM  ${DB_AGG}.MNTH_BILL_CHRG_DETL AS BS
LEFT  JOIN ${DB_AGG}.MAPP_PROD_RNG AS MPR
ON    BS.PROD_RANGE_ID = MPR.PROD_ID
LEFT  JOIN ${DB_AGG}.MAPP_POCKET AS MP
ON    BS.DEFND_VAL_ID = MP.DEFND_VAL_ID
WHERE BS.INV_MNTH = ${MONTH_ID}
AND   BS.USAGE_TYPE IN ('M', 'O') /* M : Monthly fee, O : Other */
AND   MP.DEFND_VAL_CLASS_TYPE_GRP_NM = 'M'
GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID,SBSCRPN_ID) ALL NODES;


----------------------------------------------------------------------------------------------------------------------------------
------- 3. DAIL_USG_INCM_POP
----------------------------------------------------------------------------------------------------------------------------------

--VOL_USG_INCM_POP:
CREATE LOCAL TEMPORARY TABLE VOL_USG_INCM_POP
ON COMMIT PRESERVE ROWS AS (
SELECT VOL_BILL_PROF_SUBR.PRI_ACCT_ID
      ,DAIL_USG_INCM_POP.ACCT_ID
      ,DAIL_USG_INCM_POP.SBSCRPN_ID
      ,SUM(AIS_SMS_CNT) AS AIS_SMS_CNT
      ,SUM(TRUE_SMS_CNT) AS TRUE_SMS_CNT
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(DTAC_VC_DURN) - ZEROIFNULL(TRINET_VC_DURN)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(TRINET_VC_DURN)
                ELSE 0 END) / 60.00 AS MOU_INCM_ONNET_VOICE_INGROUP
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(TRINET_VC_DURN)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(DTAC_VC_DURN) - ZEROIFNULL(TRINET_VC_DURN)
                ELSE 0 END) / 60.00 AS MOU_INCM_ONNET_VOICE_OFFGROUP
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(DTAC_SMS_CNT)- ZEROIFNULL(TRINET_SMS_CNT)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(TRINET_SMS_CNT)
                ELSE 0 END) AS NCALL_SMS_INCM_ONNET_INGROUP
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(TRINET_SMS_CNT)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(DTAC_SMS_CNT)- ZEROIFNULL(TRINET_SMS_CNT)
                ELSE 0 END) AS NCALL_SMS_INCM_ONNET_OFFGROUP
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(DTAC_MMS_CNT) - ZEROIFNULL(TRINET_MMS_CNT)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(TRINET_MMS_CNT)
                ELSE 0 END) AS NCALL_MMS_INCM_ONNET_INGROUP
      ,SUM(CASE WHEN ACCT.COMP_CODE = 10 THEN ZEROIFNULL(TRINET_MMS_CNT)
                WHEN ACCT.COMP_CODE = 20 THEN ZEROIFNULL(DTAC_MMS_CNT) - ZEROIFNULL(TRINET_MMS_CNT)
                ELSE 0 END) AS NCALL_MMS_INCM_ONNET_OFFGROUP
      ,SUM(ZEROIFNULL(DTN_VC_DURN) + ZEROIFNULL(OTH_VC_DURN)) / 60.00 AS MOU_INCM_OFFNET_VOICE_OTHERS
      ,SUM(ZEROIFNULL(AIS_VC_DURN) + ZEROIFNULL(DPC_VC_DURN)) / 60.00 AS MOU_INCM_OFFNET_VOICE_AIS
      ,SUM(ZEROIFNULL(TRUE_VC_DURN) + ZEROIFNULL(HUTCH_VC_DURN)) / 60.00 AS MOU_INCM_OFFNET_VOICE_TRUE
      ,SUM(COALESCE(DTN_SMS_CNT,0) + COALESCE(OTH_SMS_CNT,0)) AS NCALL_SMS_INCM_OFFNET_OTHERS
      ,SUM(COALESCE(AIS_MMS_CNT,0) + COALESCE(DPC_MMS_CNT,0) + COALESCE(DTN_MMS_CNT,0) + COALESCE(HUTCH_MMS_CNT,0)
               + COALESCE(TRUE_MMS_CNT,0) + COALESCE(OTH_MMS_CNT,0)) AS NCALL_MMS_INCM_OFFNET
      ,SUM(ZEROIFNULL(AIS_SMS_CNT) + ZEROIFNULL(DPC_SMS_CNT)) AS NCALL_SMS_INCM_OFFNET_AIS
      ,SUM(ZEROIFNULL(TRUE_SMS_CNT) + ZEROIFNULL(HUTCH_SMS_CNT)) AS NCALL_SMS_INCM_OFFNET_TRUE
FROM  ${DB_AGG}.DAIL_USG_INCM_POP
INNER JOIN VOL_BILL_PROF_SUBR
ON    DAIL_USG_INCM_POP.ACCT_ID = VOL_BILL_PROF_SUBR.ACCT_ID
AND   DAIL_USG_INCM_POP.SBSCRPN_ID = VOL_BILL_PROF_SUBR.SBSCRPN_ID
AND   DAIL_USG_INCM_POP.CALL_START_DT BETWEEN VOL_BILL_PROF_SUBR.BILL_STRT_DATE AND VOL_BILL_PROF_SUBR.BILL_END_DATE
LEFT  JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS ACCT
ON    DAIL_USG_INCM_POP.ACCT_ID = ACCT.CUST_NUMB
GROUP BY 1,2,3
)SEGMENTED BY HASH(ACCT_ID,SBSCRPN_ID) ALL NODES;


----------------------------------------------------------------------------------------------------------------------------------
------- 4. GET DATA FROM NTWK_ACTY_RATED_USG, NTWK_ACTY_RATED_USG_CHRG
----------------------------------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_BILL_CDR_KEY
ON COMMIT PRESERVE ROWS AS (
SELECT USG.CHRGD_ACCT_ID AS ACCT_ID
,USG.CHRGD_SBSCRPN_ID AS SBSCRPN_ID
,USG.ORIGNG_HM_NTWK_OPR_ID
,USG.TRMNG_HM_NTWK_OPR_ID
,USG.ORIGNG_CELL_SITE_ID
,USG.USG_SRVC_PROD_ID
,USG.USG_SRVC_PROD_NM
,USG.CALL_NATION
,USG.CALL_TYPE_CAT
,USG.CALL_TYPE_GRP
,USG.DATA_CHRG_METH
,USG.DATA_CONNECTIVITY
,USG.DUR_UOM_CD
,USG.NTWK_ACTY_PATH_TYPE_CD
,SUM(USG.NCALL) AS NCALL  /* Add for fix bug 20210316*/
,SUM(USG.DUR_MEAS) AS DUR_MEAS
,SUM(USG.NTWK_ACTY_CHRG_AMT) AS NTWK_ACTY_CHRG_AMT
,SUM(USG.TTL_DATA_VOL_NUM) AS TTL_DATA_VOL_NUM
,MAX(USG.DATA_DT) AS DATA_DT
FROM ${DB_COMMON}.USG_A_USAGE_DAILY AS USG
INNER JOIN ${DB_COMMON}.BILL_D_BILL_DAY_INSTC AS BD
ON    CAST(USG.BLL_CYCL_ID AS INT) = BD.BILL_DAY_INSTC_ID
AND   BD.BILL_MTH_VAL = ${PREV_MONTH_ID}
WHERE USG.PRE_PST_NOW_PMT_CD = 1    /*0 PREPAID, 1 POSTPAID */
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14
)SEGMENTED BY HASH(ACCT_ID,SBSCRPN_ID) ALL NODES;

-- Get usage detail from NTWK_ACTY_RATED_USG
--CREATE VOLATILE TABLE VOL_CDR AS (
CREATE LOCAL TEMPORARY TABLE VOL_CDR
ON COMMIT PRESERVE ROWS AS (
SELECT USG.ACCT_ID
      ,USG.SBSCRPN_ID
      ,SUM(CASE WHEN USG.CALL_TYPE_CAT = 'Voice'
                   AND USG.CALL_NATION = 'Domestic'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) ACTL_PRCE_VO
    ,SUM(CASE WHEN USG.CALL_TYPE_GRP IN ('SMS'/*, 'CPA'*/)
                   AND USG.CALL_NATION = 'Domestic'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) AS AMNT_SMS
    ,SUM(CASE WHEN USG.CALL_TYPE_GRP IN ('MMS')
                   AND USG.CALL_NATION = 'Domestic'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) AS AMNT_MMS
    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                    AND USG.CALL_NATION = 'Domestic'
                    AND USG.DATA_CONNECTIVITY = '2G'
          THEN USG.NTWK_ACTY_CHRG_AMT
          ELSE 0.00 END) AS AMNT_GPRS
    ,SUM(CASE WHEN USG.CALL_NATION = 'Domestic'
                     AND USG.CALL_TYPE_CAT NOT IN ( 'Non-voice' , 'Voice')
          THEN USG.NTWK_ACTY_CHRG_AMT
           ELSE 0.00  END) AS AMNT_OTHER_VAS
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1133','1133-001')
                   AND USG.CALL_NATION =  'International'
             THEN USG.NTWK_ACTY_CHRG_AMT
             ELSE 0.00 END) AS AMNT_CAT_001
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1156','1133-009')
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END)AS AMNT_CAT_009
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1112','1112-007')
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00  END) AS AMNT_TOT_007
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1154','1112-008')
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00  END) AS AMNT_TOT_008
    --,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM (NOT CS) LIKE ANY ('%IDD%+%', '%IDD%plus%')
    ,SUM(CASE WHEN (UPPER(USG.USG_SRVC_PROD_NM) LIKE UPPER('%IDD%+%') OR UPPER(USG.USG_SRVC_PROD_NM) LIKE UPPER('%IDD%plus%'))
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00  END) AS AMNT_PLUS
    ,SUM(CASE WHEN UPPER(USG.USG_SRVC_PROD_NM) LIKE  UPPER('%IDD%004')
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) AS AMNT_004
    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice'
                   AND USG.CALL_NATION =  'International'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) AS AMNT_IDD
    ,SUM(CASE WHEN USG.CALL_NATION =  'Roaming'
              THEN USG.NTWK_ACTY_CHRG_AMT
              ELSE 0.00 END) AS AMNT_IR_120
    ,SUM(CASE WHEN USG.NTWK_ACTY_CHRG_AMT = 0 AND USG.CALL_TYPE_CAT = 'Voice'
              THEN (CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/  THEN USG.DUR_MEAS
                         WHEN USG.DUR_UOM_CD = 'Items' /* Item*/  THEN (USG.DUR_MEAS * 60)
                         ELSE 0 END)
               ELSE 0
            END)/ 60.00 AS MOU_FREE_VO
    ,SUM(CASE WHEN USG.NTWK_ACTY_CHRG_AMT > 0 AND USG.CALL_TYPE_CAT = 'Voice'
              THEN (CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/ THEN USG.DUR_MEAS
                         WHEN USG.DUR_UOM_CD = 'Items' /* Item*/ THEN (USG.DUR_MEAS * 60)
                         ELSE 0 END)
               ELSE 0
            END) / 60.00 AS MOU_CHRG_VO

    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                     AND USG.CALL_NATION = 'Domestic'
                     AND USG.DATA_CONNECTIVITY = '2G'
                     AND (( ACCT.COMP_CODE = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) LIKE '%DTAC%' )
                            OR
                              ( ACCT.COMP_CODE = 20 /* DTN */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) IN ('DTN') ))
         THEN USG.TTL_DATA_VOL_NUM / 1024.0000
         ELSE 0 END) AS KBY_GPRS_OUTG_ONNET_INGROUP


    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                     AND USG.CALL_NATION = 'Domestic'
                     AND USG.DATA_CONNECTIVITY = '2G'
                     AND (( ACCT.COMP_CODE = 20 /* DTN */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) LIKE '%DTAC%' )
                          OR
                         ( ACCT.COMP_CODE = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) IN ('DTN') ) )
         THEN USG.TTL_DATA_VOL_NUM / 1024.0000
         ELSE 0 END) AS KBY_GPRS_OUTG_ONNET_OFFGROUP

    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                     AND USG.CALL_NATION = 'Domestic'
                     AND USG.DATA_CONNECTIVITY = '2G'
                     AND (( ACCT.COMP_CODE  = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) LIKE '%DTAC%')
                        OR
                          ( ACCT.COMP_CODE  = 20 /* DTN */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) IN ('DTN') )  )
         THEN (CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                       THEN USG.DUR_MEAS
                              WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                       THEN (USG.DUR_MEAS * 60)
                              ELSE 0
                    END)/ 60.0000
         ELSE 0 END) AS MOU_GPRS_OUTG_ONNET_INGROUP

    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                     AND USG.CALL_NATION = 'Domestic'
                     AND USG.DATA_CONNECTIVITY = '2G'
                     AND (
                                  ( ACCT.COMP_CODE  = 20 /* DTN */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) LIKE '%DTAC%' )
                                 OR
                                  ( ACCT.COMP_CODE  = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_ORG.OPTR_NM,'')) IN ('DTN'))
                               )
         THEN (CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                       THEN USG.DUR_MEAS
                              WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                       THEN (USG.DUR_MEAS * 60.0000)
                              ELSE 0.0000
                    END)/ 60.0000
         ELSE 0 END) AS MOU_GPRS_OUTG_ONNET_OFFGROUP


    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1133','1133-001')
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) ,60)  = 0 THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                         ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00  END) AS MOU_CAT_001
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1156','1133-009')
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS), 60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_CAT_009

    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1112','1112-007')
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_TOT_007
    ,SUM(CASE WHEN USG.USG_SRVC_PROD_ID IN ('1154','1112-008')
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_TOT_008
    --,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM (NOT CS) LIKE ANY ('%IDD%+%', '%IDD%plus%')
    ,SUM(CASE WHEN (UPPER(USG.USG_SRVC_PROD_NM) LIKE UPPER('%IDD%+%') OR UPPER(USG.USG_SRVC_PROD_NM) LIKE UPPER('%IDD%plus%') )
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS), 60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_PLUS
    ,SUM(CASE WHEN UPPER(USG.USG_SRVC_PROD_NM) LIKE UPPER('%IDD%004')
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS),60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_004
    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'Voice'
                         AND USG.CALL_NATION =  'International'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) ,60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00
    END) AS MOU_IDD
    ,SUM(CASE WHEN USG.CALL_NATION =  'Roaming'
                         AND USG.DUR_UOM_CD = 'Second'
              THEN (CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                   THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                   ELSE (ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1
                         END)
              ELSE 0.00 END) AS MOU_IR_120

    ,SUM( CASE WHEN USG.CALL_TYPE_GRP = 'SMS' AND USG.CALL_NATION = 'Domestic'
              THEN CASE WHEN ( ACCT.COMP_CODE = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) LIKE '%DTAC%' )
                       OR ( ACCT.COMP_CODE = 20 /* DTN */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) IN ('DTN') )
                                  THEN USG.NCALL  /* 1 Fix bug */ ELSE 0 END
              ELSE 0 END )AS NCALL_SMS_OUTG_ONNET_INGROUP

    ,SUM( CASE WHEN USG.CALL_TYPE_GRP = 'SMS' AND USG.CALL_NATION = 'Domestic'
              THEN CASE WHEN ( ACCT.COMP_CODE  = 20 /* DTN */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) LIKE '%DTAC%' )
                       OR ( ACCT.COMP_CODE  = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) IN ('DTN') )
                                  THEN USG.NCALL  /* 1 Fix bug */ ELSE 0 END
              ELSE 0  END ) AS NCALL_SMS_OUTG_ONNET_OFFGROUP


    ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'MMS'  AND USG.CALL_NATION = 'Domestic'
                    THEN CASE WHEN ( ACCT.COMP_CODE = 10 /* DTAC */  AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) LIKE '%DTAC%' )
                             OR ( ACCT.COMP_CODE = 20 /* DTN */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) IN ('DTN') )
                            THEN USG.NCALL  /* 1 Fix bug */ ELSE 0 END
                ELSE 0
        END ) AS NCALL_MMS_OUTG_ONNET_INGROUP


    ,SUM( CASE WHEN USG.CALL_TYPE_GRP = 'MMS'  AND USG.CALL_NATION = 'Domestic'
            THEN CASE WHEN ( ACCT.COMP_CODE = 20 /* DTN */  AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) LIKE '%DTAC%' )
                              OR ( ACCT.COMP_CODE = 10 /* DTAC */ AND TRIM(COALESCE(OPTR_TRM.OPTR_NM,'')) IN ('DTN') )
                    THEN USG.NCALL  /* 1 Fix bug */ ELSE 0 END
        ELSE 0  END ) AS NCALL_MMS_OUTG_ONNET_OFFGROUP

------------------- OUT GOING

        , SUM(CASE WHEN ACCT.COMP_CODE = 10 /* DTAC */
              THEN (
                         CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/
                                       AND USG.CALL_TYPE_CAT = 'Voice'
                                       AND USG.CALL_NATION = 'Domestic'
                                       AND USG.USG_SRVC_PROD_NM <> 'Voice Free Call'
                                       AND OPTR_TRM.OPTR_NM LIKE '%DTAC%'
                                       AND USG.DUR_UOM_CD = 'Second'  /*Seconds*/
                                  THEN (
                                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                                           THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                                           ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                                             END)
                                  ELSE 0
                         END)
          WHEN ACCT.COMP_CODE = 20 /* DTN */
              THEN (
                         CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/
                                       AND USG.CALL_TYPE_CAT = 'Voice'
                                       AND USG.CALL_NATION = 'Domestic'
                                       AND USG.USG_SRVC_PROD_NM <> 'Voice Free Call'
                                       AND OPTR_TRM.OPTR_NM LIKE '%DTN%'
                                       AND USG.DUR_UOM_CD = 'Second'  /*Seconds*/
                                  THEN (
                                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS), 60)  = 0
                                                           THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                                           ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                                             END)
                                  ELSE 0
                         END)
          ELSE 0
        END) AS MOU_OUTG_ONNET_VOICE_INGROUP

        ,SUM(CASE WHEN ACCT.COMP_CODE = 10 /* DTAC */
              THEN (
                         CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/
                                       AND USG.CALL_TYPE_CAT = 'Voice'
                                       AND USG.CALL_NATION = 'Domestic'
                                       AND USG.USG_SRVC_PROD_NM <> 'Voice Free Call'
                                       AND OPTR_TRM.OPTR_NM LIKE '%DTN%'
                                       AND USG.DUR_UOM_CD = 'Second'  /*Seconds*/
                                  THEN (
                                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) ,60)  = 0
                                                           THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                                           ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                                             END)
                                  ELSE 0
                         END)
          WHEN ACCT.COMP_CODE = 20 /* DTN */
              THEN (
                         CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/
                                       AND USG.CALL_TYPE_CAT = 'Voice'
                                       AND USG.CALL_NATION = 'Domestic'
                                       AND USG.USG_SRVC_PROD_NM <> 'Voice Free Call'
                                       AND OPTR_TRM.OPTR_NM LIKE '%DTAC%'
                                       AND USG.DUR_UOM_CD = 'Second'  /*Seconds*/
                                  THEN (
                                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                                           THEN ZEROIFNULL(USG.DUR_MEAS) / 60
                                                           ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                                             END)
                                  ELSE 0
                         END)
          ELSE 0
        END) AS MOU_OUTG_ONNET_VOICE_OFFGROUP

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                      AND  USG.CALL_TYPE_CAT = 'Voice'
                      AND  USG.CALL_NATION = 'Domestic'
                                          AND  OPTR_TRM.OPTR_NM NOT IN ('AIS' ,'AWN', 'AWN Fixed line', 'DPC', 'Truemove','TRUE MOVE','TRUE','TU','TUC','CAT Mobile')
                      AND  USG.DUR_UOM_CD = 'Second' /*SECONDS*/
                  THEN (
                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS)  ,60)  = 0
                                           THEN  ZEROIFNULL(USG.DUR_MEAS) / 60
                                       ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                             END)
                  ELSE 0
        END) AS MOU_OUTG_OFFNET_VOICE_OTHERS

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                      AND  USG.CALL_TYPE_CAT = 'Voice'
                      AND  USG.CALL_NATION = 'Domestic'
                                          AND  OPTR_TRM.OPTR_NM IN ('AIS' ,'AWN', 'AWN Fixed line', 'DPC')
                      AND  USG.DUR_UOM_CD = 'Second' /*SECONDS*/
                  THEN (
                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS) , 60)  = 0
                                           THEN  ZEROIFNULL(USG.DUR_MEAS) / 60
                                       ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                             END)
                  ELSE 0
        END) AS MOU_OUTG_OFFNET_VOICE_AIS

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                      AND  USG.CALL_TYPE_CAT = 'Voice'
                      AND  USG.CALL_NATION = 'Domestic'
                                          AND  OPTR_TRM.OPTR_NM IN ('Truemove','TRUE MOVE','TRUE','TU','TUC','CAT Mobile')
                      AND  USG.DUR_UOM_CD = 'Second' /*SECONDS*/
                  THEN (
                             CASE WHEN MOD(ZEROIFNULL(USG.DUR_MEAS),  60)  = 0
                                           THEN  ZEROIFNULL(USG.DUR_MEAS) / 60
                                       ELSE CAST((ZEROIFNULL(USG.DUR_MEAS) / 60 )  + 1 AS INTEGER)
                             END)
                  ELSE 0
        END) AS MOU_OUTG_OFFNET_VOICE_TRUE

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                  AND  USG.CALL_TYPE_GRP = 'SMS'
                                  AND  USG.CALL_NATION = 'Domestic'
                                  AND  OPTR_TRM.OPTR_NM NOT IN ('AIS' ,'AWN','DPC','AWN Fixed line', 'Truemove','TRUE MOVE','TRUE','TU','TUC','CAT Mobile')
             THEN USG.NCALL  /* 1 Fix bug */
             ELSE 0
        END)AS NCALL_SMS_OUTG_OFFNET_OTHERS

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                      AND  USG.CALL_TYPE_GRP = 'SMS'
                                          AND  USG.CALL_NATION = 'Domestic'
                      AND  OPTR_TRM.OPTR_NM IN ('AIS' ,'AWN','AWN Fixed line', 'DPC')
                  THEN USG.NCALL  /* 1 Fix bug */
                  ELSE 0
        END) AS NCALL_SMS_OUTG_OFFNET_AIS

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0  /*OFF-NET*/
                      AND  USG.CALL_TYPE_GRP = 'SMS'
                                          AND  USG.CALL_NATION = 'Domestic'
                                          AND  OPTR_TRM.OPTR_NM IN ('Truemove','TRUE MOVE','TRUE','TU','TUC','CAT Mobile')
                  THEN USG.NCALL  /* 1 Fix bug */
                  ELSE 0
        END) AS  NCALL_SMS_OUTG_OFFNET_TRUE

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'SMS'
                         AND  USG.CALL_NATION = 'International'
                    THEN USG.NCALL  /* 1 Fix bug */
                    ELSE 0
    END) AS NCALL_ISMS

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'SMS'
                     AND USG.CALL_NATION =  'International'
          THEN USG.NTWK_ACTY_CHRG_AMT
          ELSE 0.00
        END) AS AMNT_ISMS

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'MMS'
                         AND  USG.CALL_NATION = 'International'
                    THEN USG.NCALL  /* 1 Fix bug */
                    ELSE 0
        END) AS NCALL_IMMS

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'MMS'
                     AND USG.CALL_NATION =  'International'
          THEN USG.NTWK_ACTY_CHRG_AMT
          ELSE 0.00
        END) AS AMNT_IMMS

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U08'
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_3GPRS_850

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U08'
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_3GPRS_850

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U08'
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_3GPRS_850

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U08'
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_3GPRS_850

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U21'
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_3GPRS_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U21'
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_3GPRS_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U21'
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_3GPRS_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '3G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%U21'
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_3GPRS_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_4G

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_4G

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_4G

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_4G

        ,SUM(CASE WHEN USG.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/
                      AND  USG.CALL_TYPE_GRP = 'MMS'
                                          AND  USG.CALL_NATION = 'Domestic'
                  THEN USG.NCALL  /* 1 Fix bug */
                  ELSE 0
        END) AS NCALL_MMS_OUTG_OFFNET

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND (MSS.SITE_ID LIKE '%L18' OR MSS.SITE_ID LIKE '%E18')
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_4G_1800

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND (MSS.SITE_ID LIKE '%L18' OR MSS.SITE_ID LIKE '%E18')
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_4G_1800

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND (MSS.SITE_ID LIKE '%L18' OR MSS.SITE_ID LIKE '%E18')
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_4G_1800

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND (MSS.SITE_ID LIKE '%L18' OR MSS.SITE_ID LIKE '%E18')
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_4G_1800

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L21'
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_4G_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L21'
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_4G_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L21'
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_4G_2100

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L21'
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_4G_2100


        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L23'
                   THEN USG.NCALL  /* 1 Fix bug */
                   ELSE 0
        END) AS NCALL_4G_2300

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L23'
                  THEN USG.NTWK_ACTY_CHRG_AMT
                  ELSE 0
        END) AS AMNT_4G_2300

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L23'
                   THEN USG.TTL_DATA_VOL_NUM /1024
                   ELSE 0
        END) AS KBY_4G_2300

        ,SUM(CASE WHEN USG.CALL_TYPE_GRP = 'DATA'
                      AND USG.DATA_CONNECTIVITY = '4G'
                      AND USG.CALL_NATION = 'Domestic'
                      AND MSS.SITE_ID  LIKE '%L23'
                  THEN (
                      CASE WHEN USG.DUR_UOM_CD = 'Second' /* Second*/
                                    THEN USG.DUR_MEAS
                                WHEN USG.DUR_UOM_CD = 'Items' /* Item*/
                                    THEN (USG.DUR_MEAS * 60.0000)
                      ELSE 0.0000
                      END)/ 60.0000
                  ELSE 0
        END) AS MOU_4G_2300
--FROM  USG
--INNER JOIN VOL_NTWK_ACTY_RATED_USG AS USG          --> Wait P'Bomb
--ON    USG.NTWK_ACTY_ID = USG.NTWK_ACTY_ID
--AND   USG.START_DATE = USG.START_DATE
--AND   USG.END_DATE = USG.END_DATE
--AND   USG.NTWK_ACTY_START_DTTM = USG.NTWK_ACTY_START_DTTM
--
--LEFT  JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS ACCT
--ON    USG.ACCT_ID = ACCT.CUST_NUMB
--
--LEFT  JOIN ${DB_AGG}.DIM_OPTR AS OPTR_TRM
--ON    USG.TRMNG_HM_NTWK_OPR_ID = OPTR_TRM.OPTR_ID
--
--LEFT  JOIN ${DB_AGG}.DIM_OPTR AS OPTR_ORG
--ON    USG.ORIGNG_HM_NTWK_OPR_ID = OPTR_ORG.OPTR_ID
--
--LEFT  JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
--ON    USG.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
--AND   DCT.SRC_FLAG = 'U'
--
--LEFT  JOIN ${DB_AGG}.MAST_CELL_SITE MSS
--ON    USG.ORIGNG_CELL_SITE_ID = MSS.CELL_ID
--
--WHERE USG.PRE_PST_NOW_PMT_CD = 2  /* POSTPAID */
--AND   USG.NTWK_ACTY_TYPE_CD = 1 /* USAGE */
--AND   USG.END_DATE = DATE '9999-12-31'
--GROUP BY 1,2

FROM  VOL_BILL_CDR_KEY USG

LEFT  JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS ACCT
ON    USG.ACCT_ID = ACCT.CUST_NUMB

LEFT  JOIN ${DB_AGG}.DIM_OPTR AS OPTR_TRM
ON    USG.TRMNG_HM_NTWK_OPR_ID = OPTR_TRM.OPTR_ID

LEFT  JOIN ${DB_AGG}.DIM_OPTR AS OPTR_ORG
ON    USG.ORIGNG_HM_NTWK_OPR_ID = OPTR_ORG.OPTR_ID
/*
LEFT  JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
ON    USG.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
AND   DCT.SRC_FLAG = 'U'
*/
LEFT  JOIN ${DB_AGG}.MAST_CELL_SITE AS MSS
ON    USG.ORIGNG_CELL_SITE_ID = MSS.CELL_ID
GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


----------------------------------------------------------------------------------------------------------------------------------
------- 5. VOL_Q99667
----------------------------------------------------------------------------------------------------------------------------------

--VOL_Q99667:

CREATE LOCAL TEMPORARY TABLE VOL_Q99667
ON COMMIT PRESERVE ROWS AS (
SELECT CS_CUST.ID_NUMB
      ,VOL_BILL_PROF_SUBR.PRI_ACCT_ID AS PRI_ACCT_ID
      ,CS_CUST.TITL AS CUST_TITL
      ,CS_CUST.FRST_NAME AS CUST_FRST_NAME
      ,CS_CUST.LAST_NAME AS CUST_LAST_NAME
      ,VOL_BILL_PROF_SUBR.BILL_TYPE AS INVC_TYPE_CODE
      ,BILL_TYPE.BILL_TYPE_NM AS INVC_TYPE_DESC
      ,MST_GRP.CORP_GRP_CD AS GRUP_CODE
      ,ORG_DEMO.ORG_NM AS GRUP_NAME
      ,MST_GRP.CORP_SGMT_SRC_CD AS SEGM_CODE
      ,MST_GRP.CORP_SGMT_NM AS SEGM_NAME
      ,ORG_DEMO.BUS_CAT_CD AS BUSS_TYPE_CODE
      ,ORG_DEMO.BUS_CAT_NM AS BUSS_TYPE_NAME
      ,MAPP_PACK.PACK_TYPE_GRP_NM AS PACK_TYPE_GRUP
      ,MAPP_PACK.PACK_TYPE_NM AS PACK_TYPE_DESC
      ,MAPP_PACK.PACK_CD AS PACK_MAIN_CODE
      ,MAPP_PACK.PACK_NM AS PACK_DESC
      ,CS_CUST.COMP_CODE AS COMP_CD
      ,SUM(VOL_CDR.ACTL_PRCE_VO) AS ACTL_PRCE_VO
      ,SUM(VOL_CDR.AMNT_SMS) AS AMNT_SMS
      ,SUM(VOL_CDR.AMNT_MMS) AS AMNT_MMS
      ,SUM(VOL_CDR.AMNT_GPRS) AS AMNT_GPRS
      ,SUM(VOL_CDR.AMNT_OTHER_VAS) AS AMNT_OTHER_VAS
      ,SUM(COALESCE(VOL_CDR.AMNT_SMS,0) + COALESCE(VOL_CDR.AMNT_MMS,0) + COALESCE(VOL_CDR.AMNT_GPRS,0) + COALESCE(VOL_CDR.AMNT_OTHER_VAS ,0)
           + COALESCE(VOL_CDR.AMNT_3GPRS_850,0) + COALESCE(VOL_CDR.AMNT_3GPRS_2100,0) + COALESCE(VOL_CDR.AMNT_4G,0)) AS AMNT_ALL_ACTL
      ,SUM(VOL_CDR.AMNT_CAT_001) AS AMNT_CAT_001
      ,SUM(VOL_CDR.AMNT_CAT_009) AS AMNT_CAT_009
      ,SUM(VOL_CDR.AMNT_TOT_007) AS AMNT_TOT_007
      ,SUM(VOL_CDR.AMNT_TOT_008) AS AMNT_TOT_008
      ,SUM(VOL_CDR.AMNT_PLUS) AS AMNT_PLUS
      ,SUM(VOL_CDR.AMNT_004) AS AMNT_004
      ,SUM(VOL_CDR.AMNT_IDD) AS AMNT_IDD
      ,SUM(VOL_CDR.AMNT_IR_120) AS AMNT_IR_120
      ,SUM(VOL_BILL_CHRG_DETL.MNTH_FEE_AMNT) AS MNTH_FEE_AMNT
      ,SUM(VOL_BILL_CHRG_DETL.FIX_PMNT_AMNT) AS FIX_PMNT_AMNT
      ,SUM(VOL_BILL_CHRG_DETL.MBIL_LES_AMNT) AS MBIL_LES_AMNT
      ,SUM(VOL_CDR.MOU_OUTG_ONNET_VOICE_INGROUP) AS MOU_OUTG_ONNET_VOICE_INGROUP
      ,SUM(VOL_CDR.MOU_OUTG_ONNET_VOICE_OFFGROUP) AS MOU_OUTG_ONNET_VOICE_OFFGROUP
      ,SUM(VOL_CDR.MOU_OUTG_OFFNET_VOICE_OTHERS) AS MOU_OUTG_OFFNET_VOICE_OTHERS
      ,SUM(VOL_CDR.MOU_OUTG_OFFNET_VOICE_AIS) AS MOU_OUTG_OFFNET_VOICE_AIS
      ,SUM(VOL_CDR.MOU_OUTG_OFFNET_VOICE_TRUE) AS MOU_OUTG_OFFNET_VOICE_TRUE
      ,SUM(USG_INCM_POP.MOU_INCM_ONNET_VOICE_INGROUP) AS MOU_INCM_ONNET_VOICE_INGROUP
      ,SUM(USG_INCM_POP.MOU_INCM_ONNET_VOICE_OFFGROUP) AS MOU_INCM_ONNET_VOICE_OFFGROUP
      ,SUM(USG_INCM_POP.MOU_INCM_OFFNET_VOICE_OTHERS) AS MOU_INCM_OFFNET_VOICE_OTHERS
      ,SUM(USG_INCM_POP.MOU_INCM_OFFNET_VOICE_AIS) AS MOU_INCM_OFFNET_VOICE_AIS
      ,SUM(USG_INCM_POP.MOU_INCM_OFFNET_VOICE_TRUE) AS MOU_INCM_OFFNET_VOICE_TRUE
      ,SUM(VOL_CDR.MOU_FREE_VO) AS MOU_FREE_VO
      ,SUM(VOL_CDR.MOU_CHRG_VO) AS MOU_CHRG_VO
      ,SUM(VOL_CDR.MOU_CAT_001) AS MOU_CAT_001
      ,SUM(VOL_CDR.MOU_CAT_009) AS MOU_CAT_009
      ,SUM(VOL_CDR.MOU_TOT_007) AS MOU_TOT_007
      ,SUM(VOL_CDR.MOU_TOT_008) AS MOU_TOT_008
      ,SUM(VOL_CDR.MOU_PLUS) AS MOU_PLUS
      ,SUM(VOL_CDR.MOU_004) AS MOU_004
      ,SUM(VOL_CDR.MOU_IDD) AS MOU_IDD
      ,SUM(VOL_CDR.MOU_IR_120) AS MOU_IR_120
      ,SUM(VOL_CDR.NCALL_SMS_OUTG_ONNET_INGROUP) AS NCALL_SMS_OUTG_ONNET_INGROUP
      ,SUM(VOL_CDR.NCALL_SMS_OUTG_ONNET_OFFGROUP) AS NCALL_SMS_OUTG_ONNET_OFFGROUP
      ,SUM(VOL_CDR.NCALL_SMS_OUTG_OFFNET_OTHERS) AS NCALL_SMS_OUTG_OFFNET_OTHERS
      ,SUM(VOL_CDR.NCALL_SMS_OUTG_OFFNET_AIS) AS NCALL_SMS_OUTG_OFFNET_AIS
      ,SUM(VOL_CDR.NCALL_SMS_OUTG_OFFNET_TRUE) AS NCALL_SMS_OUTG_OFFNET_TRUE
      ,SUM(USG_INCM_POP.NCALL_SMS_INCM_ONNET_INGROUP) AS NCALL_SMS_INCM_ONNET_INGROUP
      ,SUM(USG_INCM_POP.NCALL_SMS_INCM_ONNET_OFFGROUP) AS NCALL_SMS_INCM_ONNET_OFFGROUP
      ,SUM(USG_INCM_POP.NCALL_SMS_INCM_OFFNET_OTHERS) AS NCALL_SMS_INCM_OFFNET_OTHERS
      ,SUM(USG_INCM_POP.NCALL_SMS_INCM_OFFNET_AIS) AS NCALL_SMS_INCM_OFFNET_AIS
      ,SUM(USG_INCM_POP.NCALL_SMS_INCM_OFFNET_TRUE) AS NCALL_SMS_INCM_OFFNET_TRUE
      ,SUM(VOL_CDR.NCALL_MMS_OUTG_ONNET_INGROUP) AS NCALL_MMS_OUTG_ONNET_INGROUP
      ,SUM(VOL_CDR.NCALL_MMS_OUTG_ONNET_OFFGROUP) AS NCALL_MMS_OUTG_ONNET_OFFGROUP
      ,SUM(USG_INCM_POP.NCALL_MMS_INCM_ONNET_INGROUP) AS NCALL_MMS_INCM_ONNET_INGROUP
      ,SUM(USG_INCM_POP.NCALL_MMS_INCM_ONNET_OFFGROUP) AS NCALL_MMS_INCM_ONNET_OFFGROUP
      ,0 AS MDKBY_MMS_OUTG_ONNET_INGROUP
      ,0 AS MDKBY_MMS_OUTG_ONNET_OFFGROUP
      ,0 AS MDKBY_MMS_INCM_ONNET_INGROUP
      ,0 AS MDKBY_MMS_INCM_ONNET_OFFGROUP
      ,SUM(VOL_CDR.KBY_GPRS_OUTG_ONNET_INGROUP) AS KBY_GPRS_OUTG_ONNET_INGROUP
      ,SUM(VOL_CDR.KBY_GPRS_OUTG_ONNET_OFFGROUP) AS KBY_GPRS_OUTG_ONNET_OFFGROUP
      ,SUM(VOL_CDR.MOU_GPRS_OUTG_ONNET_INGROUP) AS MOU_GPRS_OUTG_ONNET_INGROUP
      ,SUM(VOL_CDR.MOU_GPRS_OUTG_ONNET_OFFGROUP) AS MOU_GPRS_OUTG_ONNET_OFFGROUP
      ,SUM(VOL_CDR.NCALL_ISMS) AS NCALL_ISMS
      ,SUM(VOL_CDR.AMNT_ISMS) AS AMNT_ISMS
      ,SUM(VOL_CDR.NCALL_IMMS) AS NCALL_IMMS
      ,SUM(VOL_CDR.AMNT_IMMS) AS AMNT_IMMS
      ,SUM(VOL_CDR.NCALL_3GPRS_850) AS NCALL_3GPRS_850
      ,SUM(VOL_CDR.AMNT_3GPRS_850) AS AMNT_3GPRS_850
      ,SUM(VOL_CDR.KBY_3GPRS_850) AS KBY_3GPRS_850
      ,SUM(VOL_CDR.MOU_3GPRS_850) AS MOU_3GPRS_850
      ,SUM(VOL_CDR.NCALL_3GPRS_2100) AS NCALL_3GPRS_2100
      ,SUM(VOL_CDR.AMNT_3GPRS_2100) AS AMNT_3GPRS_2100
      ,SUM(VOL_CDR.KBY_3GPRS_2100) AS KBY_3GPRS_2100
      ,SUM(VOL_CDR.MOU_3GPRS_2100) AS MOU_3GPRS_2100
      ,SUM(VOL_CDR.NCALL_4G) AS NCALL_4G
      ,SUM(VOL_CDR.AMNT_4G) AS AMNT_4G
      ,SUM(VOL_CDR.KBY_4G) AS KBY_4G
      ,SUM(VOL_CDR.MOU_4G) AS MOU_4G
      ,SUM(VOL_CDR.NCALL_MMS_OUTG_OFFNET) AS NCALL_MMS_OUTG_OFFNET
      ,SUM(USG_INCM_POP.NCALL_MMS_INCM_OFFNET) AS NCALL_MMS_INCM_OFFNET
      ,0 AS MDKBY_MMS_OUTG_OFFNET
      ,0 AS KBYTE_MMS_INCM_OFF
      ,SUM(VOL_CDR.NCALL_4G_1800) AS NCALL_4G_1800
      ,SUM(VOL_CDR.AMNT_4G_1800) AS AMNT_4G_1800
      ,SUM(VOL_CDR.KBY_4G_1800) AS KBY_4G_1800
      ,SUM(VOL_CDR.MOU_4G_1800) AS MOU_4G_1800
      ,SUM(VOL_CDR.NCALL_4G_2100) AS NCALL_4G_2100
      ,SUM(VOL_CDR.AMNT_4G_2100) AS AMNT_4G_2100
      ,SUM(VOL_CDR.KBY_4G_2100) AS KBY_4G_2100
      ,SUM(VOL_CDR.MOU_4G_2100) AS MOU_4G_2100
      ,SUM(VOL_CDR.NCALL_4G_2300) AS NCALL_4G_2300
      ,SUM(VOL_CDR.AMNT_4G_2300) AS AMNT_4G_2300
      ,SUM(VOL_CDR.KBY_4G_2300) AS KBY_4G_2300
      ,SUM(VOL_CDR.MOU_4G_2300) AS MOU_4G_2300
      ,COUNT(*) AS COUNT_N
FROM  VOL_BILL_PROF_SUBR VOL_BILL_PROF_SUBR
LEFT  JOIN VOL_CDR VOL_CDR
ON    VOL_BILL_PROF_SUBR.ACCT_ID = VOL_CDR.ACCT_ID
AND   VOL_BILL_PROF_SUBR.SBSCRPN_ID = VOL_CDR.SBSCRPN_ID

LEFT  JOIN ${DB_BASE}.DEF_BILL_TYPE AS BILL_TYPE
ON    VOL_BILL_PROF_SUBR.BILL_TYPE = BILL_TYPE.BILL_TYPE_CD

LEFT  JOIN VOL_MAPP_PACK AS MAPP_PACK
ON    VOL_BILL_PROF_SUBR.LAST_OFFER_ID = MAPP_PACK.OFFER_ID

LEFT  JOIN VOL_BILL_CHRG_DETL
ON    VOL_BILL_PROF_SUBR.ACCT_ID = VOL_BILL_CHRG_DETL.ACCT_ID
AND   VOL_BILL_PROF_SUBR.SBSCRPN_ID = VOL_BILL_CHRG_DETL.SBSCRPN_ID

LEFT  JOIN VOL_USG_INCM_POP AS USG_INCM_POP
ON    VOL_BILL_PROF_SUBR.PRI_ACCT_ID = USG_INCM_POP.ACCT_ID
AND   VOL_BILL_PROF_SUBR.SBSCRPN_ID = USG_INCM_POP.SBSCRPN_ID

LEFT  JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS CS_CUST
ON    VOL_BILL_PROF_SUBR.PRI_ACCT_ID = CS_CUST.CUST_NUMB

LEFT  JOIN VOL_CORP_GROUP
ON    VOL_BILL_PROF_SUBR.PRI_ACCT_ID = VOL_CORP_GROUP.PRI_ACCT_ID

LEFT  JOIN ${DB_AGG}.MAST_CORP_GRP AS MST_GRP
ON    VOL_CORP_GROUP.CORP_GRP_PARTY_ID = MST_GRP.PARTY_ID

LEFT  JOIN ${DB_AGG}.DIM_ORG_DEMO AS ORG_DEMO
ON    MST_GRP.CORP_GRP_CD = ORG_DEMO.ORG_GRP_CD
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
)SEGMENTED BY HASH(ID_NUMB,PRI_ACCT_ID) ALL NODES;


-- Set Incoming usage = 0 for Corporate account that have Dual bill account
-- All usage will be populated into Dual bill account only if the customer have Dual bill account
UPDATE VOL_Q99667
SET MOU_INCM_ONNET_VOICE_INGROUP = 0
   ,MOU_INCM_ONNET_VOICE_OFFGROUP = 0
   ,MOU_INCM_OFFNET_VOICE_OTHERS = 0
   ,MOU_INCM_OFFNET_VOICE_AIS = 0
   ,MOU_INCM_OFFNET_VOICE_TRUE = 0
   ,NCALL_SMS_INCM_ONNET_INGROUP = 0
   ,NCALL_SMS_INCM_ONNET_OFFGROUP = 0
   ,NCALL_SMS_INCM_OFFNET_OTHERS = 0
   ,NCALL_SMS_INCM_OFFNET_AIS = 0
   ,NCALL_SMS_INCM_OFFNET_TRUE = 0
   ,NCALL_MMS_INCM_ONNET_INGROUP = 0
   ,NCALL_MMS_INCM_ONNET_OFFGROUP = 0
   ,NCALL_MMS_INCM_OFFNET = 0
FROM  (SELECT PRI_ACCT_ID AS PRI_ACCT_ID_x
       FROM VOL_BILL_PROF_SUBR
       WHERE BILL_TYPE = '2' /* Dual Bill */
       GROUP BY 1
      ) AS P
WHERE PRI_ACCT_ID = P.PRI_ACCT_ID_X
AND   INVC_TYPE_CODE <> '2'
;

----------------------------------------------------------------------------------------------------------------------------------
------- 6. INSERT INTO T3
----------------------------------------------------------------------------------------------------------------------------------

-- Insert detail data
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      MNTH_ID
      ,ID_NUMB
      ,CUST_NUMB
      ,CUST_TITL
      ,CUST_FRST_NAME
      ,CUST_LAST_NAME
      ,INVC_TYPE_CODE
      ,INVC_TYPE_DESC
      ,GRUP_CODE
      ,GRUP_NAME
      ,SEGM_CODE
      ,SEGM_NAME
      ,BUSS_TYPE_CODE
      ,BUSS_TYPE_NAME
      ,PACK_TYPE_GRUP
      ,PACK_TYPE_DESC
      ,PACK_MAIN_CODE
      ,PACK_DESC
      ,ISSU_ORG_PARTY_ID
      ,UNIQ_SUBR_NUMB
      ,UNIQ_INVC_NUMB
      ,ACTL_PRCE_VO
      ,AMNT_SMS
      ,AMNT_MMS
      ,AMNT_GPRS
      ,AMNT_OTHER_VAS
      ,AMNT_ALL_ACTL
      ,AMNT_CAT_001
      ,AMNT_CAT_009
      ,AMNT_TOT_007
      ,AMNT_TOT_008
      ,AMNT_PLUS
      ,AMNT_004
      ,AMNT_IDD
      ,AMNT_IR_120
      ,MNTH_FEE_AMNT
      ,FIX_PMNT_AMNT
      ,ALL_SLED_TOTL_AMNT
      ,MBIL_LES_AMNT
      ,ALL_SLED_TOTL_AMNT_BEF_VAT
      ,MOU_OUTG_ONNET_VOICE_INGROUP
      ,MOU_OUTG_ONNET_VOICE_OFFGROUP
      ,MOU_OUTG_OFFNET_VOICE_OTHERS
      ,MOU_OUTG_OFFNET_VOICE_AIS
      ,MOU_OUTG_OFFNET_VOICE_TRUE
      ,MOU_INCM_ONNET_VOICE_INGROUP
      ,MOU_INCM_ONNET_VOICE_OFFGROUP
      ,MOU_INCM_OFFNET_VOICE_OTHERS
      ,MOU_INCM_OFFNET_VOICE_AIS
      ,MOU_INCM_OFFNET_VOICE_TRUE
      ,MOU_FREE_VO
      ,MOU_CHRG_VO
      ,MOU_CAT_001
      ,MOU_CAT_009
      ,MOU_TOT_007
      ,MOU_TOT_008
      ,MOU_PLUS
      ,MOU_004
      ,MOU_IDD
      ,MOU_IR_120
      ,NCALL_SMS_OUTG_ONNET_INGROUP
      ,NCALL_SMS_OUTG_ONNET_OFFGROUP
      ,NCALL_SMS_OUTG_OFFNET_OTHERS
      ,NCALL_SMS_OUTG_OFFNET_AIS
      ,NCALL_SMS_OUTG_OFFNET_TRUE
      ,NCALL_SMS_INCM_ONNET_INGROUP
      ,NCALL_SMS_INCM_ONNET_OFFGROUP
      ,NCALL_SMS_INCM_OFFNET_OTHERS
      ,NCALL_SMS_INCM_OFFNET_AIS
      ,NCALL_SMS_INCM_OFFNET_TRUE
      ,NCALL_MMS_OUTG_ONNET_INGROUP
      ,NCALL_MMS_OUTG_ONNET_OFFGROUP
      ,NCALL_MMS_INCM_ONNET_INGROUP
      ,NCALL_MMS_INCM_ONNET_OFFGROUP
      ,MDKBY_MMS_OUTG_ONNET_INGROUP
      ,MDKBY_MMS_OUTG_ONNET_OFFGROUP
      ,MDKBY_MMS_INCM_ONNET_INGROUP
      ,MDKBY_MMS_INCM_ONNET_OFFGROUP
      ,KBY_GPRS_OUTG_ONNET_INGROUP
      ,KBY_GPRS_OUTG_ONNET_OFFGROUP
      ,MOU_GPRS_OUTG_ONNET_INGROUP
      ,MOU_GPRS_OUTG_ONNET_OFFGROUP
      ,NCALL_ISMS
      ,AMNT_ISMS
      ,NCALL_IMMS
      ,AMNT_IMMS
      ,NCALL_3GPRS_850
      ,AMNT_3GPRS_850
      ,KBY_3GPRS_850
      ,MOU_3GPRS_850
      ,NCALL_3GPRS_2100
      ,AMNT_3GPRS_2100
      ,KBY_3GPRS_2100
      ,MOU_3GPRS_2100
      ,NCALL_4G
      ,AMNT_4G
      ,KBY_4G
      ,MOU_4G
      ,NCALL_MMS_OUTG_OFFNET
      ,NCALL_MMS_INCM_OFFNET
      ,MDKBY_MMS_OUTG_OFFNET
      ,KBYTE_MMS_INCM_OFF
      ,NCALL_4G_1800
      ,AMNT_4G_1800
      ,KBY_4G_1800
      ,MOU_4G_1800
      ,NCALL_4G_2100
      ,AMNT_4G_2100
      ,KBY_4G_2100
      ,MOU_4G_2100
      ,NCALL_4G_2300
      ,AMNT_4G_2300
      ,KBY_4G_2300
      ,MOU_4G_2300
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
SELECT ${MONTH_ID}
    ,VOL_Q99667.ID_NUMB
    ,VOL_Q99667.PRI_ACCT_ID
    ,VOL_Q99667.CUST_TITL
    ,VOL_Q99667.CUST_FRST_NAME
    ,VOL_Q99667.CUST_LAST_NAME
    ,VOL_Q99667.INVC_TYPE_CODE
    ,VOL_Q99667.INVC_TYPE_DESC
    ,VOL_Q99667.GRUP_CODE
    ,VOL_Q99667.GRUP_NAME
    ,VOL_Q99667.SEGM_CODE
    ,VOL_Q99667.SEGM_NAME
    ,VOL_Q99667.BUSS_TYPE_CODE
    ,VOL_Q99667.BUSS_TYPE_NAME
    ,VOL_Q99667.PACK_TYPE_GRUP
    ,VOL_Q99667.PACK_TYPE_DESC
    ,VOL_Q99667.PACK_MAIN_CODE
    ,VOL_Q99667.PACK_DESC
    ,VOL_Q99667.COMP_CD
    ,COALESCE(VOL_UNIQ_SUBR_PACK.UNIQ_SUBR_PACK,0) AS UNIQ_SUBR_NUMB
        ,COALESCE(VOL_UNIQ_SUBR_BILL.NO_SURB_IN_BILL,0) AS UNIQ_INVC_NUMB
    ,COALESCE(VOL_Q99667.ACTL_PRCE_VO                      ,0) AS ACTL_PRCE_VO
    ,COALESCE(VOL_Q99667.AMNT_SMS                          ,0) AS AMNT_SMS
    ,COALESCE(VOL_Q99667.AMNT_MMS                          ,0) AS AMNT_MMS
    ,COALESCE(VOL_Q99667.AMNT_GPRS                         ,0) AS AMNT_GPRS
    ,COALESCE(VOL_Q99667.AMNT_OTHER_VAS                    ,0) AS AMNT_OTHER_VAS
    ,COALESCE(VOL_Q99667.AMNT_ALL_ACTL                     ,0) AS AMNT_ALL_ACTL
    ,COALESCE(VOL_Q99667.AMNT_CAT_001                      ,0) AS AMNT_CAT_001
    ,COALESCE(VOL_Q99667.AMNT_CAT_009                      ,0) AS AMNT_CAT_009
    ,COALESCE(VOL_Q99667.AMNT_TOT_007                      ,0) AS AMNT_TOT_007
    ,COALESCE(VOL_Q99667.AMNT_TOT_008                      ,0) AS AMNT_TOT_008
    ,COALESCE(VOL_Q99667.AMNT_PLUS                         ,0) AS AMNT_PLUS
    ,COALESCE(VOL_Q99667.AMNT_004                          ,0) AS AMNT_004
    ,COALESCE(VOL_Q99667.AMNT_IDD                          ,0) AS AMNT_IDD
    ,COALESCE(VOL_Q99667.AMNT_IR_120                       ,0) AS AMNT_IR_120
    ,COALESCE(VOL_Q99667.MNTH_FEE_AMNT                     ,0) AS MNTH_FEE_AMNT
    ,COALESCE(VOL_Q99667.FIX_PMNT_AMNT                     ,0) AS FIX_PMNT_AMNT
    ,CASE WHEN VOL_Q99667.INVC_TYPE_CODE = '2' /* Dual bill */ THEN COALESCE(VOL_UNIQ_SUBR_PACK.BILLING_AMNT2,0) ELSE 0 END AS ALL_SLED_TOTL_AMNT
    ,COALESCE(VOL_Q99667.MBIL_LES_AMNT                     ,0) AS MBIL_LES_AMNT
    ,CASE WHEN VOL_Q99667.INVC_TYPE_CODE = '2' /* Dual bill */ THEN COALESCE(VOL_UNIQ_SUBR_PACK.BILLING_AMNT2,0) - COALESCE(VOL_UNIQ_SUBR_PACK.SLED_TAX_AMNT2,0) ELSE 0 END AS ALL_SLED_TOTL_AMNT_BEF_VAT
    ,COALESCE(VOL_Q99667.MOU_OUTG_ONNET_VOICE_INGROUP      ,0) AS MOU_OUTG_ONNET_VOICE_INGROUP
    ,COALESCE(VOL_Q99667.MOU_OUTG_ONNET_VOICE_OFFGROUP     ,0) AS MOU_OUTG_ONNET_VOICE_OFFGROUP
    ,COALESCE(VOL_Q99667.MOU_OUTG_OFFNET_VOICE_OTHERS      ,0) AS MOU_OUTG_OFFNET_VOICE_OTHERS
    ,COALESCE(VOL_Q99667.MOU_OUTG_OFFNET_VOICE_AIS         ,0) AS MOU_OUTG_OFFNET_VOICE_AIS
    ,COALESCE(VOL_Q99667.MOU_OUTG_OFFNET_VOICE_TRUE        ,0) AS MOU_OUTG_OFFNET_VOICE_TRUE
    ,COALESCE(VOL_Q99667.MOU_INCM_ONNET_VOICE_INGROUP      ,0) AS MOU_INCM_ONNET_VOICE_INGROUP
    ,COALESCE(VOL_Q99667.MOU_INCM_ONNET_VOICE_OFFGROUP     ,0) AS MOU_INCM_ONNET_VOICE_OFFGROUP
    ,COALESCE(VOL_Q99667.MOU_INCM_OFFNET_VOICE_OTHERS      ,0) AS MOU_INCM_OFFNET_VOICE_OTHERS
    ,COALESCE(VOL_Q99667.MOU_INCM_OFFNET_VOICE_AIS         ,0) AS MOU_INCM_OFFNET_VOICE_AIS
    ,COALESCE(VOL_Q99667.MOU_INCM_OFFNET_VOICE_TRUE        ,0) AS MOU_INCM_OFFNET_VOICE_TRUE
    ,COALESCE(VOL_Q99667.MOU_FREE_VO                       ,0) AS MOU_FREE_VO
    ,COALESCE(VOL_Q99667.MOU_CHRG_VO                       ,0) AS MOU_CHRG_VO
    ,COALESCE(VOL_Q99667.MOU_CAT_001                       ,0) AS MOU_CAT_001
    ,COALESCE(VOL_Q99667.MOU_CAT_009                       ,0) AS MOU_CAT_009
    ,COALESCE(VOL_Q99667.MOU_TOT_007                       ,0) AS MOU_TOT_007
    ,COALESCE(VOL_Q99667.MOU_TOT_008                       ,0) AS MOU_TOT_008
    ,COALESCE(VOL_Q99667.MOU_PLUS                          ,0) AS MOU_PLUS
    ,COALESCE(VOL_Q99667.MOU_004                           ,0) AS MOU_004
    ,COALESCE(VOL_Q99667.MOU_IDD                           ,0) AS MOU_IDD
    ,COALESCE(VOL_Q99667.MOU_IR_120                        ,0) AS MOU_IR_120
    ,COALESCE(VOL_Q99667.NCALL_SMS_OUTG_ONNET_INGROUP      ,0) AS NCALL_SMS_OUTG_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.NCALL_SMS_OUTG_ONNET_OFFGROUP     ,0) AS NCALL_SMS_OUTG_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.NCALL_SMS_OUTG_OFFNET_OTHERS      ,0) AS NCALL_SMS_OUTG_OFFNET_OTHERS
    ,COALESCE(VOL_Q99667.NCALL_SMS_OUTG_OFFNET_AIS         ,0) AS NCALL_SMS_OUTG_OFFNET_AIS
    ,COALESCE(VOL_Q99667.NCALL_SMS_OUTG_OFFNET_TRUE        ,0) AS NCALL_SMS_OUTG_OFFNET_TRUE
    ,COALESCE(VOL_Q99667.NCALL_SMS_INCM_ONNET_INGROUP      ,0) AS NCALL_SMS_INCM_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.NCALL_SMS_INCM_ONNET_OFFGROUP     ,0) AS NCALL_SMS_INCM_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.NCALL_SMS_INCM_OFFNET_OTHERS      ,0) AS NCALL_SMS_INCM_OFFNET_OTHERS
    ,COALESCE(VOL_Q99667.NCALL_SMS_INCM_OFFNET_AIS         ,0) AS NCALL_SMS_INCM_OFFNET_AIS
    ,COALESCE(VOL_Q99667.NCALL_SMS_INCM_OFFNET_TRUE        ,0) AS NCALL_SMS_INCM_OFFNET_TRUE
    ,COALESCE(VOL_Q99667.NCALL_MMS_OUTG_ONNET_INGROUP      ,0) AS NCALL_MMS_OUTG_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.NCALL_MMS_OUTG_ONNET_OFFGROUP     ,0) AS NCALL_MMS_OUTG_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.NCALL_MMS_INCM_ONNET_INGROUP      ,0) AS NCALL_MMS_INCM_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.NCALL_MMS_INCM_ONNET_OFFGROUP     ,0) AS NCALL_MMS_INCM_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.MDKBY_MMS_OUTG_ONNET_INGROUP      ,0) AS MDKBY_MMS_OUTG_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.MDKBY_MMS_OUTG_ONNET_OFFGROUP     ,0) AS MDKBY_MMS_OUTG_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.MDKBY_MMS_INCM_ONNET_INGROUP      ,0) AS MDKBY_MMS_INCM_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.MDKBY_MMS_INCM_ONNET_OFFGROUP     ,0) AS MDKBY_MMS_INCM_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.KBY_GPRS_OUTG_ONNET_INGROUP       ,0) AS KBY_GPRS_OUTG_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.KBY_GPRS_OUTG_ONNET_OFFGROUP      ,0) AS KBY_GPRS_OUTG_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.MOU_GPRS_OUTG_ONNET_INGROUP       ,0) AS MOU_GPRS_OUTG_ONNET_INGROUP
    ,COALESCE(VOL_Q99667.MOU_GPRS_OUTG_ONNET_OFFGROUP      ,0) AS MOU_GPRS_OUTG_ONNET_OFFGROUP
    ,COALESCE(VOL_Q99667.NCALL_ISMS                        ,0) AS NCALL_ISMS
    ,COALESCE(VOL_Q99667.AMNT_ISMS                         ,0) AS AMNT_ISMS
    ,COALESCE(VOL_Q99667.NCALL_IMMS                        ,0) AS NCALL_IMMS
    ,COALESCE(VOL_Q99667.AMNT_IMMS                         ,0) AS AMNT_IMMS
    ,COALESCE(VOL_Q99667.NCALL_3GPRS_850                   ,0) AS NCALL_3GPRS_850
    ,COALESCE(VOL_Q99667.AMNT_3GPRS_850                    ,0) AS AMNT_3GPRS_850
    ,COALESCE(VOL_Q99667.KBY_3GPRS_850                     ,0) AS KBY_3GPRS_850
    ,COALESCE(VOL_Q99667.MOU_3GPRS_850                     ,0) AS MOU_3GPRS_850
    ,COALESCE(VOL_Q99667.NCALL_3GPRS_2100                  ,0) AS NCALL_3GPRS_2100
    ,COALESCE(VOL_Q99667.AMNT_3GPRS_2100                   ,0) AS AMNT_3GPRS_2100
    ,COALESCE(VOL_Q99667.KBY_3GPRS_2100                    ,0) AS KBY_3GPRS_2100
    ,COALESCE(VOL_Q99667.MOU_3GPRS_2100                    ,0) AS MOU_3GPRS_2100
    ,COALESCE(VOL_Q99667.NCALL_4G                          ,0) AS NCALL_4G
    ,COALESCE(VOL_Q99667.AMNT_4G                           ,0) AS AMNT_4G
    ,COALESCE(VOL_Q99667.KBY_4G                            ,0) AS KBY_4G
    ,COALESCE(VOL_Q99667.MOU_4G                            ,0) AS MOU_4G
    ,COALESCE(VOL_Q99667.NCALL_MMS_OUTG_OFFNET             ,0) AS NCALL_MMS_OUTG_OFFNET
    ,COALESCE(VOL_Q99667.NCALL_MMS_INCM_OFFNET             ,0) AS NCALL_MMS_INCM_OFFNET
    ,COALESCE(VOL_Q99667.MDKBY_MMS_OUTG_OFFNET             ,0) AS MDKBY_MMS_OUTG_OFFNET
    ,COALESCE(VOL_Q99667.KBYTE_MMS_INCM_OFF                ,0) AS KBYTE_MMS_INCM_OFF
    ,COALESCE(VOL_Q99667.NCALL_4G_1800                     ,0) AS NCALL_4G_1800
    ,COALESCE(VOL_Q99667.AMNT_4G_1800                      ,0) AS AMNT_4G_1800
    ,COALESCE(VOL_Q99667.KBY_4G_1800                       ,0) AS KBY_4G_1800
    ,COALESCE(VOL_Q99667.MOU_4G_1800                       ,0) AS MOU_4G_1800
    ,COALESCE(VOL_Q99667.NCALL_4G_2100                     ,0) AS NCALL_4G_2100
    ,COALESCE(VOL_Q99667.AMNT_4G_2100                      ,0) AS AMNT_4G_2100
    ,COALESCE(VOL_Q99667.KBY_4G_2100                       ,0) AS KBY_4G_2100
    ,COALESCE(VOL_Q99667.MOU_4G_2100                       ,0) AS MOU_4G_2100
    ,COALESCE(VOL_Q99667.NCALL_4G_2300                     ,0) AS NCALL_4G_2300
    ,COALESCE(VOL_Q99667.AMNT_4G_2300                      ,0) AS AMNT_4G_2300
    ,COALESCE(VOL_Q99667.KBY_4G_2300                       ,0) AS KBY_4G_2300
    ,COALESCE(VOL_Q99667.MOU_4G_2300                       ,0) AS MOU_4G_2300
    ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
    ,'9999-12-31 23:59:59' AS REC_END_DT
    ,'0' AS REC_DELETED_FLAG
    ,'0' AS CTL_ID
    ,NULL AS INS_PROC_NAME
    ,NULL AS INS_TXF_BATCHID
    ,NULL AS UPD_PROC_NAME
    ,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  VOL_Q99667
LEFT  JOIN VOL_UNIQ_SUBR_PACK
ON    VOL_Q99667.PRI_ACCT_ID = VOL_UNIQ_SUBR_PACK.PRI_ACCT_ID
AND   VOL_Q99667.INVC_TYPE_CODE = VOL_UNIQ_SUBR_PACK.BILL_TYPE
AND   VOL_Q99667.PACK_MAIN_CODE = VOL_UNIQ_SUBR_PACK.PACK_CD
LEFT  JOIN VOL_UNIQ_SUBR_BILL
ON    VOL_Q99667.PRI_ACCT_ID = VOL_UNIQ_SUBR_BILL.PRI_ACCT_ID
AND   VOL_Q99667.INVC_TYPE_CODE = VOL_UNIQ_SUBR_BILL.BILL_TYPE
AND   VOL_Q99667.PACK_MAIN_CODE = VOL_UNIQ_SUBR_BILL.PACK_CD
;

-- Insert Corporate header record
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      MNTH_ID
      ,ID_NUMB
      ,CUST_NUMB
      ,CUST_TITL
      ,CUST_FRST_NAME
      ,CUST_LAST_NAME
      ,INVC_TYPE_CODE
      ,INVC_TYPE_DESC
      ,GRUP_CODE
      ,GRUP_NAME
      ,SEGM_CODE
      ,SEGM_NAME
      ,BUSS_TYPE_CODE
      ,BUSS_TYPE_NAME
      ,PACK_TYPE_GRUP
      ,PACK_TYPE_DESC
      ,PACK_MAIN_CODE
      ,PACK_DESC
      ,ISSU_ORG_PARTY_ID
      ,UNIQ_SUBR_NUMB
      ,UNIQ_INVC_NUMB
      ,ACTL_PRCE_VO
      ,AMNT_SMS
      ,AMNT_MMS
      ,AMNT_GPRS
      ,AMNT_OTHER_VAS
      ,AMNT_ALL_ACTL
      ,AMNT_CAT_001
      ,AMNT_CAT_009
      ,AMNT_TOT_007
      ,AMNT_TOT_008
      ,AMNT_PLUS
      ,AMNT_004
      ,AMNT_IDD
      ,AMNT_IR_120
      ,MNTH_FEE_AMNT
      ,FIX_PMNT_AMNT
      ,ALL_SLED_TOTL_AMNT
      ,MBIL_LES_AMNT
      ,ALL_SLED_TOTL_AMNT_BEF_VAT
      ,MOU_OUTG_ONNET_VOICE_INGROUP
      ,MOU_OUTG_ONNET_VOICE_OFFGROUP
      ,MOU_OUTG_OFFNET_VOICE_OTHERS
      ,MOU_OUTG_OFFNET_VOICE_AIS
      ,MOU_OUTG_OFFNET_VOICE_TRUE
      ,MOU_INCM_ONNET_VOICE_INGROUP
      ,MOU_INCM_ONNET_VOICE_OFFGROUP
      ,MOU_INCM_OFFNET_VOICE_OTHERS
      ,MOU_INCM_OFFNET_VOICE_AIS
      ,MOU_INCM_OFFNET_VOICE_TRUE
      ,MOU_FREE_VO
      ,MOU_CHRG_VO
      ,MOU_CAT_001
      ,MOU_CAT_009
      ,MOU_TOT_007
      ,MOU_TOT_008
      ,MOU_PLUS
      ,MOU_004
      ,MOU_IDD
      ,MOU_IR_120
      ,NCALL_SMS_OUTG_ONNET_INGROUP
      ,NCALL_SMS_OUTG_ONNET_OFFGROUP
      ,NCALL_SMS_OUTG_OFFNET_OTHERS
      ,NCALL_SMS_OUTG_OFFNET_AIS
      ,NCALL_SMS_OUTG_OFFNET_TRUE
      ,NCALL_SMS_INCM_ONNET_INGROUP
      ,NCALL_SMS_INCM_ONNET_OFFGROUP
      ,NCALL_SMS_INCM_OFFNET_OTHERS
      ,NCALL_SMS_INCM_OFFNET_AIS
      ,NCALL_SMS_INCM_OFFNET_TRUE
      ,NCALL_MMS_OUTG_ONNET_INGROUP
      ,NCALL_MMS_OUTG_ONNET_OFFGROUP
      ,NCALL_MMS_INCM_ONNET_INGROUP
      ,NCALL_MMS_INCM_ONNET_OFFGROUP
      ,MDKBY_MMS_OUTG_ONNET_INGROUP
      ,MDKBY_MMS_OUTG_ONNET_OFFGROUP
      ,MDKBY_MMS_INCM_ONNET_INGROUP
      ,MDKBY_MMS_INCM_ONNET_OFFGROUP
      ,KBY_GPRS_OUTG_ONNET_INGROUP
      ,KBY_GPRS_OUTG_ONNET_OFFGROUP
      ,MOU_GPRS_OUTG_ONNET_INGROUP
      ,MOU_GPRS_OUTG_ONNET_OFFGROUP
      ,NCALL_ISMS
      ,AMNT_ISMS
      ,NCALL_IMMS
      ,AMNT_IMMS
      ,NCALL_3GPRS_850
      ,AMNT_3GPRS_850
      ,KBY_3GPRS_850
      ,MOU_3GPRS_850
      ,NCALL_3GPRS_2100
      ,AMNT_3GPRS_2100
      ,KBY_3GPRS_2100
      ,MOU_3GPRS_2100
      ,NCALL_4G
      ,AMNT_4G
      ,KBY_4G
      ,MOU_4G
      ,NCALL_MMS_OUTG_OFFNET
      ,NCALL_MMS_INCM_OFFNET
      ,MDKBY_MMS_OUTG_OFFNET
      ,KBYTE_MMS_INCM_OFF
      ,NCALL_4G_1800
      ,AMNT_4G_1800
      ,KBY_4G_1800
      ,MOU_4G_1800
      ,NCALL_4G_2100
      ,AMNT_4G_2100
      ,KBY_4G_2100
      ,MOU_4G_2100
      ,NCALL_4G_2300
      ,AMNT_4G_2300
      ,KBY_4G_2300
      ,MOU_4G_2300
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
SELECT ${MONTH_ID}
      ,VOL_Q99667.ID_NUMB
      ,VOL_Q99667.PRI_ACCT_ID
      ,VOL_Q99667.CUST_TITL
      ,VOL_Q99667.CUST_FRST_NAME
      ,VOL_Q99667.CUST_LAST_NAME
      ,VOL_Q99667.INVC_TYPE_CODE
      ,VOL_Q99667.INVC_TYPE_DESC
      ,VOL_Q99667.GRUP_CODE
      ,VOL_Q99667.GRUP_NAME
      ,VOL_Q99667.SEGM_CODE
      ,VOL_Q99667.SEGM_NAME
      ,VOL_Q99667.BUSS_TYPE_CODE
      ,VOL_Q99667.BUSS_TYPE_NAME
      ,VOL_Q99667.PACK_TYPE_GRUP
      ,VOL_Q99667.PACK_TYPE_DESC
      ,VOL_Q99667.PACK_MAIN_CODE
      ,VOL_Q99667.PACK_DESC
      ,VOL_Q99667.COMP_CD
      ,0 AS UNIQ_SUBR_NUMB
      ,COALESCE(VOL_UNIQ_SUBR_BILL.NO_SURB_IN_BILL,0) AS UNIQ_INVC_NUMB
      ,0 AS ACTL_PRCE_VO
      ,0 AS AMNT_SMS
      ,0 AS AMNT_MMS
      ,0 AS AMNT_GPRS
      ,0 AS AMNT_OTHER_VAS
      ,0 AS AMNT_ALL_ACTL
      ,0 AS AMNT_CAT_001
      ,0 AS AMNT_CAT_009
      ,0 AS AMNT_TOT_007
      ,0 AS AMNT_TOT_008
      ,0 AS AMNT_PLUS
      ,0 AS AMNT_004
      ,0 AS AMNT_IDD
      ,0 AS AMNT_IR_120
      ,0 AS MNTH_FEE_AMNT
      ,0 AS FIX_PMNT_AMNT
      ,COALESCE(VOL_UNIQ_SUBR_PACK.BILLING_AMNT2,0) AS ALL_SLED_TOTL_AMNT
      ,0 AS MBIL_LES_AMNT
      ,COALESCE(VOL_UNIQ_SUBR_PACK.BILLING_AMNT2,0) - COALESCE(VOL_UNIQ_SUBR_PACK.SLED_TAX_AMNT2,0) AS ALL_SLED_TOTL_AMNT_BEF_VAT
      ,0 AS MOU_OUTG_ONNET_VOICE_INGROUP
      ,0 AS MOU_OUTG_ONNET_VOICE_OFFGROUP
      ,0 AS MOU_OUTG_OFFNET_VOICE_OTHERS
      ,0 AS MOU_OUTG_OFFNET_VOICE_AIS
      ,0 AS MOU_OUTG_OFFNET_VOICE_TRUE
      ,0 AS MOU_INCM_ONNET_VOICE_INGROUP
      ,0 AS MOU_INCM_ONNET_VOICE_OFFGROUP
      ,0 AS MOU_INCM_OFFNET_VOICE_OTHERS
      ,0 AS MOU_INCM_OFFNET_VOICE_AIS
      ,0 AS MOU_INCM_OFFNET_VOICE_TRUE
      ,0 AS MOU_FREE_VO
      ,0 AS MOU_CHRG_VO
      ,0 AS MOU_CAT_001
      ,0 AS MOU_CAT_009
      ,0 AS MOU_TOT_007
      ,0 AS MOU_TOT_008
      ,0 AS MOU_PLUS
      ,0 AS MOU_004
      ,0 AS MOU_IDD
      ,0 AS MOU_IR_120
      ,0 AS NCALL_SMS_OUTG_ONNET_INGROUP
      ,0 AS NCALL_SMS_OUTG_ONNET_OFFGROUP
      ,0 AS NCALL_SMS_OUTG_OFFNET_OTHERS
      ,0 AS NCALL_SMS_OUTG_OFFNET_AIS
      ,0 AS NCALL_SMS_OUTG_OFFNET_TRUE
      ,0 AS NCALL_SMS_INCM_ONNET_INGROUP
      ,0 AS NCALL_SMS_INCM_ONNET_OFFGROUP
      ,0 AS NCALL_SMS_INCM_OFFNET_OTHERS
      ,0 AS NCALL_SMS_INCM_OFFNET_AIS
      ,0 AS NCALL_SMS_INCM_OFFNET_TRUE
      ,0 AS NCALL_MMS_OUTG_ONNET_INGROUP
      ,0 AS NCALL_MMS_OUTG_ONNET_OFFGROUP
      ,0 AS NCALL_MMS_INCM_ONNET_INGROUP
      ,0 AS NCALL_MMS_INCM_ONNET_OFFGROUP
      ,0 AS MDKBY_MMS_OUTG_ONNET_INGROUP
      ,0 AS MDKBY_MMS_OUTG_ONNET_OFFGROUP
      ,0 AS MDKBY_MMS_INCM_ONNET_INGROUP
      ,0 AS MDKBY_MMS_INCM_ONNET_OFFGROUP
      ,0 AS KBY_GPRS_OUTG_ONNET_INGROUP
      ,0 AS KBY_GPRS_OUTG_ONNET_OFFGROUP
      ,0 AS MOU_GPRS_OUTG_ONNET_INGROUP
      ,0 AS MOU_GPRS_OUTG_ONNET_OFFGROUP
      ,0 AS NCALL_ISMS
      ,0 AS AMNT_ISMS
      ,0 AS NCALL_IMMS
      ,0 AS AMNT_IMMS
      ,0 AS NCALL_3GPRS_850
      ,0 AS AMNT_3GPRS_850
      ,0 AS KBY_3GPRS_850
      ,0 AS MOU_3GPRS_850
      ,0 AS NCALL_3GPRS_2100
      ,0 AS AMNT_3GPRS_2100
      ,0 AS KBY_3GPRS_2100
      ,0 AS MOU_3GPRS_2100
      ,0 AS NCALL_4G
      ,0 AS AMNT_4G
      ,0 AS KBY_4G
      ,0 AS MOU_4G
      ,0 AS NCALL_MMS_OUTG_OFFNET
      ,0 AS NCALL_MMS_INCM_OFFNET
      ,0 AS MDKBY_MMS_OUTG_OFFNET
      ,0 AS KBYTE_MMS_INCM_OFF
      ,0 AS NCALL_4G_1800
      ,0 AS AMNT_4G_1800
      ,0 AS KBY_4G_1800
      ,0 AS MOU_4G_1800
      ,0 AS NCALL_4G_2100
      ,0 AS AMNT_4G_2100
      ,0 AS KBY_4G_2100
      ,0 AS MOU_4G_2100
      ,0 AS NCALL_4G_2300
      ,0 AS AMNT_4G_2300
      ,0 AS KBY_4G_2300
      ,0 AS MOU_4G_2300
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  VOL_Q99667
LEFT  JOIN VOL_UNIQ_SUBR_PACK
ON    VOL_Q99667.PRI_ACCT_ID = VOL_UNIQ_SUBR_PACK.PRI_ACCT_ID
AND   VOL_Q99667.INVC_TYPE_CODE = VOL_UNIQ_SUBR_PACK.BILL_TYPE
AND   VOL_Q99667.PACK_MAIN_CODE = VOL_UNIQ_SUBR_PACK.PACK_CD
LEFT  JOIN VOL_UNIQ_SUBR_BILL
ON    VOL_Q99667.PRI_ACCT_ID = VOL_UNIQ_SUBR_BILL.PRI_ACCT_ID
AND   VOL_Q99667.INVC_TYPE_CODE = VOL_UNIQ_SUBR_BILL.BILL_TYPE
AND   VOL_Q99667.PACK_MAIN_CODE = VOL_UNIQ_SUBR_BILL.PACK_CD
WHERE VOL_Q99667.INVC_TYPE_CODE <> '2'
LIMIT 1 OVER(PARTITION BY VOL_Q99667.PRI_ACCT_ID ORDER BY VOL_UNIQ_SUBR_PACK.UNIQ_SUBR_PACK DESC, VOL_Q99667.PACK_MAIN_CODE DESC)
--QUALIFY ROW_NUMBER() OVER (PARTITION BY VOL_Q99667.PRI_ACCT_ID ORDER BY VOL_UNIQ_SUBR_PACK.UNIQ_SUBR_PACK DESC, VOL_Q99667.PACK_MAIN_CODE DESC) = 1
;

DELETE FROM ${DB_AGG}.OB_CORP_USG_REVN
WHERE MNTH_ID = ${MONTH_ID};

