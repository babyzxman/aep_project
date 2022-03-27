-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_CLSTR_MNTH_OTHR_VAL_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTA.FCT_MNTH_REVN
--                : DTPVTA.MAST_DMS_PRTNR_INFO 
--                : DTPVTA.MAST_DMS_PRTNR_HRCY
--                : DTPVTA.SBSCRPN_LOGIC
--                : DTPVTA.MNTH_SNP_SBSCRPN_PRP
--                : DTPVTA.MNTH_SNP_SBSCRPN_PRP
--                : DTPVTA.SNP_MNTH_SUBR_PROFL 
--                : DTPVTA.DIM_SUBR_PROFL 
--                : DTPVTA.SNP_DAIL_SUBR_LOCN
--                : DTPVTA.MAPP_SBSCRPN_STAT_RSN  
--                : DTPVTA.DIM_SWTCH_ON_RSN 
--                : DTPVTA.DIM_SWTCH_OFF_RSN
--                : DTPVTA.SNP_MNTH_SLNT
--                : DTPVTA.DIM_SPCL_SIM 
--                : DTPVTO.DIM_CCB_CS_SNRS_PCN
--                : DTPVTO.DIM_CCB_CS_SNRT 				
--                : DTPVTO.DIM_CCB_CS_SWON_ANLS
-- Target table   : DTPVTA.CLSTR_MNTH_OTHR_VAL
--                
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 22-01-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

--------------------------------------
-- CHECK DATA END OF LAST MONTH EXIST
--------------------------------------
SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('ERR: THERE ARE NOT DATA THAT MATCH WITH BUSINESSDATE IN FCT_MNTH_REVN TABLE.') END
FROM
(
SELECT A.MNTH_ID
FROM  ${DB_AGG}.FCT_MNTH_REVN  A
WHERE A.MNTH_ID =  ${MONTH_ID}
LIMIT 1
) DUP;

--------------------------------------
-- Master DMS Channel
--------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_DMS_PRTNR
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT 
       A.PRTNR_ID
      ,COALESCE(A.PRTNR_CHNL_SUB_TYPE,'Other') AS PRTNR_CHNL_SUB_TYPE
      ,B.DTR_CD
FROM  ${DB_AGG}.MAST_DMS_PRTNR_INFO AS A
LEFT  JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS B
ON    A.PRTNR_ID = B.PRTNR_ID
SEGMENTED BY HASH (PRTNR_ID) ALL NODES;

--------------------------------------
-- PO2PP for Inflow
--------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_PO2PP
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT SUBR_ID
FROM  ${DB_AGG}.SBSCRPN_LOGIC
WHERE CURR_SBSCRPN_ID IN (
                            SELECT SBSCRPN_ID
                            FROM  ${DB_AGG}.MNTH_SNP_SBSCRPN_PRP
                            WHERE MNTH_ID  = CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-1),'YYYYMM') AS INTEGER)
                            AND   CAST(TO_CHAR(SWON_DT,'YYYYMM') AS INT) =  MNTH_ID
                            AND   SWON_RSN_NM  =  'เปิดจาก Postpaid to Prepaid'
                         )
SEGMENTED BY HASH (SUBR_ID) ALL NODES;
--------------------------------------
-- PP2PO for Outflow
--------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_PP2PO
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT SUBR_ID
FROM  ${DB_AGG}.SBSCRPN_LOGIC
WHERE CURR_SBSCRPN_ID IN (
                            SELECT SBSCRPN_ID
                            FROM  ${DB_AGG}.MNTH_SNP_SBSCRPN_PRP
                            WHERE MNTH_ID  =  ${MONTH_ID}
                            AND   CAST(TO_CHAR(SWOF_DT,'YYYYMM') AS INT) =  MNTH_ID
                            AND   TRIM(SBSCRPN_CLASS_NM)  NOT IN  ( 'STAFF'  )
                            AND   TRIM(SWOF_RSN_NM) IN ( 'ปิดแบบ Prepaid to Postpaid'  )
                          ) 
SEGMENTED BY HASH (SUBR_ID) ALL NODES;

--------------------------------------
-- GROSS ADD --
--------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_CLSTR_MNTH_OTHR
 ON COMMIT PRESERVE ROWS AS
SELECT ${MONTH_ID} AS MNTH_ID
      ,PROFL.SUBR_ID
      ,CASE WHEN COALESCE(SWTCH_ON_RSN.SWTCH_ON_RSN_GRP,'#') = 'Port in switch on' 
            THEN --COALESCE(LOCN.SWON_PROVNC_CD,'-1')
                 CASE WHEN COALESCE(LOCN.SWON_PROVNC_CD,'-1') <> '-1' THEN LOCN.SWON_PROVNC_CD
                      WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_PROVNC_CD
                      WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_PROVNC_CD
                      WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_PROVNC_CD
                 END
            ELSE CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                      THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_PROVNC_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_PROVNC_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_PROVNC_CD
                            END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                      THEN --COALESCE(LOCN.SIM_PROVNC_CD,'-1')/*2015-03-27 Van location concept change*/
                           CASE WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
                                WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_PROVNC_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_PROVNC_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_PROVNC_CD
                           END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                      THEN CASE WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1'
                                THEN LOCN.SIM_PROVNC_CD
                                ELSE COALESCE(LOCN.SWON_PROVNC_CD,'-1')                                                   
                           END
                      ELSE '-1' 
                 END
       END AS PROVNC_CD
      ,CASE WHEN COALESCE(SWTCH_ON_RSN.SWTCH_ON_RSN_GRP,'#') = 'Port in switch on' 
            THEN --COALESCE(LOCN.SWON_AMPHUR_CD,'-1')
                 CASE WHEN COALESCE(LOCN.SWON_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SWON_AMPHUR_CD
                      WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_AMPHUR_CD
                      WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_AMPHUR_CD
                      WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_AMPHUR_CD
                 END                  
            ELSE CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                      THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_AMPHUR_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_AMPHUR_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_AMPHUR_CD
                           END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                      THEN --COALESCE(LOCN.SIM_AMPHUR_CD,'-1')/*2015-03-27 Van location concept change*/
                           CASE WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
                                WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_AMPHUR_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_AMPHUR_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_AMPHUR_CD
                           END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                      THEN CASE WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
                                ELSE COALESCE(LOCN.SWON_AMPHUR_CD,'-1')                                                   
                           END
                      ELSE '-1' 
                 END
       END AS AMPHUR_CD
      ,CASE WHEN COALESCE(SWTCH_ON_RSN.SWTCH_ON_RSN_GRP,'#') = 'Port in switch on' 
            THEN --COALESCE(LOCN.SWON_TMBN_CD,'-1')
                 CASE WHEN COALESCE(LOCN.SWON_TMBN_CD,'-1') <> '-1' THEN LOCN.SWON_TMBN_CD
                      WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_TMBN_CD
                      WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_TMBN_CD
                      WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_TMBN_CD
                 END
            ELSE CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                      THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_TMBN_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_TMBN_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_TMBN_CD
                           END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                      THEN --COALESCE(LOCN.SIM_TMBN_CD,'-1')/*2015-03-27 Van location concept change*/
                           CASE WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
                                WHEN LOCN.FRST_USG_DT IS NOT NULL THEN LOCN.FRST_USG_TMBN_CD
                                WHEN LOCN.ACCT_TYPE_CD = 1 THEN LOCN.L4W_TMBN_CD
                                WHEN LOCN.ACCT_TYPE_CD = 0 THEN LOCN.L1W_TMBN_CD
                           END
                      WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                      THEN CASE WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
                                ELSE COALESCE(LOCN.SWON_TMBN_CD,'-1')                                                   
                           END
                      ELSE '-1' 
                 END
       END AS TMBN_CD
      ,PROFL.ACCT_TYPE_CD
      ,PROFL.ACCT_CLASS_CD
      ,PROFL.COMP_CD
      ,CASE WHEN ZEROIFNULL(CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 45       -- dtac migrate to TriNet
                                 THEN CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C') THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1
                                           ELSE PROFL.DT - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1 
                                      END
                                 ELSE CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C') THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(PROFL.SWTCH_ON_DT AS DATE) + 1
                                           ELSE PROFL.DT - CAST(PROFL.SWTCH_ON_DT AS DATE) + 1 
                                      END
                            END) <= 90
            THEN 'Newbies' ELSE 'Existing' 
       END AS AOU_SEG
      ,COALESCE(LOCN.DMS_PRTNR_ID,LOCN.SWON_LOCN_PRTNR_ID) AS PRTNR_ID
      ,DIM_PROFL.FIRST_SWTCH_ON_RSN_CD AS SWTCH_ON_RSN_CD
      ,CAST(NULL AS VARCHAR(10)) AS SWTCH_OFF_RSN_CD
      ,CASE WHEN PO2PP.SUBR_ID IS NOT NULL THEN 'Post2Pre'
            WHEN SWTCH_ON_RSN.SWTCH_ON_RSN_GRP = 'Port in switch on' THEN 'MNP Port-in'
           /*WHEN    (DIM_PROFL.FIRST_SWTCH_ON_DT BETWEEN ADD_MONTHS(DATE'${START_OF_MONTH}',-1) AND DATE'${START_OF_MONTH}' - INTERVAL '1' DAY 
            AND DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10' )) --Special SIM
          OR (DIM_PROFL.SIM_SPCL_TYPE_CD IN ( 'B06','B07','B08','B09','B10' )
            AND SPCL.FRST_RFLL_DATE BETWEEN ADD_MONTHS(DATE'${START_OF_MONTH}',-1) AND DATE'${START_OF_MONTH}' - INTERVAL '1' DAY) THEN*/
            ELSE 'Normal Switch On'
       END  INFLOW_TYPE
      ,CAST(NULL AS VARCHAR(100))   AS OUTFLOW_TYPE
      ,LOCN.SIM_SPCL_TYPE_CD
      ,CAST(0 AS DECIMAL(20,4))    AS PO_GROSS_ADD_VLUE
      ,CAST(0 AS DECIMAL(20,4))    AS PO_CHRN_VLUE
      ,CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107  AS PP_GROSS_ADD_VLUE
      ,CAST(0 AS DECIMAL(20,4))    AS PP_CHRN_VLUE
FROM  ${DB_AGG}.SNP_MNTH_SUBR_PROFL AS PROFL
INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DIM_PROFL
ON    PROFL.SUBR_ID = DIM_PROFL.SUBR_ID
LEFT  JOIN ${DB_AGG}.DIM_SWTCH_ON_RSN AS SWTCH_ON_RSN
ON    DIM_PROFL.FIRST_SWTCH_ON_RSN_CD = SWTCH_ON_RSN.SWTCH_ON_RSN_CD
LEFT  JOIN ${DB_AGG}.FCT_MNTH_REVN AS REVN
ON    PROFL.SUBR_ID = REVN.SUBR_ID
AND   REVN.MNTH_ID = ${MONTH_ID}
LEFT  JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS LOCN
ON    PROFL.SUBR_ID = LOCN.SUBR_ID
AND   LOCN.DT = ADD_MONTHS(DATE '${MONTH_LDATE}',-1) -- End of previous month
LEFT  JOIN --${DB_AGG}.MAPP_SBSCRPN_STAT_RSN 
(
SELECT SNRS.SWON_RESN_CODE AS SBSCRPN_STAT_RSN_CD
      ,SNRS.SNRS_DESC AS SBSCRPN_STAT_RSN_NM
      ,0 AS SBSCRPN_STAT_RSN_CLASS_CD
      ,'Switch On'     AS SBSCRPN_STAT_RSN_CLASS_NM
      ,SNRS.SWON_RESN_TYPE AS SBSCRPN_STAT_RSN_TYPE_CD
      ,SNRT.SNRT_DESC  AS SBSCRPN_STAT_RSN_TYPE_NM
      ,SNRS.ANLS_CODE  AS SBSCRPN_STAT_RSN_ANLS_CD
      ,ANLS.ANLS_DESC  AS SBSCRPN_STAT_RSN_ANLS_NM
      ,ANLS.SALE_FLAG  AS SBSCRPN_STAT_RSN_ANLS_GRP_CD
      ,CASE WHEN (ANLS.SALE_FLAG = 0::FLOAT) THEN 'NON SALE'::VARCHAR(8) ELSE 'SALE'::VARCHAR(4) END AS SBSCRPN_STAT_RSN_ANLS_GRP_NM
FROM  ${DB_ODS}.DIM_CCB_CS_SNRS_PCN AS SNRS		
LEFT  JOIN ${DB_ODS}.DIM_CCB_CS_SNRT SNRT				
ON    SNRS.SWON_RESN_TYPE = SNRT.SWON_RESN_TYPE   
AND   SNRS.FILE_DATE = SNRT.FILE_DATE 
LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SWON_ANLS AS ANLS
ON    SNRS.ANLS_CODE = ANLS.ANLS_CODE
AND   SNRS.FILE_DATE = ANLS.FILE_DATE 
WHERE SNRS.FILE_DATE = DATE '${MONTH_LDATE}' 
) AS STAT_RSN
ON    PROFL.SWTCH_ON_RSN_CD = STAT_RSN.SBSCRPN_STAT_RSN_CD

LEFT  JOIN VOL_DMS_PRTNR PRTN
ON    PRTN.PRTNR_ID = LOCN.DMS_PRTNR_ID
LEFT  JOIN VOL_DMS_PRTNR PRTN2
ON    PRTN2.PRTNR_ID = LOCN.SWON_LOCN_PRTNR_ID
LEFT  JOIN ${DB_AGG}.DIM_SPCL_SIM SPCL
ON    LOCN.CURR_SBSCRPN_ID = COALESCE(SPCL.SBSCRPN_ID,SPCL.NEW_SBSCRPN_ID)
LEFT  JOIN VOL_PO2PP PO2PP
ON    PROFL.SUBR_ID = PO2PP.SUBR_ID
WHERE PROFL.MNTH_ID = CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-1),'YYYYMM') AS INTEGER)
AND   (
       (CAST(DIM_PROFL.FIRST_SWTCH_ON_DT AS DATE) BETWEEN ADD_MONTHS(DATE'${MONTH_FDATE}',-1) AND ADD_MONTHS(DATE'${MONTH_LDATE}',-1) -- Prev month
    AND DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10' )) --Special SIM
    OR (DIM_PROFL.SIM_SPCL_TYPE_CD IN ( 'B06','B07','B08','B09','B10' )
    AND SPCL.FRST_RFLL_DATE BETWEEN ADD_MONTHS(DATE'${MONTH_FDATE}',-1) AND ADD_MONTHS(DATE'${MONTH_LDATE}',-1)) -- Prev month
    /*OR (SWTCH_ON_RSN.SWTCH_ON_RSN_DESC = 'เปิดจาก Postpaid to Prepaid' -- Post-to-Pre
    AND PROFL.SWTCH_ON_DT BETWEEN ADD_MONTHS(DATE'${MONTH_FDATE}',-1) AND DATE'${MONTH_FDATE}' - INTERVAL '1' DAY)*/ 
    OR  PO2PP.SUBR_ID IS NOT NULL
      )
AND   PROFL.ACCT_TYPE_CD = 0                  -- Prepaid
AND   PROFL.SBSCRPN_CLASS_CD NOT IN ('S','V') -- S:STAFF, V:VIP
AND   PROFL.SUBR_PROFL_TYPE = 'EOM'           -- End of month
/*AND   (SWTCH_ON_RSN.SWTCH_ON_RSN_CAT = 'SALE'
      OR SWTCH_ON_RSN.SWTCH_ON_RSN_GRP = 'Port in switch on'
      OR SWTCH_ON_RSN.SWTCH_ON_RSN_DESC = 'เปิดจาก Postpaid to Prepaid')*/
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
SEGMENTED BY HASH (SUBR_ID) ALL NODES;


--------------------------------------
-- CHURN --
--------------------------------------
INSERT INTO VOL_CLSTR_MNTH_OTHR
(      
       MNTH_ID
      ,SUBR_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,COMP_CD
      ,AOU_SEG
      ,PRTNR_ID
      ,SWTCH_ON_RSN_CD
      ,SWTCH_OFF_RSN_CD
      ,INFLOW_TYPE
      ,OUTFLOW_TYPE
      ,SIM_SPCL_TYPE_CD
      ,PO_GROSS_ADD_VLUE
      ,PO_CHRN_VLUE
      ,PP_GROSS_ADD_VLUE
      ,PP_CHRN_VLUE
)
SELECT ${MONTH_ID} AS MNTH_ID
      ,SUBR_CHURN.SUBR_ID
      ,CASE WHEN CAST(TRIM(LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN LOCN.L4W_PROVNC_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
            WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
            ELSE LOCN.L4W_PROVNC_CD END AS PROVNC_CD
      ,CASE WHEN CAST(TRIM(LOCN.L4W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L4W_AMPHUR_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
            WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
            ELSE LOCN.L4W_AMPHUR_CD END AS AMPHUR_CD
      ,CASE WHEN CAST(TRIM(LOCN.L4W_TMBN_CD) AS INT) > 0 THEN LOCN.L4W_TMBN_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
            WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
            ELSE LOCN.L4W_TMBN_CD END AS TMBN_CD
      ,LOCN.ACCT_TYPE_CD
      ,LOCN.ACCT_CLASS_CD
      ,LOCN.COMP_CD
      ,CASE WHEN ZEROIFNULL(CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 45       -- dtac migrate to TriNet
                                 THEN CASE WHEN LOCN.CCB_STAT_CD IN ('O', 'C')
                                           THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1
                                           ELSE LOCN.DT - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1 
                                      END
                                 ELSE CASE WHEN LOCN.CCB_STAT_CD IN ('O', 'C')
                                           THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.SWTCH_ON_DT AS DATE) + 1
                                           ELSE LOCN.DT - CAST(LOCN.SWTCH_ON_DT AS DATE) + 1 
                                      END
                             END) <= 90
            THEN 'Newbies' ELSE 'Existing' 
       END AS AOU_SEG
      ,COALESCE(LOCN.DMS_PRTNR_ID,LOCN.SWON_LOCN_PRTNR_ID)      AS PRTNR_ID
      ,NULL SWTCH_ON_RSN_CD
      ,LOCN.SWTCH_OFF_RSN_CD
      ,NULL INFLOW_TYPE
      ,SUBR_CHURN.OUTFLOW_TYPE
      ,LOCN.SIM_SPCL_TYPE_CD
      ,0 PO_GROSS_ADD_VLUE
      ,0 PO_CHRN_VLUE
      ,0 PP_GROSS_ADD_VLUE
      ,CAST(SUM(SUBR_CHURN.PP_CHRN_VLUE) AS DECIMAL(20,4)) AS PP_CHRN_VLUE
FROM  
(
-- Active Silient and Swith-Off
SELECT PROFL.SUBR_ID
      ,CASE WHEN PROFL.CCB_STAT_CD IN ('S','A')
                 AND CAST(DIM_PROFL.FIRST_SWTCH_ON_DT AS DATE)  < DATE'${MONTH_FDATE}' 
                 AND (CASE WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL 
                           THEN CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
                                     THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                               THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                               WHEN SPCL.FRST_RFLL_DATE IS NULL 
											   THEN 0
                                               WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
                                               THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SPCL.FRST_RFLL_DATE
                                               ELSE CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                          END
                                     ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                               THEN PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                               WHEN SPCL.FRST_RFLL_DATE IS NULL 
                                               THEN 0
                                               WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
                                               THEN PROFL.DT - SPCL.FRST_RFLL_DATE
                                               ELSE PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                          END
                                END
                           WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
                           THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                     THEN (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                                     WHEN SPCL.FRST_RFLL_DATE IS NULL 
                                     THEN 0
                                     ELSE (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1
                                END
                           ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                     THEN (PROFL.DT - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                                     WHEN SPCL.FRST_RFLL_DATE IS NULL THEN 0
                                     ELSE (PROFL.DT - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1 
                                END
                                   
                      END) BETWEEN 31 AND 60 
            THEN 'Active Silent'
            WHEN SWTCH_OFF_RSN.SWTCH_OFF_RSN_SRC_CD IN ('5002', '5004', '5001', '5003') 
            THEN 'MNP Port-Out'
            --WHEN SWTCH_OFF_RSN.SWTCH_OFF_RSN_CAT = 'CHURN' THEN
            ELSE 'Switchoff'
       END OUTFLOW_TYPE
      ,CAST(CASE WHEN (CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 
                 THEN (CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) /
                      SUM(CASE WHEN (CAST(COALESCE((REVN.REVN_USG_PRP),0) + COALESCE((REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 THEN 1 ELSE 0 END) 
                 ELSE 0 
            END AS DECIMAL(18,4)) AS PP_CHRN_VLUE
FROM  ${DB_AGG}.SNP_MNTH_SUBR_PROFL AS PROFL
INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DIM_PROFL
ON    PROFL.SUBR_ID = DIM_PROFL.SUBR_ID
LEFT  JOIN ${DB_AGG}.DIM_SWTCH_OFF_RSN AS SWTCH_OFF_RSN
ON    DIM_PROFL.SWTCH_OFF_RSN_CD = SWTCH_OFF_RSN.SWTCH_OFF_RSN_CD
LEFT  JOIN ${DB_AGG}.FCT_MNTH_REVN AS REVN
ON    PROFL.SUBR_ID = REVN.SUBR_ID
AND   REVN.MNTH_ID BETWEEN CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-3),'YYYYMM') AS INTEGER)
                   AND CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-1),'YYYYMM') AS INTEGER)
LEFT  JOIN ${DB_AGG}.SNP_MNTH_SLNT SLNT
ON    PROFL.SUBR_ID = SLNT.SUBR_ID
AND   PROFL.MNTH_ID = SLNT.MNTH_ID
LEFT  JOIN ${DB_AGG}.DIM_SPCL_SIM SPCL
ON    PROFL.CURR_SBSCRPN_ID = COALESCE(SPCL.SBSCRPN_ID,SPCL.NEW_SBSCRPN_ID)
WHERE PROFL.MNTH_ID = ${MONTH_ID}
AND   PROFL.ACCT_TYPE_CD = 0     -- Prepaid
AND   PROFL.SBSCRPN_CLASS_CD NOT IN ( 'S','V') -- S:STAFF, V:VIP
AND   PROFL.SUBR_PROFL_TYPE = 'EOM'  -- End of month
AND   (
        ( PROFL.CCB_STAT_CD IN ('S','A')
          AND CAST(DIM_PROFL.FIRST_SWTCH_ON_DT AS DATE)  < DATE'${MONTH_FDATE}' 
          AND (CASE WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL 
                    THEN CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
                              THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                        THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                        WHEN SPCL.FRST_RFLL_DATE IS NULL 
				        THEN 0
                                        WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
                                        THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SPCL.FRST_RFLL_DATE
                                        ELSE CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                   END
                              ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                                        THEN PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                        WHEN SPCL.FRST_RFLL_DATE IS NULL 
                                        THEN 0
                                        WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
                                        THEN PROFL.DT - SPCL.FRST_RFLL_DATE
                                        ELSE PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                   END
                         END
                    WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
                    THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                              THEN (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                              WHEN SPCL.FRST_RFLL_DATE IS NULL 
                              THEN 0
                              ELSE (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1
                         END
                    ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
                              THEN (PROFL.DT - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                              WHEN SPCL.FRST_RFLL_DATE IS NULL THEN 0
                              ELSE (PROFL.DT - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1 
                         END
                            
               END) BETWEEN 31 AND 60 
        ) -- Active Silent
      OR
        ( CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE)  BETWEEN DATE'${MONTH_FDATE}' AND DATE'${MONTH_LDATE}'
          AND CAST(DIM_PROFL.FIRST_SWTCH_ON_DT AS DATE) < DATE'${MONTH_FDATE}'
          AND (CASE WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL 
		    THEN CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
		              THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
			                THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                        WHEN SPCL.FRST_RFLL_DATE IS NULL 
				        THEN 61
                                        WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
					THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SPCL.FRST_RFLL_DATE
                                        ELSE CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                   END
                              ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
				        THEN PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                        WHEN SPCL.FRST_RFLL_DATE IS NULL 
				        THEN 61
                                        WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT < SPCL.FRST_RFLL_DATE 
				        THEN PROFL.DT - SPCL.FRST_RFLL_DATE
                                        ELSE PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                                   END
                         END
                    WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
		    THEN CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
		              THEN (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                              WHEN SPCL.FRST_RFLL_DATE IS NULL 
			      THEN 61
                              ELSE (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1 
                         END
                    ELSE CASE WHEN DIM_PROFL.SIM_SPCL_TYPE_CD NOT IN ( 'B06','B07','B08','B09','B10'  ) 
		              THEN (PROFL.DT - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
                              WHEN SPCL.FRST_RFLL_DATE IS NULL 
			      THEN 61
                              ELSE (PROFL.DT - CAST(SPCL.FRST_RFLL_DATE AS DATE) ) + 1 
                         END
              END) <= 60
        ) -- Switch off this month
 )
GROUP BY 1,2

UNION ALL

-- Pre to Post
SELECT PROFL.SUBR_ID
      ,'Pre2Post' OUTFLOW_TYPE
      ,CAST(CASE WHEN (CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 
                 THEN (CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) /
		      SUM(CASE WHEN (CAST(COALESCE((REVN.REVN_USG_PRP),0) + COALESCE((REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 THEN 1 ELSE 0 END) 
                 ELSE 0 
            END AS DECIMAL(18,4)) AS PP_CHRN_VLUE
FROM  ${DB_AGG}.SNP_MNTH_SUBR_PROFL AS PROFL
INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DIM_PROFL
ON    PROFL.SUBR_ID = DIM_PROFL.SUBR_ID
LEFT  JOIN ${DB_AGG}.DIM_SWTCH_ON_RSN AS SWTCH_ON_RSN
ON    PROFL.SWTCH_ON_RSN_CD = SWTCH_ON_RSN.SWTCH_ON_RSN_CD
INNER JOIN VOL_PP2PO PP2PO
ON    PROFL.SUBR_ID = PP2PO.SUBR_ID
LEFT  JOIN ${DB_AGG}.FCT_MNTH_REVN AS REVN
ON    PROFL.SUBR_ID = REVN.SUBR_ID
AND   REVN.MNTH_ID BETWEEN CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-3),'YYYYMM') AS INTEGER)
                   AND CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-1),'YYYYMM') AS INTEGER)
LEFT  JOIN ${DB_AGG}.SNP_MNTH_SLNT SLNT
ON    PROFL.SUBR_ID = SLNT.SUBR_ID
AND   PROFL.MNTH_ID = SLNT.MNTH_ID
WHERE PROFL.MNTH_ID = ${MONTH_ID}
AND   CAST(PROFL.SWTCH_ON_DT AS DATE) BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
AND   PROFL.ACCT_TYPE_CD = 1     -- Postpaid
AND   PROFL.SBSCRPN_CLASS_CD NOT IN ( 'S','V') -- S:STAFF, V:VIP
AND   PROFL.SUBR_PROFL_TYPE = 'EOM'  -- End of month
--AND  SWTCH_ON_RSN.SWTCH_ON_RSN_DESC = 'เปิดจาก Prepaid to Postpaid'
GROUP BY 1,2
   
UNION ALL
   
-- Rejoiner
SELECT PROFL.SUBR_ID
      ,'Rejoiner' OUTFLOW_TYPE
      ,CAST(CASE WHEN (CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 
                 THEN ((CAST(COALESCE(SUM(REVN.REVN_USG_PRP),0) + COALESCE(SUM(REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) * -1) /
	               SUM(CASE WHEN (CAST(COALESCE((REVN.REVN_USG_PRP),0) + COALESCE((REVN.REVN_FEE_PRP),0) AS DECIMAL(20,4)) * 100 / 107) > 0 THEN 1 ELSE 0 END) 
                 ELSE 0 
            END AS DECIMAL(18,4)) AS PP_CHRN_VLUE
FROM  ${DB_AGG}.SNP_MNTH_SUBR_PROFL AS PROFL
INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DIM_PROFL
ON    PROFL.SUBR_ID = DIM_PROFL.SUBR_ID
LEFT  JOIN ${DB_AGG}.DIM_SWTCH_OFF_RSN AS SWTCH_OFF_RSN
ON    DIM_PROFL.SWTCH_OFF_RSN_CD = SWTCH_OFF_RSN.SWTCH_OFF_RSN_CD
LEFT  JOIN ${DB_AGG}.FCT_MNTH_REVN AS REVN
ON    PROFL.SUBR_ID = REVN.SUBR_ID
AND   REVN.MNTH_ID = PROFL.MNTH_ID/*BETWEEN CAST(ADD_MONTHS(CAST('${MONTH_ID}' AS DATE FORMAT 'YYYYMM'),-3) AS DATE FORMAT 'YYYYMM')||''
                     AND CAST(ADD_MONTHS(CAST('${MONTH_ID}' AS DATE FORMAT 'YYYYMM'),-1) AS DATE FORMAT 'YYYYMM')||''*/
LEFT  JOIN ${DB_AGG}.SNP_MNTH_SLNT SLNT
ON    PROFL.SUBR_ID = SLNT.SUBR_ID
AND   PROFL.MNTH_ID = SLNT.MNTH_ID
LEFT  JOIN ${DB_AGG}.SNP_MNTH_SUBR_PROFL AS PROFL_P
ON    PROFL.SUBR_ID = PROFL_P.SUBR_ID
AND   PROFL_P.MNTH_ID = CAST(TO_CHAR(ADD_MONTHS(DATE '${MONTH_LDATE}',-1),'YYYYMM') AS INTEGER)
LEFT  JOIN ${DB_AGG}.SNP_MNTH_SLNT SLNT_P
ON    PROFL_P.SUBR_ID = SLNT_P.SUBR_ID
AND   PROFL_P.MNTH_ID = SLNT_P.MNTH_ID
WHERE PROFL.MNTH_ID = ${MONTH_ID}
AND   PROFL.ACCT_TYPE_CD = 0     -- Prepaid
AND   PROFL.SBSCRPN_CLASS_CD NOT IN ( 'S','V') -- S:STAFF, V:VIP
AND   PROFL.SUBR_PROFL_TYPE = 'EOM'  -- End of month
AND   PROFL.CCB_STAT_CD IN ('S','A')
--Silent <= 30 days on current month
AND   (CASE WHEN SLNT.SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL 
            THEN CASE WHEN PROFL.CCB_STAT_CD IN ('O', 'C')
                      THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                      ELSE PROFL.DT - SLNT.SLNT_OUTG_LATEST_ACTY_DT
                 END
            WHEN PROFL.CCB_STAT_CD IN ('O', 'C') 
            THEN (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
            ELSE (PROFL.DT - CAST(PROFL.SWTCH_ON_DT AS DATE) ) + 1 
       END) <= 30
--Silent > 30 days on previous month
AND   PROFL_P.ACCT_TYPE_CD = 0     -- Prepaid
AND   PROFL_P.SBSCRPN_CLASS_CD NOT IN ( 'S','V') -- S:STAFF, V:VIP
AND   PROFL_P.SUBR_PROFL_TYPE = 'EOM'  -- End of month
AND   PROFL_P.CCB_STAT_CD IN ('S','A')
AND   (CASE WHEN SLNT_P.SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL 
            THEN CASE WHEN PROFL_P.CCB_STAT_CD IN ('O', 'C') 
	              THEN CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - SLNT_P.SLNT_OUTG_LATEST_ACTY_DT
                      ELSE PROFL_P.DT - SLNT_P.SLNT_OUTG_LATEST_ACTY_DT
                 END
            WHEN PROFL_P.CCB_STAT_CD IN ('O', 'C') 
            THEN (CAST(DIM_PROFL.SWTCH_OFF_DT AS DATE) - CAST(PROFL_P.SWTCH_ON_DT AS DATE) ) + 1 
            ELSE (PROFL_P.DT - CAST(PROFL_P.SWTCH_ON_DT AS DATE) ) + 1 
       END) > 30
GROUP BY 1,2
) AS SUBR_CHURN
LEFT  JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS LOCN
ON    SUBR_CHURN.SUBR_ID = LOCN.SUBR_ID
AND   LOCN.DT = DATE '${MONTH_LDATE}'
LEFT  JOIN --${DB_AGG}.MAPP_SBSCRPN_STAT_RSN AS STAT_RSN
(
SELECT SNRS.SWON_RESN_CODE::VARCHAR(10) AS SBSCRPN_STAT_RSN_CD
      ,SNRS.SNRS_DESC AS SBSCRPN_STAT_RSN_NM
      ,0 AS SBSCRPN_STAT_RSN_CLASS_CD
      ,'Switch On'     AS SBSCRPN_STAT_RSN_CLASS_NM
      ,SNRS.SWON_RESN_TYPE AS SBSCRPN_STAT_RSN_TYPE_CD
      ,SNRT.SNRT_DESC  AS SBSCRPN_STAT_RSN_TYPE_NM
      ,SNRS.ANLS_CODE  AS SBSCRPN_STAT_RSN_ANLS_CD
      ,ANLS.ANLS_DESC  AS SBSCRPN_STAT_RSN_ANLS_NM
      ,ANLS.SALE_FLAG  AS SBSCRPN_STAT_RSN_ANLS_GRP_CD
      ,CASE WHEN (ANLS.SALE_FLAG = 0::FLOAT) THEN 'NON SALE'::VARCHAR(8) ELSE 'SALE'::VARCHAR(4) END AS SBSCRPN_STAT_RSN_ANLS_GRP_NM
FROM  ${DB_ODS}.DIM_CCB_CS_SNRS_PCN AS SNRS
LEFT  JOIN ${DB_ODS}.DIM_CCB_CS_SNRT SNRT
ON    SNRS.SWON_RESN_TYPE = SNRT.SWON_RESN_TYPE
AND   SNRS.FILE_DATE = SNRT.FILE_DATE
LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SWON_ANLS AS ANLS
ON    SNRS.ANLS_CODE = ANLS.ANLS_CODE
AND   SNRS.FILE_DATE = ANLS.FILE_DATE
WHERE SNRS.FILE_DATE = DATE '${MONTH_LDATE}'
) AS STAT_RSN
ON    LOCN.SWTCH_ON_RSN_CD = STAT_RSN.SBSCRPN_STAT_RSN_CD
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_AGG}.CLSTR_MNTH_OTHR_VAL
--WHERE  MNTH_ID = ${MONTH_ID};

-----------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(    
       MNTH_ID
      ,SUBR_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,COMP_CD
      ,AOU_SEG
      ,PRTNR_ID
      ,SWTCH_ON_RSN_CD
      ,SWTCH_OFF_RSN_CD
      ,INFLOW_TYPE
      ,OUTFLOW_TYPE
      ,SIM_SPCL_TYPE_CD
      ,PO_GROSS_ADD_VLUE
      ,PO_CHRN_VLUE
      ,PP_GROSS_ADD_VLUE
      ,PP_CHRN_VLUE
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
SELECT MNTH_ID
      ,SUBR_ID
      ,COALESCE(PROVNC_CD,'-1')
      ,COALESCE(AMPHUR_CD,'-1')
      ,COALESCE(TMBN_CD,'-1')
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,COMP_CD
      ,AOU_SEG
      ,PRTNR_ID
      ,SWTCH_ON_RSN_CD
      ,SWTCH_OFF_RSN_CD
      ,INFLOW_TYPE
      ,OUTFLOW_TYPE
      ,SIM_SPCL_TYPE_CD
      ,SUM(PO_GROSS_ADD_VLUE)
      ,SUM(PO_CHRN_VLUE)
      ,SUM(PP_GROSS_ADD_VLUE)
      ,SUM(PP_CHRN_VLUE)
      ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(0))  AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,'${PROCESS_NAME}' AS INS_PROC_NAME
      ,${EXECUTION_ID} AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${MONTH_LDATE}' AS DATE) AS BUSINESS_DATE
FROM  VOL_CLSTR_MNTH_OTHR
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15;

