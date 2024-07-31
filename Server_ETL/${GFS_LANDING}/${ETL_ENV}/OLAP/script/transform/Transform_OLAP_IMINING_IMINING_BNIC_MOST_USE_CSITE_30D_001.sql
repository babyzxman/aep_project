/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_IMINING_IMINING_BNIC_MOST_USE_CSITE_30D_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_RNK
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  ${DB_STAGE}
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  ${DB_COMMON}
#      ${DB_COMMON}   =  ${DB_COMMON}
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.           2024-07-16        Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_TMP;

CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_TMP STORED AS PARQUET AS (
SELECT COALESCE(NARU.CHRGD_SBSCRPN_ID,-1)     AS CHRGD_SBSCRPN_ID
--  ,NARU.CALL_TYPE_GRP       AS CALL_TYPE_GRP
  ,NARU.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
  ,NARU.PRE_PST_NOW_PMT_CD  AS PRE_PST_NOW_PMT_CD
  ,NARU.CALL_NATION
  ,SUM(NCALL) AS SUM_USG
  --,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'Voice' THEN NCALL END) AS SUM_VC_USG
  --,SUM(CASE WHEN NARU.CALL_TYPE_GRP =  'DATA' THEN NCALL END) AS SUM_DATA_USG
  --------------------- VOICE ---------------------------------
  ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'Voice' THEN 
            CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CEIL(NARU.DUR_MEAS/60.0000)
                 WHEN NARU.DUR_UOM_CD = 'Items'  THEN NARU.DUR_MEAS
                 ELSE 0 END
            ELSE 0 END) AS SUM_VC_MOU
  ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'Voice' THEN 
            CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CAST(NARU.DUR_MEAS/60.0000 AS DECIMAL(38,4))
                  WHEN NARU.DUR_UOM_CD = 'Items'  THEN CAST(NARU.DUR_MEAS         AS DECIMAL(38,4))
                 ELSE 0 END
            ELSE 0 END) AS SUM_VC_DURN
  ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'Voice'
             AND NTWK_ACTY_DIRCTN_CD = '1' /* 1=MO=Outgoing */ THEN
            CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CEIL(NARU.DUR_MEAS/60.0000)
                 WHEN NARU.DUR_UOM_CD = 'Items'  THEN NARU.DUR_MEAS
                 ELSE 0 END
            ELSE 0 END) AS SUM_VC_MOU_OUTG
  ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'Voice'  
             AND NTWK_ACTY_DIRCTN_CD = '1' /* 1=MO=Outgoing */ THEN 
                 CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CAST(NARU.DUR_MEAS/60.0000 AS DECIMAL(38,4))
                      WHEN NARU.DUR_UOM_CD = 'Items'  THEN CAST(NARU.DUR_MEAS         AS DECIMAL(38,4))
                      ELSE 0 END
            ELSE 0 END) AS SUM_VC_DURN_OUTG
  --------------------- DATA ---------------------------------
  ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'DATA' THEN 
            CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CEIL(NARU.DUR_MEAS/60.0000)
                 WHEN NARU.DUR_UOM_CD = 'Items'  THEN NARU.DUR_MEAS
                 ELSE 0 END
            ELSE 0 END) AS SUM_DATA_MOU
 /* ,SUM(CASE WHEN NARU.CALL_TYPE_GRP = 'DATA' THEN 
           CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN CAST(NARU.DUR_MEAS/60.0000 AS DECIMAL(38,4))
                WHEN NARU.DUR_UOM_CD = 'Items'  THEN CAST(NARU.DUR_MEAS         AS DECIMAL(38,4))
                ELSE 0 END
            ELSE 0 END) AS SUM_DATA_DURN */
  ,SUM(CASE WHEN NARU.CALL_NATION = 'Domestic' THEN NARU.TTL_DATA_VOL_NUM ELSE 0 END) AS SUM_VOL
--  ,SUM(NARU.NTWK_ACTY_CHRG_AMT_MAIN) AS NTWK_ACTY_CHRG_AMT_MAIN
--  ,SUM(NARU.NTWK_ACTY_CHRG_DEBT_AMT) AS NTWK_ACTY_CHRG_DEBT_AMT
FROM  ${DB_COMMON}.USG_A_USAGE_DAILY AS NARU
WHERE 1=1
AND (
     (NARU.CALL_NATION IN ('Domestic', 'International')
      AND NARU.NTWK_ACTY_DIRCTN_CD <> '2' /*2=MT=Incomming*/
      AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA'))
 --   OR 
 --  (NARU.CALL_NATION IN ('Roaming')
 --     AND NARU.NTWK_ACTY_DIRCTN_CD = '2' /*2=MT=Incomming*/ )
    )
AND NARU.NTWK_ACTY_START_DT BETWEEN CAST(ADDDATE('${DATE_DATE}', -30) AS VARCHAR(10)) AND '${DATE_DATE}'
AND NARU.DATA_DT            BETWEEN CAST(ADDDATE('${DATE_DATE}', -30) AS VARCHAR(10)) AND CAST(ADDDATE('${DATE_DATE}' ,5 ) AS VARCHAR(10)) /*record delay*/
GROUP BY 1,2,3,4
);

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_SUM;

CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_SUM STORED AS PARQUET AS (
SELECT CHRGD_SBSCRPN_ID
    ,CELL_SITE_ID
    ,CALL_NATION 
    ,CAST(SUM(SUM_USG) AS DECIMAL(38,6)              )     AS SUM_USG
    ,CAST(SUM(SUM_VC_MOU) AS DECIMAL(38,6)           )     AS SUM_VC_MOU
    ,CAST(SUM(SUM_VC_DURN) AS DECIMAL(38,6)          )     AS SUM_VC_DURN
    ,CAST(SUM(SUM_VC_MOU_OUTG) AS DECIMAL(38,6)      )     AS SUM_VC_MOU_OUTG
    ,CAST(SUM(SUM_VC_DURN_OUTG) AS DECIMAL(38,6)     )     AS SUM_VC_DURN_OUTG
    ,CAST(SUM(SUM_DATA_MOU) AS DECIMAL(38,6)         )     AS SUM_DATA_MOU
    ,CAST((SUM(SUM_VOL)/pow(1024,2)) AS DECIMAL(38,6))     AS SUM_VOL_MB
  --  ,CAST(SUM(NTWK_ACTY_CHRG_AMT_MAIN + NTWK_ACTY_CHRG_DEBT_AMT) AS DECIMAL(38,6))  AS SUM_REVENUE
FROM ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_TMP AS NARU
GROUP BY 1,2,3
);


DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_30D_RNK;

CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_30D_RNK STORED AS PARQUET AS (
SELECT CHRGD_SBSCRPN_ID
    ,CELL_SITE_ID
    ,CALL_NATION 
    ,SUM_USG
    ,SUM_VC_MOU
    ,SUM_VC_DURN
    ,SUM_VC_MOU_OUTG
    ,SUM_VC_DURN_OUTG
    ,SUM_DATA_MOU
    ,SUM_VOL_MB
    ,ROW_NUMBER() OVER(PARTITION BY USG.CHRGD_SBSCRPN_ID 
                       ORDER BY 
					            CASE WHEN USG.CELL_SITE_ID IS NOT NULL THEN 1 ELSE 2 END,
					            CASE WHEN USG.SUM_VOL_MB > 50 AND USG.SUM_VC_DURN = 0 AND USG.SUM_VC_DURN_OUTG = 0 
                                          THEN USG.SUM_VOL_MB
                                     WHEN USG.SUM_VC_DURN > 0 OR  USG.SUM_VC_DURN_OUTG > 0 
                                          THEN  USG.SUM_VC_DURN_OUTG
                                         ELSE 0 END DESC nulls last,
                       SUM_VC_MOU + SUM_DATA_MOU desc nulls last, USG.CELL_SITE_ID nulls last ) AS CSITE_RANK
FROM ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_SUM AS USG
);
