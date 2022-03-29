/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DAIL_PRP_INOUT_FLOW.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DAIL_PRP_INOUT_FLOW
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
#  1.0        Kanokwan R.        05-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* ----------------------------------------------------------------------------
-- Gather the data silent 2 way less than and equal 90 day on SNP_DAIL_SLNT ---
-------------------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_SNP_DAIL_SLNT_2WAY ON COMMIT PRESERVE ROWS AS
SELECT SSL.SUBR_ID  
	   ,SSL.SLNT_2WAY_LATEST_ACTY_DT
	   ,SSL.DT AS SLNT_TODY
       ,SSL.SLNT_OUTG_LATEST_ACTY_DT AS SLNT_OUTG_LATEST_TODY

FROM  ${DB_AGG}.SNP_DAIL_SLNT SSL
WHERE SSL.DT = DATE'${DATE_DATE}'
AND   DATE'${DATE_DATE}' - SSL.SLNT_2WAY_LATEST_ACTY_DT <= 90
;

/* -------------------------------------------------------------
 -- Check Validate
----------------------------------------------------------------*/
SELECT CASE WHEN ACTV_TELENOR_FLG < 10000000 THEN THROW_ERROR('SNP_DAIL_SUBR_PROFL_UPD as of '||'${DATE_DATE}'||'  not load') END
FROM
(
SELECT COUNT(ACTV_TELENOR_FLG) AS ACTV_TELENOR_FLG 
FROM   ${DB_AGG}.SNP_DAIL_SUBR_PROFL SSP
WHERE  DT = '${DATE_DATE}'::DATE
AND    SSP.ACTV_TELENOR_FLG = 'Y'
LIMIT 1
) SNP_DAIL_SUBR_PROFL 
;

/* -----------------------------------------------------------------------
--- Gather the data prepaid subscribers base on SNP_DAIL_SUBR_PROFL ----
--------------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_SUBR_PRP_PROFL ON COMMIT PRESERVE ROWS AS
SELECT   SSP.DT
        ,SSP.SUBR_ID
        ,SSP.ACCT_ID
	    ,SSP.MSISDN
	    ,SSP.COMP_CD
	    ,SSP.CCB_STAT_CD
	    ,SSP.SWTCH_ON_DT
	    ,SSL.SLNT_2WAY_LATEST_ACTY_DT
	    ,SSL.SLNT_TODY
	    ,SSL.SLNT_OUTG_LATEST_TODY
	    --,SSL.SLNT_TODY - COALESCE(SSL.SLNT_OUTG_LATEST_TODY,SSP.SWTCH_ON_DT)  AS SLNT_OUTG_LATEST_TODYNUM
		,SSL.SLNT_TODY - COALESCE(SSL.SLNT_OUTG_LATEST_TODY,CAST(SSP.SWTCH_ON_DT AS DATE))  AS SLNT_OUTG_LATEST_TODYNUM
		
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL SSP

LEFT JOIN VOL_SNP_DAIL_SLNT_2WAY SSL
ON SSP.SUBR_ID = SSL.SUBR_ID   

WHERE SSP.DT = DATE'${DATE_DATE}'
AND SSP.ACCT_TYPE_CD = 0 --PREPAID
AND SSP.SBSCRPN_CLASS_CD NOT IN ('S', 'V')  /*S = STAFF*/ /*V = VIP*/
AND SSP.CCB_STAT_CD IN ('A','S') 
AND SSP.ACTV_TELENOR_FLG = 'Y'
;

DROP TABLE IF EXISTS  VOL_SNP_DAIL_SLNT_2WAY ;

/* ----------------------------------------------------------------
-- Gather the data yesterdate for slient of prepaid subscribers  --
-------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_PRP_INOUT_PREV ON COMMIT PRESERVE ROWS AS
SELECT PREV.SUBR_ID
      ,PREV.SUBR_FTD_DT AS PREV_FTD_DT
      ,PREV.SUBR_BAND_FLG AS PREV_BAND_FLG
				  
FROM  ${DB_AGG}.DAIL_PRP_INOUT_FLOW PREV
WHERE PREV.DAY_ID = DATE'${DATE_DATE}'-1 ;

/* -------------------------------
    -- VOL_DAIL_PRP_REJOIN_NUM  --
----------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_PRP_REJOIN_NUM ON COMMIT PRESERVE ROWS AS
SELECT PREV.SUBR_ID
      ,SUM(CASE WHEN PREV.SUBR_BAND_FLG LIKE 'Rejoin@Silent%' THEN  1 ELSE 0 END) AS PREV_REJOIN_NUM
					   
FROM  ${DB_AGG}.DAIL_PRP_INOUT_FLOW PREV
WHERE PREV.DAY_ID BETWEEN DATE'${DATE_DATE}'-30 AND DATE'${DATE_DATE}'-1
AND PREV.SUBR_BAND_FLG LIKE 'Rejoin@Silent%'   
GROUP BY 1 ;

/* -------------------------------
    -- VOL_SNP_DAIL_SUBR_LOCN  --
----------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_SNP_DAIL_SUBR_LOCN ON COMMIT PRESERVE ROWS AS
SELECT LOCN.SUBR_ID
      ,LOCN.DT 
      ,LOCN.PREV_DTAC_SWTCH_ON_DT
      ,LOCN.SWTCH_ON_DT
      ,LOCN.SWTCH_OFF_DT
      ,CAST(COALESCE(LOCN.SIM_SPCL_TYPE_CD,'') AS VARCHAR(10)) AS SIM_SPCL_TYPE_CD
      ,LOCN.ACCT_CLASS_CD
      ,CAST(LOCN.SWTCH_ON_RSN_CD AS VARCHAR(8)) AS SWTCH_ON_RSN_CD
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN LOCN.L4W_PROVNC_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
                     WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
                     ELSE LOCN.L4W_PROVNC_CD END,'-1') AS PROVNC_CD
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L4W_AMPHUR_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
                     WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
                     ELSE LOCN.L4W_AMPHUR_CD END,'-1') AS AMPHUR_CD
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_TMBN_CD) AS INT) > 0 THEN LOCN.L4W_TMBN_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
                     WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
                     ELSE LOCN.L4W_TMBN_CD END,'-1') AS TMBN_CD
					 
FROM  ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS LOCN
WHERE LOCN.DT  =  DATE'${DATE_DATE}'  
AND   LOCN.ACCT_TYPE_CD = 0 --Prepaid 
;
DROP TABLE IF EXISTS ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30;
/* ----------------------------------------------------------------
------ Gather the data Location of prepaid subscribers  -----------
-------------------------------------------------------------------*/
CREATE TABLE ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30  AS
SELECT  SSP.DT 
        ,SSP.SUBR_ID
        ,SSP.ACCT_ID
        ,SSP.MSISDN
	    ,SSP.COMP_CD
	    ,SSP.SLNT_2WAY_LATEST_ACTY_DT
        ,CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 284 THEN CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE)   
		      ELSE CAST(LOCN.SWTCH_ON_DT AS DATE) END SWON_DT
        ,CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 284 THEN 'dtac migrate to TriNet' ELSE 'Normal' END AS SBSCRPN_STAT_RSN_NM
	    ,LOCN.TMBN_CD
	    ,LOCN.AMPHUR_CD
	    ,LOCN.PROVNC_CD
	    ,LOCN.ACCT_CLASS_CD
	    ,AC.ACCT_CLASS_NM
	    ,ODS_DEF_MAST.REGION_EN
	    ,CASE WHEN ZEROIFNULL(CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 284       -- dtac migrate to TriNet
                                   THEN CASE WHEN SSP.CCB_STAT_CD IN ('O', 'C')
                                             THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1
                                             ELSE SSP.DT - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1 END
                                   ELSE CASE WHEN SSP.CCB_STAT_CD IN ('O', 'C')
                                             THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(SSP.SWTCH_ON_DT AS DATE) + 1
                                             ELSE SSP.DT - CAST(SSP.SWTCH_ON_DT AS DATE) + 1 END
                                END) <= 30
               THEN 'Newbies' ELSE 'Existing' END AS SUBR_BAND_FLG
	    ,SSP.SLNT_TODY
	    ,SSP.SLNT_OUTG_LATEST_TODY
	    ,SSP.SLNT_OUTG_LATEST_TODYNUM 
	    ,CAST(COALESCE(REJN.PREV_REJOIN_NUM,0) AS NUMERIC(18,0)) AS PREV_REJOIN_NUM
	    ,CAST(COALESCE(PREV.PREV_FTD_DT,SSP.SLNT_TODY) AS DATE) AS PREV_FTD_DT
	    ,CAST(COALESCE(PREV.PREV_BAND_FLG,'Existing') AS VARCHAR(30)) AS PREV_BAND_FLG
		
FROM VOL_DAIL_SUBR_PRP_PROFL SSP

LEFT JOIN VOL_SNP_DAIL_SUBR_LOCN LOCN
ON   SSP.SUBR_ID = LOCN.SUBR_ID
AND  SSP.DT = LOCN.DT

LEFT JOIN ${DB_AGG}.ACCT_CLASS AS AC 
ON   LOCN.ACCT_CLASS_CD = AC.ACCT_CLASS_CD

LEFT JOIN ${DB_AGG}.MAPP_SBSCRPN_STAT_RSN AS STAT_RSN  
ON   LOCN.SWTCH_ON_RSN_CD = STAT_RSN.SBSCRPN_STAT_RSN_CD

LEFT JOIN ( SELECT  A.TUMBON_CD 
                   ,A.AMPHUR_CD
                   ,A.PROVINCE_CD
                   ,A.REGION_EN
            FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP A
            WHERE DATE'${DATE_DATE}' BETWEEN A.REC_START_DT AND A.REC_END_DT
            AND A.ACCT_TYPE_CD = 0 -- Prepaid
            GROUP BY 1,2,3,4 ) AS ODS_DEF_MAST
ON  LOCN.TMBN_CD   = ODS_DEF_MAST.TUMBON_CD
AND LOCN.AMPHUR_CD = ODS_DEF_MAST.AMPHUR_CD
AND LOCN.PROVNC_CD = ODS_DEF_MAST.PROVINCE_CD

LEFT JOIN VOL_DAIL_PRP_REJOIN_NUM REJN
ON  SSP.SUBR_ID = REJN.SUBR_ID  

LEFT JOIN VOL_DAIL_PRP_INOUT_PREV PREV
ON  SSP.SUBR_ID = PREV.SUBR_ID
;

/* ----------------------------------------------------------------
------ Gather the data of revenue for prepaid subscribers  --------
-------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_OB_PP_PPUS_REVN ON COMMIT PRESERVE ROWS AS
SELECT  SSN.SUBR_ID
       ,SUM(REVN.GROSS_REV) AS REVN_AMT

FROM  ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30 SSN

LEFT JOIN  ${DB_AGG}.FCT_DAIL_REVN REVN
ON  SSN.SUBR_ID = REVN.SUBR_ID
AND REVN.REVN_DT = DATE '${DATE_DATE}'
AND REVN.SUBR_TYPE = 'Prepaid'
GROUP BY 1 ;

/* ----------------------------------------------------------------
--- Gather the data of outflow revenue for prepaid subscribers  ---
-------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_OB_PP_REVN_OUTFW ON COMMIT PRESERVE ROWS AS
SELECT  SSN.SUBR_ID
       ,SUM(REVN.GROSS_REV) AS REVN_AMT

FROM   ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30 SSN 

LEFT JOIN   ${DB_AGG}.FCT_DAIL_REVN REVN
ON  SSN.SUBR_ID = REVN.SUBR_ID 
AND REVN.REVN_DT BETWEEN SSN.SLNT_OUTG_LATEST_TODY - 30 AND SSN.SLNT_OUTG_LATEST_TODY
AND REVN.SUBR_TYPE = 'Prepaid'
GROUP BY 1 ;

DROP TABLE IF EXISTS ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30 ;
/*------------------------------------------------------
--Summary revenue of prepaid subscribers for Newbies --
------------------------------------------------------*/
CREATE TABLE ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30 AS 
SELECT  LOCN.DT
        ,LOCN.SUBR_ID
	    ,LOCN.COMP_CD
	    ,CAST(LOCN.REGION_EN AS VARCHAR(50)) AS REGION_EN
	    ,CAST(LOCN.SUBR_BAND_FLG AS VARCHAR(30)) AS SUBR_BAND_FLG
	    ,CAST(LOCN.SWON_DT AS DATE) AS SUBR_FTD_DT
	    ,COUNT(DISTINCT LOCN.SUBR_ID) AS NSUBR 
	    ,CAST(SUM(COALESCE(REVN.REVN_AMT,0)) AS DECIMAL(18,2))  AS REVN_AMT	
		
FROM  ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30 LOCN

LEFT JOIN VOL_DAIL_OB_PP_PPUS_REVN REVN
ON    LOCN.SUBR_ID = REVN.SUBR_ID

WHERE LOCN.SUBR_BAND_FLG = 'Newbies'
GROUP BY 1,2,3,4,5,6
;

/* ----------------------------------------------
 ------- TEMP_BF_DAIL_SUBR_LOCN_EXISTING --------
-------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_BF_DAIL_SUBR_LOCN_EXISTING ON COMMIT PRESERVE ROWS AS
SELECT  LOCN.DT
    	,LOCN.SUBR_ID
    	,LOCN.COMP_CD
    	,LOCN.REGION_EN
    	,LOCN.SLNT_TODY
    	,LOCN.SLNT_OUTG_LATEST_TODY
    	,LOCN.SLNT_OUTG_LATEST_TODYNUM 
    	,LOCN.PREV_REJOIN_NUM
		,LOCN.PREV_BAND_FLG
		,LOCN.PREV_FTD_DT
    	,CAST(CASE WHEN LOCN.SLNT_OUTG_LATEST_TODYNUM >= 8  THEN  /*'Outflow' */
    		       CASE WHEN LOCN.SLNT_OUTG_LATEST_TODYNUM BETWEEN 8  AND 15 THEN 'Outflow@Silent 8-15'
    			        WHEN LOCN.SLNT_OUTG_LATEST_TODYNUM BETWEEN 16 AND 30 THEN 'Outflow@Silent 16-30'
    			        WHEN LOCN.SLNT_OUTG_LATEST_TODYNUM BETWEEN 31 AND 60 THEN 'Outflow@Silent 31-60'  
    		            ELSE 'Outflow@Silent > 60' END
    		            WHEN LOCN.SLNT_OUTG_LATEST_TODYNUM < 8  THEN  /*'Existing','Rejoin'*/
    			   CASE WHEN LOCN.PREV_REJOIN_NUM >= 30 AND LOCN.PREV_BAND_FLG LIKE 'Rejoin%' THEN 'Existing' 
    			        ELSE 
    			            CASE  WHEN (LOCN.PREV_BAND_FLG = 'Existing' OR  LOCN.PREV_BAND_FLG LIKE 'Rejoin%') AND LOCN.SLNT_OUTG_LATEST_TODYNUM < 8 THEN LOCN.PREV_BAND_FLG
    			        	      WHEN (LOCN.PREV_BAND_FLG = 'Outflow@Silent 8-15')  THEN 'Rejoin@Silent 8-15'
    			        	      WHEN (LOCN.PREV_BAND_FLG = 'Outflow@Silent 16-30') THEN 'Rejoin@Silent 16-30'
    			        	      WHEN (LOCN.PREV_BAND_FLG = 'Outflow@Silent 31-60') OR (LOCN.PREV_BAND_FLG = 'Outflow@Silent > 60')  THEN 'Rejoin@Silent >30' 
    			               ELSE NULL END
    		       END
    	  END AS VARCHAR(30)) AS SUBR_BAND_FLG_1
		 
FROM  ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30 LOCN
WHERE LOCN.SUBR_BAND_FLG = 'Existing'
; 

/* ----------------------------------------------------------------
 --Gather the data revenue of prepaid subscribers for Existing ---
-------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_DAIL_SUBR_LOCN_EXISTING ON COMMIT PRESERVE ROWS AS
SELECT  BF.DT
    	,BF.SUBR_ID
    	,BF.COMP_CD
    	,BF.REGION_EN
    	,BF.SLNT_TODY
    	,BF.SLNT_OUTG_LATEST_TODY
    	,BF.SLNT_OUTG_LATEST_TODYNUM 
    	,BF.PREV_REJOIN_NUM
    	,BF.SUBR_BAND_FLG_1 AS SUBR_BAND_FLG_1 
    	,CAST((CASE WHEN BF.SLNT_OUTG_LATEST_TODYNUM >= 8  THEN  /*'Outflow' */	   
                         CASE WHEN   SUBR_BAND_FLG_1 = BF.PREV_BAND_FLG THEN BF.PREV_FTD_DT ELSE BF.SLNT_TODY  END 
    	            WHEN BF.SLNT_OUTG_LATEST_TODYNUM < 8  THEN  /*'Existing','Rejoin'*/ 
                         CASE WHEN  BF.PREV_REJOIN_NUM >= 30 AND BF.PREV_BAND_FLG LIKE 'Rejoin%' THEN   BF.SLNT_TODY
    			    WHEN BF.PREV_REJOIN_NUM < 30 AND SUBR_BAND_FLG_1 = BF.PREV_BAND_FLG THEN BF.PREV_FTD_DT ELSE BF.SLNT_TODY END
                    ELSE BF.SLNT_TODY 
			   END) AS DATE) AS SUBR_FTD_DT_1 
		 
FROM  TEMP_BF_DAIL_SUBR_LOCN_EXISTING BF
; 

/* ----------------------------------------------------------------
 --Summary revenue of prepaid subscribers for Existing & Rejoin ---
-------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30
SELECT  LOCN.DT
        ,LOCN.SUBR_ID
	    ,LOCN.COMP_CD
	    ,LOCN.REGION_EN
	    ,LOCN.SUBR_BAND_FLG_1  AS SUBR_BAND_FLG
	    ,CAST(LOCN.SUBR_FTD_DT_1  AS DATE) AS SUBR_FTD_DT
	    ,COUNT(DISTINCT LOCN.SUBR_ID) AS NSUBR 
	    ,CAST(SUM(COALESCE(REVN.REVN_AMT,0)) AS NUMERIC(18,2)) AS REVN_AMT 
		
FROM VOL_DAIL_SUBR_LOCN_EXISTING  LOCN

LEFT JOIN VOL_DAIL_OB_PP_PPUS_REVN REVN
ON LOCN.SUBR_ID = REVN.SUBR_ID

WHERE LOCN.SUBR_BAND_FLG_1 NOT LIKE 'Outflow%'
GROUP BY 1,2,3,4,5,6 ;

/* ------------------------------------------------------
 --Summary revenue of prepaid subscribers for Outflow ---
---------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30
SELECT  LOCN.DT
        ,LOCN.SUBR_ID
	    ,LOCN.COMP_CD
	    ,LOCN.REGION_EN
	    ,LOCN.SUBR_BAND_FLG_1  AS SUBR_BAND_FLG
	    ,CAST(LOCN.SUBR_FTD_DT_1 AS DATE) AS SUBR_FTD_DT
	    ,COUNT(DISTINCT LOCN.SUBR_ID) AS NSUBR 
	    ,CAST(SUM(COALESCE(REVN.REVN_AMT,0)) / 30.00 AS NUMERIC(18,2)) AS REVN_AMT 
		
FROM  VOL_DAIL_SUBR_LOCN_EXISTING  LOCN

LEFT JOIN  VOL_DAIL_OB_PP_REVN_OUTFW REVN
ON LOCN.SUBR_ID = REVN.SUBR_ID

WHERE LOCN.SUBR_BAND_FLG_1 LIKE 'Outflow%'
GROUP BY 1,2,3,4,5,6
;

DROP TABLE IF EXISTS  ${DB_STAGE}.TMP_DAIL_SUBR_LOCN_AOU30;

------------------------------------
-- INSERT TO FACT TABLE --
------------------------------------
DELETE FROM  ${DB_AGG}.DAIL_PRP_INOUT_FLOW
WHERE DAY_ID  = '${DATE_DATE}'::DATE ;

/* -------------------------------------------------------------
 --Insert/Update => DAIL_PRP_INOUT_FLOW
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( DAY_ID
,SUBR_ID
,COMP_CD
,REGION_EN
,SUBR_BAND_FLG
,SUBR_FTD_DT
,NSUBR
,REVN_AMT
,AOU_SEG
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
SELECT SUMM_AOU30.DT            AS DAY_ID
      ,SUMM_AOU30.SUBR_ID       AS SUBR_ID
	  ,SUMM_AOU30.COMP_CD       AS COMP_CD
	  ,SUMM_AOU30.REGION_EN     AS REGION_EN
	  ,SUMM_AOU30.SUBR_BAND_FLG AS SUBR_BAND_FLG
	  ,SUMM_AOU30.SUBR_FTD_DT   AS SUBR_FTD_DT
	  ,SUMM_AOU30.NSUBR         AS NSUBR
	  ,SUMM_AOU30.REVN_AMT      AS REVN_AMT
	  ,'AOU30'                  AS AOU_SEG
      ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0    AS REC_DELETED_FLAG
      ,0    AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  
FROM  ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30 SUMM_AOU30
;

DROP TABLE IF EXISTS ${DB_STAGE}.TMP_DAIL_SUBR_SUMM_AOU30;