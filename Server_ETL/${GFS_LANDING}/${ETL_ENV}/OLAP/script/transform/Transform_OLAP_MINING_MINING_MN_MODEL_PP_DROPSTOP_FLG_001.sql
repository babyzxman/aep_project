/* #######################################################################
#  Script        :  Transform_OLAP_MINING_MINING_MN_MODEL_PP_DROPSTOP_FLG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  MINING_MN_MODEL_PP_DROPSTOP_FLG
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :  
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA_MN.MN_MODEL_PP_DROPSTOP_FLG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-03-29         Initial Version
#  2.0       Sunisa N.        2021-05-21         Flexy Project : Modify condition for support DIY package
#  ---------------------------------------------------------------------
######################################################################## */ 

CREATE LOCAL TEMPORARY TABLE V_MN_PP_TOPP_USER
 ON COMMIT PRESERVE ROWS AS
SELECT FDT.MSISDN
      ,FDT.DT AS START_DATE
      ,(FDT.DT + DP.BENEFIT_PRD_AMT_DAY)::DATE AS END_DATE
      ,DP.BENEFIT_PRD_AMT_DAY AS VLD
      ,SUM(FDT.NO_TXN * FDT.REVN_AMT) AS REVN
FROM  ${DB_AGG}.FCT_DAIL_TOPPING AS FDT
--INNER JOIN ${DB_AGG}.DIM_PROD AS DP
INNER JOIN ${DB_AGG}.DIM_PROD_DIY AS DP
ON    FDT.PKG_CD = DP.PKG_CD
AND   FDT.PKG_SNRO_ID = DP.PKG_SNRO_ID
AND   DP.PROD_ACCT_TYPE = 'PREPAID' 
AND   DP.PROD_CUST_TYPE <> 'CORPORATE'
AND   DP.PROD_CAT IN ('DATA','VOICE','COMBO')
AND   DP.SETUP_TYPE <> 'Free' 
AND   DP.PKG_FEE_INCL_VAT > 0
WHERE 1=1       
AND   (FDT.DT >= CURRENT_DATE()-60 OR (FDT.DT + DP.BENEFIT_PRD_AMT_DAY)::DATE > CURRENT_DATE()-60)
AND   FDT.ACCT_TYPE   = 'Prepaid'
AND   FDT.ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,4
SEGMENTED BY HASH (MSISDN) ALL NODES;

CREATE LOCAL TEMPORARY TABLE V_MN_PP_TOPP_PERIOD
 ON COMMIT PRESERVE ROWS AS       
SELECT T.*
      ,PDWRKCI.INTERSECTLENGTH(T.START_DATE,END_DATE,DTS.CNOW,DTS.C30)::MONEY AS L5
      ,PDWRKCI.INTERSECTLENGTH(T.START_DATE,END_DATE,DTS.C07,DTS.CNOW)::MONEY AS L4
      ,PDWRKCI.INTERSECTLENGTH(T.START_DATE,END_DATE,DTS.C15,DTS.C07)::MONEY  AS L3
      ,PDWRKCI.INTERSECTLENGTH(T.START_DATE,END_DATE,DTS.C60,DTS.C15)::MONEY  AS L2
FROM  V_MN_PP_TOPP_USER T
CROSS JOIN
(
SELECT CURRENT_DATE() - 7  AS C07
      ,CURRENT_DATE() - 15 AS C15
      ,CURRENT_DATE() - 60 AS C60
      ,CURRENT_DATE() AS CNOW
      ,CURRENT_DATE() + 30 AS C30
) DTS
SEGMENTED BY HASH (MSISDN) ALL NODES;

CREATE LOCAL TEMPORARY TABLE V_MN_PP_TOPP_MRR
 ON COMMIT PRESERVE ROWS AS
SELECT MSISDN
      ,SUM(1.0*L4/VLD*REVN) AS TOT_TOPP_FEE_0_7
      ,SUM(1.0*L4/VLD*REVN) + SUM(1.0*L3/VLD*REVN) AS TOT_TOPP_FEE_0_15
      ,SUM(1.0*L2/VLD*REVN) AS TOT_TOPP_FEE_16_60
      ,SUM(1.0*L5/VLD*REVN) AS MRR_SECURED_NEXT_1M
      ,SUM(1.0*L2/VLD*REVN)/45*30 AS MRR_LAST_1M
      ,(SUM(1.0*L2/VLD*REVN)/45*30) - SUM(1.0*L5/VLD*REVN) AS MRR_TO_COVER
FROM  V_MN_PP_TOPP_PERIOD
GROUP BY MSISDN
SEGMENTED BY HASH (MSISDN) ALL NODES;

-----------------------------------------------------------
-- INSERT TO TARGET TABLE 
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       MSISDN
      ,TOPP_DROP_STOP_FLG
      ,BUSINESS_DATE
)
SELECT MSISDN
      ,CASE WHEN MRR_TO_COVER > 0
            THEN CASE WHEN (TOT_TOPP_FEE_0_15/MRR_TO_COVER) <= 0 AND (MRR_SECURED_NEXT_1M = 0)
	              THEN 'S'
	              WHEN TOT_TOPP_FEE_0_7/MRR_TO_COVER < (1-0.5)/4 AND TOT_TOPP_FEE_0_15/MRR_TO_COVER < (1-0.5)/2
	              THEN 'D'
	              ELSE 'N'
	         END
	    ELSE 'N'
       END AS TOPP_DROP_STOP_FLG
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM  V_MN_PP_TOPP_MRR ;

