/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_PREP_PRICE_PLAN_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_PREP_PRICE_PLAN_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_PREP_PRICE_PLAN
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-04-02         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_PREP_PRICE_PLAN
DROP TABLE IF EXISTS EDMTMP.SL_DIM_PREP_PRICE_PLAN;

--2.CREATE TABLE EDMTMP.SL_DIM_PREP_PRICE_PLAN
CREATE TABLE EDMTMP.SL_DIM_PREP_PRICE_PLAN LIKE EDMACS.SL_DIM_PREP_PRICE_PLAN INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_DIM_PREP_PRICE_PLAN as select from EDWOACS.TRU_DIM_PREP_PRICE_PLAN_CDS
INSERT INTO EDMTMP.SL_DIM_PREP_PRICE_PLAN (
    PP_CODE_SID
    ,PP_CODE
    ,PP_DESC
    ,GP_TARRIF
    ,GP_SIM_TYPE
    ,SIM_TYPE
    ,SEGMENT_TYPE
    ,PAIR_NUMBER
    ,SALES_TYPE
    ,WCM_GP_CUR
    ,WCM_GP_M_1
    ,WCM_GP_M_2
    ,ACTIVATION_TYPE
    ,INITIAL_BOBUS
    ,SIM_PRICE
    ,N2P
    ,PP_ST_IN_REPORT
    ,COMPANY_CODE
    ,VERSION
    ,BEG_EFF_DATE
    ,END_EFF_DATE
    ,FLAG_DSP
    ,FLAG_DSO
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    PP_CODE_SID
    ,PP_CODE
    ,PP_DESC
    ,GP_TARRIF
    ,GP_SIM_TYPE
    ,SIM_TYPE
    ,SEGMENT_TYPE
    ,PAIR_NUMBER
    ,SALES_TYPE
    ,WCM_GP_CUR
    ,WCM_GP_M_1
    ,WCM_GP_M_2
    ,ACTIVATION_TYPE
    ,INITIAL_BOBUS
    ,SIM_PRICE
    ,N2P
    ,PP_ST_IN_REPORT
    ,COMPANY_CODE
    ,VERSION
    ,BEG_EFF_DATE
    ,END_EFF_DATE
    ,FLAG_DSP
    ,FLAG_DSO
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_PREP_PRICE_PLAN_CDS;

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_PREP_PRICE_PLAN;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_PREP_PRICE_PLAN'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_PREP_PRICE_PLAN'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_PREP_PRICE_PLAN
DROP TABLE IF EXISTS EDMTMP.SL_DIM_PREP_PRICE_PLAN;

--6.truncate EDWOACS.TRU_DIM_PREP_PRICE_PLAN_CDS
--TRUNCATE TABLE EDWOACS.TRU_DIM_PREP_PRICE_PLAN_CDS;
