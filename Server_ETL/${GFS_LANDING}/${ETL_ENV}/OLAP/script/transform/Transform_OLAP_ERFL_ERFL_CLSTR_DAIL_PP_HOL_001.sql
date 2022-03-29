/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_CLSTR_DAIL_PP_HOL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  ERFL_CLSTR_DAIL_PP_HOL.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  E-REFILL
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.CLSTR_DAIL_PP_HOL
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
#  1.0		.	         		  29-01-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------------------------------------------
---- VALIDATE  SOURCE TABLE : SNP_DAIL_SUBR_LOCN -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN COUNT(*) = 0 THEN THROW_ERROR('SNP_DAIL_SUBR_LOCN as of '||'${DATE_DATE}'||'  not load') END
FROM
(
SELECT 1 FROM ${DB_AGG}.SNP_DAIL_SUBR_LOCN 
WHERE CAST(REC_START_DT AS DATE) = DATE'${DATE_DATE}' 
LIMIT 1
) SNP_DAIL_SUBR_LOCN ;


DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CLSTR_SALE_HOL ;
CREATE TABLE ${DB_STAGE}.VOL_CLSTR_SALE_HOL AS
SELECT ERFLL.ERFLL_DATE AS DAY_ID
      ,SL.SUBR_ID
	  ,SL.CURR_SBSCRPN_ID AS SBSCRPN_ID
      ,CASE WHEN MAST.PROVINCE_CD IS NOT NULL THEN MAST.PROVINCE_CD
            WHEN CAST(TRIM(LOCN.L1W_PROVNC_CD) AS INT) > 0 THEN LOCN.L1W_PROVNC_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
            WHEN CASE WHEN LOCN.SIM_PROVNC_CD IS NOT NULL THEN LOCN.SIM_PROVNC_CD ELSE '-1' END <> '-1' THEN LOCN.SIM_PROVNC_CD
            ELSE LOCN.L1W_PROVNC_CD END AS PROVNC_CD
      ,CASE WHEN MAST.AMPHUR_CD IS NOT NULL THEN MAST.AMPHUR_CD
            WHEN CAST(TRIM(LOCN.L1W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L1W_AMPHUR_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
            WHEN CASE WHEN LOCN.SIM_AMPHUR_CD IS NOT NULL THEN LOCN.SIM_AMPHUR_CD ELSE '-1' END  <> '-1' THEN LOCN.SIM_AMPHUR_CD
            ELSE LOCN.L1W_AMPHUR_CD END AS AMPHUR_CD
      ,CASE WHEN MAST.TUMBON_CD IS NOT NULL THEN MAST.TUMBON_CD
            WHEN CAST(TRIM(LOCN.L1W_TMBN_CD) AS INT) > 0 THEN LOCN.L1W_TMBN_CD
            WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
            WHEN CASE WHEN LOCN.SIM_TMBN_CD IS NOT NULL THEN LOCN.SIM_TMBN_CD ELSE'-1' END <> '-1' THEN LOCN.SIM_TMBN_CD
            ELSE LOCN.L1W_TMBN_CD END AS TMBN_CD
      ,DTR.DTR_CD
      ,DTR.DTR_NM
      ,RTR.RTR_CD
      ,RTR.RTR_NM
	  ,RTR.RTR_ID
      ,CASE WHEN DTR_CHNL.HOL_CHNL IS NOT NULL THEN DTR_CHNL.HOL_CHNL ELSE 'Other' END AS HOL_CHNL
      ,LOCN.COMP_CD
	  ,LOCN.ACCT_CLASS_CD
	  ,LOCN.ACCT_TYPE_CD 
	  ,CASE WHEN ZEROIFNULL(CASE WHEN STAT_RSN.SBSCRPN_STAT_RSN_TYPE_CD = 284 -- dtac migrate to TriNet
                                 THEN CASE WHEN LOCN.CCB_STAT_CD IN ('O', 'C')
                                           THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1
                                           ELSE LOCN.DT - CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) + 1 END
                                 ELSE CASE WHEN LOCN.CCB_STAT_CD IN ('O', 'C')
                                           THEN CAST(LOCN.SWTCH_OFF_DT AS DATE) - CAST(LOCN.SWTCH_ON_DT AS DATE) + 1
                                           ELSE LOCN.DT - CAST(LOCN.SWTCH_ON_DT AS DATE) + 1 END
                            END) <= 90
            THEN 'Newbies' ELSE 'Existing' END AS AOU_SEG
	  ,ERFLL.TOPUP_PRCE_SELL_CD AS PRICE_SELL
      ,SUM(CASE WHEN ERFLL.ERFLL_TYPE_CD NOT IN ('topup_rectify', 'dtac_rectify' , 'withdraw_rectify') 
                THEN ERFLL.NO_OF_TXN ELSE 0 END) AS RFLL_HOL_SALE_UNT
      ,SUM(ERFLL.TOT_ERFLL_AMNT) AS RFLL_HOL_SALE_AMT
FROM  ${DB_AGG}.DAIL_ERFLL_TXN AS ERFLL

-- RTR & DTR PROFILE
LEFT  JOIN ${DB_AGG}.MAST_RTR_PROF AS RTR
ON    RTR.RTR_ID = (CASE WHEN ERFLL.ERFLL_TYPE_CD NOT IN ('topup_rectify', 'dtac_rectify' , 'withdraw_rectify') THEN ERFLL.ERFLL_COMP_FROM_ID
                         WHEN ERFLL.ERFLL_TYPE_CD IN ('topup_rectify', 'dtac_rectify' , 'withdraw_rectify') THEN ERFLL.ERFLL_COMP_TO_ID END)
LEFT  JOIN ${DB_AGG}.MAST_DTR_PROF AS DTR
ON    RTR.DTR_ID = DTR.DTR_ID
LEFT  JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL AS DTR_CHNL
ON    RTR.DTR_CD = DTR_CHNL.DTR_CD

-- FIND RTR HOL LOCATION
LEFT  JOIN ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP AS MAST
ON    UPPER(RTR.RTR_PROVINCE_NM) = MAST.PROVINCE_EN  -- use TH after profile cleaned
AND   UPPER(RTR.RTR_AMPHUR_NM) = MAST.AMPHUR_EN      -- use TH after profile cleaned
AND   RTR.RTR_TAMBON_NM = MAST.TUMBON_TH
AND   '${DATE_DATE} 23:59:59' :: TIMESTAMP BETWEEN MAST.REC_START_DT AND MAST.REC_END_DT
AND   MAST.ACCT_TYPE_CD = 0 /*Prepaid*/

-- FIND MOST USED LOCATION
LEFT  JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON    ERFLL.SBSCRPN_ID =  SL.CURR_SBSCRPN_ID

LEFT  JOIN (SELECT *, SWTCH_ON_RSN_CD::CHAR(10) AS CHAR_SWTCH_ON_RSN_CD FROM ${DB_AGG}.SNP_DAIL_SUBR_LOCN LOCN WHERE LOCN.DT BETWEEN DATE'${DATE_DATE}'-2 AND DATE'${DATE_DATE}') AS LOCN
ON    SL.SUBR_ID = LOCN.SUBR_ID
AND   ERFLL.ERFLL_DATE = LOCN.DT

LEFT  JOIN ${DB_AGG}.MAPP_SBSCRPN_STAT_RSN AS STAT_RSN
ON    LOCN.CHAR_SWTCH_ON_RSN_CD = STAT_RSN.SBSCRPN_STAT_RSN_CD

WHERE ERFLL.ERFLL_DATE BETWEEN DATE'${DATE_DATE}'-2 AND DATE'${DATE_DATE}'
AND   ERFLL.ERFLL_DRTN = 'RTR2CUST'
AND   NOT (ERFLL.ERFLL_TYPE_CD IN ('withdraw','withdraw_rectify') 
           AND COALESCE(UPPER(ERFLL_BY),'')  IN ('EPIN','REVERSE_EPIN','RECTIFY_EPIN','JAEWWALLET','REVERSE_JAEWWALLET','RECTIFY_JAEWWALLET'))
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17
;

--- SELECT DROP_PARTITIONS ('${DB_AGG}.CLSTR_DAIL_PP_HOL', DATE'${DATE_DATE}', DATE'${DATE_DATE}');

-----------------------------------------------------------------------------
DELETE FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL
WHERE  RFLL_DT BETWEEN DATE'${DATE_DATE}'-2 AND DATE'${DATE_DATE}' ;



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
--INSERT INTO ${DB_COMMON}.CLSTR_DAIL_PP_HOL
(      RFLL_DT
      ,SUBR_ID
      ,SBSCRPN_ID
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,COMP_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,AOU_SEG
      ,DTR_CHNL
      ,RTR_ID
      ,PRICE_SELL
      ,RFLL_HOL_SALE_UNT
      ,RFLL_HOL_SALE_AMT
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,BUSINESS_DATE
)
SELECT DAY_ID AS RFLL_DT
      ,SUBR_ID
      ,SBSCRPN_ID
      ,COALESCE(PROVNC_CD,'-1') AS PROVNC_CD
      ,COALESCE(AMPHUR_CD,'-1') AS AMPHUR_CD
      ,COALESCE(TMBN_CD,'-1') AS TMBN_CD
      ,COMP_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,AOU_SEG
      ,HOL_CHNL AS DTR_CHNL
      ,RTR_ID
      ,PRICE_SELL
      ,SUM(RFLL_HOL_SALE_UNT) AS RFLL_HOL_SALE_UNT
      ,SUM(RFLL_HOL_SALE_AMT) AS RFLL_HOL_SALE_AMT
      ,'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_STAGE}.VOL_CLSTR_SALE_HOL
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13
;
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CLSTR_SALE_HOL ;
