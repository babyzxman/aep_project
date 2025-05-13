/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TOL_DISC_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_TOL_DISC_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_TOL_DISC
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-21         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TOL_DISC
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TOL_DISC;

--2.CREATE TABLE EDMTMP.SL_DIM_TOL_DISC
CREATE TABLE EDMTMP.SL_DIM_TOL_DISC LIKE EDMACS.SL_DIM_TOL_DISC INCLUDING PROJECTIONS;


--3.insert TABLE EDMTMP.SL_DIM_TOL_DISC as select from EDWOACS.TRU_DIM_TOL_DISC
INSERT INTO EDMTMP.SL_DIM_TOL_DISC (
    EFF_TM_KEY_DAY
    ,BSNS_INTRACN_ITEM_ID
    ,REF_PROD_NBR
    ,PCHSE_ORDR_NBR
    ,BSNS_INTRACN_ID
    ,CPC_PROD_OFR_CD
    ,PROD_OFR_NM
    ,EFF_DT
    ,EXP_DT
    ,DISCOUNT_TYPE
    ,DIS_GRP
    ,P_DIST
    ,BAHT_DIST
    ,FLAG_IGNORE
    ,FLAG_NOT_SHOW
    ,REMARKS
    ,DISCOUNT_CD
    ,DISCOUNT_NM
    ,ACTN_CD
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    EFF_TM_KEY_DAY
    ,BSNS_INTRACN_ITEM_ID
    ,REF_PROD_NBR
    ,PCHSE_ORDR_NBR
    ,BSNS_INTRACN_ID
    ,CPC_PROD_OFR_CD
    ,PROD_OFR_NM
    ,EFF_DT
    ,EXP_DT
    ,DISCOUNT_TYPE
    ,DIS_GRP
    ,P_DIST
    ,BAHT_DIST
    ,FLAG_IGNORE
    ,FLAG_NOT_SHOW
    ,REMARKS
    ,DISCOUNT_CD
    ,DISCOUNT_NM
    ,ACTN_CD
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TOL_DISC

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TOL_DISC;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_TOL_DISC'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TOL_DISC'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TOL_DISC
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TOL_DISC;

--6.truncate EDWOACS.TRU_DIM_TOL_DISC
--TRUNCATE TABLE EDWOACS.TRU_DIM_TOL_DISC;
