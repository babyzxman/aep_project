/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_MASTER_DISCOUNT_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_MASTER_DISCOUNT_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_MASTER_DISCOUNT
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-25         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_MASTER_DISCOUNT
DROP TABLE IF EXISTS EDMTMP.SL_DIM_MASTER_DISCOUNT;

--2.CREATE TABLE EDMTMP.SL_DIM_MASTER_DISCOUNT
CREATE TABLE EDMTMP.SL_DIM_MASTER_DISCOUNT (
    CODE VARCHAR(30)
    ,NAME VARCHAR(100)
    ,P_DIST NUMERIC(8,3)
    ,BAHT_DIST NUMERIC(38,0)
    ,DISCOUNT_TYPE VARCHAR(50)
    ,DIS_GRP VARCHAR(150)
    ,FLAG_IGNORE VARCHAR(10)
    ,FLAG_NOT_SHOW VARCHAR(10)
    ,REMARKS VARCHAR(150)
    ,DISCOUNT_GROUP VARCHAR(150)
    ,BASENAME VARCHAR(256)
    ,VC_LOAD_DT TIMESTAMP
    ,VC_DATA_DT INT
    ,SOURCE VARCHAR(10)
)  PARTITION BY (SL_DIM_MASTER_DISCOUNT.VC_DATA_DT);

--3.insert TABLE EDMTMP.SL_DIM_MASTER_DISCOUNT as select from EDWOACS.TRU_DIM_MASTER_DISCOUNT
INSERT INTO EDMTMP.SL_DIM_MASTER_DISCOUNT (
    CODE
    ,NAME
    ,P_DIST
    ,BAHT_DIST
    ,DISCOUNT_TYPE
    ,DIS_GRP
    ,FLAG_IGNORE
    ,FLAG_NOT_SHOW
    ,REMARKS
    ,DISCOUNT_GROUP
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    CODE
    ,NAME
    ,P_DIST
    ,BAHT_DIST
    ,DISCOUNT_TYPE
    ,DIS_GRP
    ,FLAG_IGNORE
    ,FLAG_NOT_SHOW
    ,REMARKS
    ,DISCOUNT_GROUP
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_MASTER_DISCOUNT;

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_MASTER_DISCOUNT;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_MASTER_DISCOUNT'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_MASTER_DISCOUNT'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_MASTER_DISCOUNT
DROP TABLE IF EXISTS EDMTMP.SL_DIM_MASTER_DISCOUNT;

--6.truncate EDWOACS.TRU_DIM_MASTER_DISCOUNT
--TRUNCATE TABLE EDWOACS.TRU_DIM_MASTER_DISCOUNT;
