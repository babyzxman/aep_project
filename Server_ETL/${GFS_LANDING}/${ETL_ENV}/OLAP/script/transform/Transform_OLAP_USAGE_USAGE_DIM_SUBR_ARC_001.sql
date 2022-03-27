-- ======================================================================================================================
-- Script Name    : Transform_OLAP_USAGE_USAGE_DIM_SUBR_ARC_001.sql
-- Project        :
-- Area           : Usage
-- Source table   : DTPVTA.DAIL_NET_ADD_SUBR
--                : DTPVTA.SBSCRPN_LOGIC
--                : DTPVTB.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST
--                : DTPVTA.FCT_DAIL_REVN_DETL
--                : DTPVTA.FCT_USG_DAIL
--                : DTPVTA.FCT_DAIL_RFLL
--                : DTPVTA.DIM_RFLL_TYPE
--                : DTPVTA.MAST_DMS_PRTNR_INFO
--                : DTPVTA.MAST_DMS_PRTNR_HRCY
--                : DTPVTA.SNP_DAIL_SUBR_LOCN
--                : DTPVTO.DIM_DEF_CLSTR_PROD_CODE
-- Target table   : DTPVTA.DIM_SUBR_ARC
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
-- 10-03-2021   Sunisa N.              Create Version 1.0
-- 2021-11-12   Tanasart T.			   Add condition BUSINESS_DATE on table FCT_USG_DAIL
-- ======================================================================================================================
 
-----------------------------------------------------------
-- Create Volatile table for Prepaid Subscriber (AOU=15 days) --
-----------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_SUBR_PRP
 ON COMMIT PRESERVE ROWS AS
SELECT SUBR.SUBR_ID
      ,SUBR.SWTCH_ON_DT AS FIRST_SWTCH_ON_DT
      ,SL.MSISDN
      ,CASE WHEN SUBR.ACTIVATION_FLAG = 1 
            THEN 'ACTV'
            ELSE 'PRTN' 
       END AS FLAG
      ,SUBR.ACCT_CLASS_CD
      ,SUBR.SWTCH_OFF_DT
      ,SUBR.PREV_DTAC_SWTCH_ON_DT
      ,SUBR.CO_TYPE_CD
      ,ST.SPCL_TYPE_CD AS SIM_SPCL_TYPE_CD
      ,SUBR.DMS_PRTNR_ID
      ,SUBR.SWON_PRTNR_ID
      ,SUBR.SIM_PROVNC_CD
      ,SUBR.SIM_AMPHUR_CD
      ,SUBR.SIM_TMBN_CD
      ,SUBR.SWON_PROVNC_CD
      ,SUBR.SWON_AMPHUR_CD
      ,SUBR.SWON_TMBN_CD
FROM  ${DB_AGG}.DAIL_NET_ADD_SUBR AS SUBR
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON    SUBR.CURR_SBSCRPN_ID = SL.CURR_SBSCRPN_ID
INNER JOIN ${DB_BASE}.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST AS ST
ON    SL.MSISDN = ST.MSISDN
AND   CAST(TO_CHAR(SUBR.SWTCH_ON_DT,'YYYY-MM-DD')||' 23:59:59' AS TIMESTAMP) BETWEEN ST.RCRD_STRT_DT AND ST.RCRD_END_DT
--INNER JOIN ${TXVDB}.ACCS_METH_SBSCRPN_HIST AMSH
--ON    AMSH.SBSCRPN_ID = SUBR.CURR_SBSCRPN_ID
--AND   SUBR.SWTCH_ON_DT BETWEEN CAST(AMSH.REC_START_DT AS DATE) AND CAST(AMSH.REC_END_DT AS DATE)
--INNER JOIN ${TXVDB}.ACCS_METH AM
--ON    AM.ACCS_METH_ID = AMSH.ACCS_METH_ID
--INNER JOIN ${TXVDB}.ACCS_METH_SPCL_TYPE_HIST ST
--ON    AM.ACCS_METH_ID = ST.ACCS_METH_ID     
--AND   ST.REC_START_DT <=  SUBR.SWTCH_ON_DT||' 23:59:59'
--AND   ST.REC_END_DT   >=  SUBR.SWTCH_ON_DT||' 23:59:59' 
WHERE SUBR.SWTCH_ON_DT BETWEEN DATE '${DATE_DATE}' - 10 +1 AND DATE '${DATE_DATE}'
AND   SUBR.ACCT_TYPE_CD = 0
AND   (SUBR.ACTIVATION_FLAG = 1 OR SUBR.PORT_IN_FLAG = 1)
LIMIT 1 OVER (PARTITION BY SUBR.SUBR_ID ORDER BY SL.SBSCRPN_START_DT DESC)  
SEGMENTED BY HASH (SUBR_ID) ALL NODES;

-----------------------------------------------------------
-- Create Volatile table for calculate revenue --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_REV_SUBR_PRP
 ON COMMIT PRESERVE ROWS AS
SELECT VSUBR.SUBR_ID
      ,SIM_SPCL_TYPE_CD
      ,CAST(SUM(CASE WHEN REVN.REVN_PROD_LVL2 <> 'Free Airtime in Main' 
	                 THEN REVN.CHRG_AMT
                     ELSE (REVN.CHRG_AMT*-1) 
		 	   END) AS DECIMAL(20,4)) AS REV_AMT_NOVAT
FROM  VOL_SUBR_PRP VSUBR
INNER JOIN ${DB_AGG}.FCT_DAIL_REVN_DETL AS REVN
ON    REVN.SUBR_ID = VSUBR.SUBR_ID                 
WHERE REVN.REVN_DT BETWEEN DATE '${DATE_DATE}' - 10+1 AND DATE '${DATE_DATE}'
AND   REVN.SUBR_TYPE = 'Prepaid'
GROUP BY 1,2;
 
-----------------------------------------------------------
-- Create Volatile table for calculate no. of call (voice, data)--
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_NO_CALL
 ON COMMIT PRESERVE ROWS AS
SELECT VSUBR.SUBR_ID,
       SUM(FUD.NO_OF_EVENTS) NO_OF_EVENTS                            
FROM  VOL_SUBR_PRP VSUBR
INNER JOIN ${DB_AGG}.FCT_USG_DAIL FUD
ON    FUD.SUBR_ID = VSUBR.SUBR_ID
WHERE FUD.DT BETWEEN DATE '${DATE_DATE}' -10+1 AND DATE '${DATE_DATE}'
AND   FUD.BUSINESS_DATE BETWEEN DATE '${DATE_DATE}' -10+1 AND DATE '${DATE_DATE}' +3
AND   FUD.INCMNG_OUTGNG_IND = 'Outgoing'
GROUP BY 1;
 
-----------------------------------------------------------
-- Create Volatile table for calculate no. of refill --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_NO_RFLL
 ON COMMIT PRESERVE ROWS AS
SELECT VSUBR.SUBR_ID
      ,SUM(CASE WHEN FDR.RFLL_TYPE_CD IN (8,9) THEN -1 * FDR.NO_OF_RFLL ELSE FDR.NO_OF_RFLL END ) AS NO_OF_RFLL
      ,SUM(FDR.RFLL_SELL_AMT * FDR.NO_OF_RFLL) AS RFLL_AMT   
FROM  VOL_SUBR_PRP VSUBR
INNER JOIN ${DB_AGG}.FCT_DAIL_RFLL FDR
ON    FDR.SUBR_ID = VSUBR.SUBR_ID
AND   FDR.RFLL_DT BETWEEN DATE '${DATE_DATE}' -10+1 AND DATE '${DATE_DATE}'
INNER JOIN ${DB_AGG}.DIM_RFLL_TYPE DRT
ON    DRT.RFLL_TYPE_CD = FDR.RFLL_TYPE_CD
AND   (DRT.DIRECT_RFLL_FLG = 'Y' OR DRT.RFLL_TYPE_CD IN (8,9))
GROUP BY 1;
 
-----------------------------------------------------------
-- Volatile table for DMS Partner Info
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_DMS_PRTNR
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT 
       A.PRTNR_ID
	  ,COALESCE(PRTNR_CHNL_SUB_TYPE,'Other') AS PRTNR_CHNL_SUB_TYPE
	  ,B.DTR_CD
FROM  ${DB_AGG}.MAST_DMS_PRTNR_INFO AS A
LEFT  JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS B
ON    A.PRTNR_ID = B.PRTNR_ID
SEGMENTED BY HASH (PRTNR_ID) ALL NODES;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${STGVWDB}.DIM_SUBR_ARC
--WHERE  SWTCH_ON_DT BETWEEN DATE '${DATE_DATE}' - 10 +1 and DATE '${DATE_DATE}';

SELECT DROP_PARTITIONS('${DB_AGG}.DIM_SUBR_ARC', DATE '${DATE_DATE}' -10 + 1, DATE '${DATE_DATE}');

-----------------------------------------------------------
-- INSERT TO TARGET TABLE 
-----------------------------------------------------------
-- Insert data for ARC Subscriber Activation --
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SUBR_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,ACCT_CLASS_CD
      ,COMP_CD
      ,AOU_SEG
      ,PRTNR_ID
      ,MSISDN
      ,SWTCH_ON_DT
      ,REV_AMT_NOVAT
      ,RFLL_AMT
      ,ARC_TYPE
      ,SIM_SPCL_TYPE_CD
      ,SWON_TYPE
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
SELECT VSUBR.SUBR_ID
      ,CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
            THEN CASE WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_PROVNC_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_PROVNC_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_PROVNC_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
            THEN CASE WHEN COALESCE(VSUBR.SIM_PROVNC_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_PROVNC_CD
                      WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_PROVNC_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_PROVNC_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_PROVNC_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
            THEN CASE WHEN COALESCE(VSUBR.SIM_PROVNC_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_PROVNC_CD
                      ELSE COALESCE(VSUBR.SWON_PROVNC_CD,'-1')                                                   
                 END
            ELSE '-1' 
       END AS PROVNC_CD
      ,CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
            THEN CASE WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_AMPHUR_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_AMPHUR_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_AMPHUR_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
            THEN CASE WHEN COALESCE(VSUBR.SIM_AMPHUR_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_AMPHUR_CD
                      WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_AMPHUR_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_AMPHUR_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_AMPHUR_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event') 
            THEN CASE WHEN COALESCE(VSUBR.SIM_AMPHUR_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_AMPHUR_CD
                      ELSE COALESCE(VSUBR.SWON_AMPHUR_CD,'-1')
                 END
            ELSE '-1' 
       END AS AMPHUR_CD
      ,CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
            THEN CASE WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_TMBN_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_TMBN_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_TMBN_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') ='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
            THEN CASE WHEN COALESCE(VSUBR.SIM_TMBN_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_TMBN_CD
                      WHEN SDSL.FRST_USG_DT IS NOT NULL
                      THEN SDSL.FRST_USG_TMBN_CD
                      WHEN SDSL.ACCT_TYPE_CD = 1
                      THEN SDSL.L4W_TMBN_CD
                      WHEN SDSL.ACCT_TYPE_CD = 0
                      THEN SDSL.L1W_TMBN_CD
                 END
            WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event') 
            THEN CASE WHEN COALESCE(VSUBR.SIM_TMBN_CD,'-1') <> '-1'
                      THEN VSUBR.SIM_TMBN_CD
                      ELSE COALESCE(VSUBR.SWON_TMBN_CD,'-1')
                 END
            ELSE '-1' 
       END AS TMBN_CD
      ,VSUBR.ACCT_CLASS_CD
      ,VSUBR.CO_TYPE_CD AS COMP_CD
      ,CASE WHEN CASE WHEN COALESCE(CAST(VSUBR.SWTCH_OFF_DT AS DATE),DATE'9999-12-31') = '9999-12-31'
                      THEN (DATE '${DATE_DATE}' - COALESCE(CAST(VSUBR.PREV_DTAC_SWTCH_ON_DT AS DATE), CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE))) +1
                      ELSE (COALESCE(CAST(VSUBR.SWTCH_OFF_DT AS DATE),DATE'9999-12-31') -  ( COALESCE(CAST(VSUBR.PREV_DTAC_SWTCH_ON_DT AS DATE), CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE))) )+ 1
                 END  <= 90 
            THEN 'Newbies'
            ELSE 'Existing'
       END AS AOU_SEG
      ,COALESCE(PRTN.PRTNR_ID,PRTN2.PRTNR_ID) AS PRTNR_ID
      ,VSUBR.MSISDN
      ,CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE) AS SWTCH_ON_DT
      ,COALESCE(REV.REV_AMT_NOVAT,0) AS REV_AMT_NOVAT
      ,COALESCE(NRFLL.RFLL_AMT,0) AS RFLL_AMT
      ,CASE WHEN COALESCE(NCALL.NO_OF_EVENTS,0) > 0 AND (COALESCE(NRFLL.RFLL_AMT,0) >= 20 OR CTC.SPCL_TYPE_CD IS NOT NULL) 
            THEN 'ARC'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) > 0 AND COALESCE(NRFLL.RFLL_AMT,0) < 20 
            THEN 'AC'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) = 0 AND (COALESCE(NRFLL.RFLL_AMT,0) >= 20 OR CTC.SPCL_TYPE_CD IS NOT NULL) 
            THEN 'AR'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) = 0 AND COALESCE(NRFLL.RFLL_AMT,0) < 20 
            THEN 'A'
            ELSE   'A' 
       END AS ARC_TYPE
      ,VSUBR.SIM_SPCL_TYPE_CD AS SIM_SPCL_TYPE_CD
      ,FLAG AS SWON_TYPE
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE	 
FROM  VOL_SUBR_PRP VSUBR
LEFT  JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN SDSL
ON    SDSL.SUBR_ID = VSUBR.SUBR_ID
AND   SDSL.DT = DATE '${DATE_DATE}'
LEFT  JOIN VOL_DMS_PRTNR PRTN
ON    PRTN.PRTNR_ID = VSUBR.DMS_PRTNR_ID
LEFT  JOIN VOL_DMS_PRTNR PRTN2
ON    PRTN2.PRTNR_ID = VSUBR.SWON_PRTNR_ID
LEFT  JOIN VOL_NO_CALL NCALL
ON    NCALL.SUBR_ID = VSUBR.SUBR_ID 
LEFT  JOIN VOL_NO_RFLL NRFLL
ON    NRFLL.SUBR_ID = VSUBR.SUBR_ID
LEFT  JOIN VOL_REV_SUBR_PRP REV
ON    REV.SUBR_ID = VSUBR.SUBR_ID
LEFT  JOIN ${DB_ODS}.DIM_DEF_CLSTR_PROD_CODE AS CTC  
ON    VSUBR.SIM_SPCL_TYPE_CD = CTC.SPCL_TYPE_CD
AND   CTC.FILE_DATE = DATE '${DATE_DATE}'
WHERE FLAG = 'ACTV';

-----------------------------------------------------------
-- Insert data for ARC Subscriber Port in --
----------------------------------------------------------- 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SUBR_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,ACCT_CLASS_CD
      ,COMP_CD
      ,AOU_SEG
      ,PRTNR_ID
      ,MSISDN
      ,SWTCH_ON_DT
      ,REV_AMT_NOVAT
      ,RFLL_AMT
      ,ARC_TYPE
      ,SIM_SPCL_TYPE_CD
      ,SWON_TYPE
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
SELECT VSUBR.SUBR_ID
      ,CASE WHEN COALESCE(VSUBR.SWON_PROVNC_CD,'-1') <> '-1'
            THEN VSUBR.SWON_PROVNC_CD
            WHEN SDSL.FRST_USG_DT IS NOT NULL
            THEN SDSL.FRST_USG_PROVNC_CD
            WHEN SDSL.ACCT_TYPE_CD = 1
            THEN SDSL.L4W_PROVNC_CD
            WHEN SDSL.ACCT_TYPE_CD = 0
            THEN SDSL.L1W_PROVNC_CD
       END AS PROVNC_CD
      ,CASE WHEN COALESCE(VSUBR.SWON_AMPHUR_CD,'-1') <> '-1'
            THEN VSUBR.SWON_AMPHUR_CD
            WHEN SDSL.FRST_USG_DT IS NOT NULL
            THEN SDSL.FRST_USG_AMPHUR_CD
            WHEN SDSL.ACCT_TYPE_CD = 1
            THEN SDSL.L4W_AMPHUR_CD
            WHEN SDSL.ACCT_TYPE_CD = 0
            THEN SDSL.L1W_AMPHUR_CD
       END AS AMPHUR_CD
      ,CASE WHEN COALESCE(VSUBR.SWON_TMBN_CD,'-1') <> '-1'
            THEN VSUBR.SWON_TMBN_CD
            WHEN SDSL.FRST_USG_DT IS NOT NULL
            THEN SDSL.FRST_USG_TMBN_CD
            WHEN SDSL.ACCT_TYPE_CD = 1
            THEN SDSL.L4W_TMBN_CD
            WHEN SDSL.ACCT_TYPE_CD = 0
            THEN SDSL.L1W_TMBN_CD
       END AS TMBN_CD
      ,VSUBR.ACCT_CLASS_CD
      ,VSUBR.CO_TYPE_CD AS COMP_CD
      ,CASE WHEN CASE WHEN COALESCE(CAST(VSUBR.SWTCH_OFF_DT AS DATE),DATE'9999-12-31') = '9999-12-31'
                      THEN ( CAST('${DATE_DATE}' AS DATE) - COALESCE(CAST(VSUBR.PREV_DTAC_SWTCH_ON_DT AS DATE), CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE))) +1
                      ELSE (COALESCE(CAST(VSUBR.SWTCH_OFF_DT AS DATE),DATE'9999-12-31') -  ( COALESCE(CAST(VSUBR.PREV_DTAC_SWTCH_ON_DT AS DATE), CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE))) )+ 1
                 END  <= 90 
            THEN 'Newbies'
            ELSE 'Existing'
       END AS AOU_SEG
      ,PRTN2.PRTNR_ID AS PRTNR_ID
      ,VSUBR.MSISDN
      ,CAST(VSUBR.FIRST_SWTCH_ON_DT AS DATE) AS SWTCH_ON_DT
      ,COALESCE(REV.REV_AMT_NOVAT,0) AS REV_AMT_NOVAT
      ,COALESCE(NRFLL.RFLL_AMT,0) AS RFLL_AMT
      ,CASE WHEN COALESCE(NCALL.NO_OF_EVENTS,0) > 0 AND (COALESCE(NRFLL.RFLL_AMT,0) >= 20 OR CTC.SPCL_TYPE_CD IS NOT NULL) 
            THEN 'ARC'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) > 0 AND COALESCE(NRFLL.RFLL_AMT,0) < 20 
            THEN 'AC'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) = 0 AND (COALESCE(NRFLL.RFLL_AMT,0) >= 20 OR CTC.SPCL_TYPE_CD IS NOT NULL) 
            THEN 'AR'
            WHEN COALESCE(NCALL.NO_OF_EVENTS,0) = 0 AND COALESCE(NRFLL.RFLL_AMT,0) < 20 
            THEN 'A'
            ELSE 'A' 
       END AS ARC_TYPE
      ,VSUBR.SIM_SPCL_TYPE_CD AS SIM_SPCL_TYPE_CD
      ,FLAG AS SWON_TYPE
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE	   
FROM  VOL_SUBR_PRP VSUBR
LEFT  JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN SDSL
ON    SDSL.SUBR_ID = VSUBR.SUBR_ID
AND   SDSL.DT = DATE '${DATE_DATE}'
LEFT  JOIN VOL_DMS_PRTNR PRTN2
ON    PRTN2.PRTNR_ID = VSUBR.SWON_PRTNR_ID
LEFT  JOIN VOL_NO_CALL NCALL
ON    NCALL.SUBR_ID = VSUBR.SUBR_ID 
LEFT  JOIN VOL_NO_RFLL NRFLL
ON    NRFLL.SUBR_ID = VSUBR.SUBR_ID
LEFT  JOIN VOL_REV_SUBR_PRP REV
ON    REV.SUBR_ID = VSUBR.SUBR_ID
LEFT  JOIN ${DB_ODS}.DIM_DEF_CLSTR_PROD_CODE AS CTC 
ON    VSUBR.SIM_SPCL_TYPE_CD = CTC.SPCL_TYPE_CD
AND   CTC.FILE_DATE = DATE '${DATE_DATE}'
WHERE FLAG = 'PRTN';


