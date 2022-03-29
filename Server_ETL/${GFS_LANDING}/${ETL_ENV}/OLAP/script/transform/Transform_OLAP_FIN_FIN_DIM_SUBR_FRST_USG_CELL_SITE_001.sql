/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_DIM_SUBR_FRST_USG_CELL_SITE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_DIM_SUBR_FRST_USG_CELL_SITE
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  For Load data into table CLSTR_PREDFN_SUMM_PO for Cluster Project
#  Target Table  :  DTPVTC.DIM_SUBR_FRST_USG_CELL_SITE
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kosin Y.         2021-08=06         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

CREATE LOCAL TEMPORARY TABLE VOL_DIM_SUBR_FRST_USG_CELL_SITE 
ON COMMIT PRESERVE ROWS AS 
(
SELECT 
       A.DAY_ID
      ,A.HOUR_ID
      ,A.SBSCRPN_ID
      ,A.MSISDN
      ,A.ACCT_ID
      ,A.CELL_ID
      ,B.PROVINCE_CD	
      ,B.PROVINCE_EN 
      ,B.AMPHUR_CD	
      ,B.AMPHUR_EN 
      ,B.TUMBON_CD	
      ,B.TUMBON_EN
      ,A.COMP_CD
FROM  ${DB_COMMON}.FINANCE_A_PRE_REVENUE_HOURLY AS A
LEFT  JOIN ${DB_AGG}.MAST_CELL_SITE AS B
ON    A.CELL_ID = B.CELL_ID
WHERE A.FRST_USG_CELL_SITE_FLAG = 'Y' 
AND   A.DAY_ID BETWEEN DATE '${DATE_DATE}'-1 AND DATE '${DATE_DATE}'
AND   CAST(TO_CHAR(A.DAY_ID,'YYYY-MM-DD')||' '||TO_CHAR(A.HOUR_ID,'FM09')||':00' AS TIMESTAMP) >= TIMESTAMPADD(HOUR,-24,CAST(('${DATE_DATE} '||TO_CHAR(${HOUR_KEY},'FM09')||':00') AS TIMESTAMP))
LIMIT 1 OVER(PARTITION BY A.SBSCRPN_ID ORDER BY  A.HOUR_ID ASC)
) SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

INSERT INTO VOL_DIM_SUBR_FRST_USG_CELL_SITE
SELECT
       A.DAY_ID
      ,A.HOUR_ID
      ,A.SBSCRPN_ID
      ,A.MSISDN
      ,A.ACCT_ID
      ,A.CELL_ID
      ,B.PROVINCE_CD
      ,B.PROVINCE_EN
      ,B.AMPHUR_CD
      ,B.AMPHUR_EN
      ,B.TUMBON_CD
      ,B.TUMBON_EN
      ,A.COMP_CD
FROM  ${DB_COMMON}.FINANCE_A_POS_REVENUE_HOURLY AS A
LEFT  JOIN ${DB_AGG}.MAST_CELL_SITE AS B
ON    A.CELL_ID = B.CELL_ID
WHERE A.FRST_USG_CELL_SITE_FLAG = 'Y'
AND   A.DAY_ID BETWEEN DATE '${DATE_DATE}'-1 AND DATE '${DATE_DATE}'
AND   CAST(TO_CHAR(A.DAY_ID,'YYYY-MM-DD')||' '||TO_CHAR(A.HOUR_ID,'FM09')||':00' AS TIMESTAMP) >= TIMESTAMPADD(HOUR,-24,CAST(('${DATE_DATE} '||TO_CHAR(${HOUR_KEY},'FM09')||':00') AS TIMESTAMP))
LIMIT 1 OVER(PARTITION BY A.SBSCRPN_ID ORDER BY  A.HOUR_ID ASC) ;
-----------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,HOUR_ID
      ,SBSCRPN_ID
      ,MSISDN
      ,ACCT_ID
      ,CELL_ID
      ,PROVINCE_CD
      ,PROVINCE_EN
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,TUMBON_CD
      ,TUMBON_EN
      ,COMP_CD
      ,BUSINESS_DATE
)
SELECT
       A.DAY_ID
      ,A.HOUR_ID
      ,A.SBSCRPN_ID
      ,A.MSISDN
      ,A.ACCT_ID
      ,A.CELL_ID
      ,A.PROVINCE_CD	
      ,A.PROVINCE_EN 
      ,A.AMPHUR_CD	
      ,A.AMPHUR_EN 
      ,A.TUMBON_CD	
      ,A.TUMBON_EN
      ,A.COMP_CD
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE

FROM  VOL_DIM_SUBR_FRST_USG_CELL_SITE AS A
LEFT  JOIN ${DB_AGG}.DIM_SUBR_FRST_USG_CELL_SITE AS B
ON    A.SBSCRPN_ID = B.SBSCRPN_ID 
--AND   A.DAY_ID = B.DAY_ID
--AND   A.HOUR_ID = B.HOUR_ID
--AND   A.CELL_ID = B.CELL_ID
WHERE ((A.DAY_ID < B.DAY_ID) 
   OR  (A.DAY_ID = B.DAY_ID AND A.HOUR_ID <= B.HOUR_ID)
   OR  (B.SBSCRPN_ID IS NULL));


