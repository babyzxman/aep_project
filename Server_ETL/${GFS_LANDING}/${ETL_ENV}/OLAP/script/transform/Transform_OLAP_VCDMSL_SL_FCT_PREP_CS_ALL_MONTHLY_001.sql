/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_PREP_CS_ALL_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDMSL_SL_FCT_PREP_CS_ALL
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_PREP_CS_ALL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.           2025-04-18     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   
--1.DROP AND CREATE EDMTMP.table_name 
DROP TABLE IF EXISTS EDMTMP.TRU_FCT_PREP_CS_ALL;
CREATE TABLE EDMTMP.TRU_FCT_PREP_CS_ALL LIKE EDMACS.SL_FCT_PREP_CS_ALL INCLUDING PROJECTIONS;

--2.INSERT INTO TABLE EDMTMP.table_name
INSERT INTO EDMTMP.TRU_FCT_PREP_CS_ALL
(
  STAGE_TM_KEY_DAY , 
  ACTIVITY_TM_KEY_DAY , 
  BUY_IN_DAY , 
  BUY_IN_MTH , 
  ACTV_TM_KEY_DAY , 
  SUBS_KEY , 
  MSISDN , 
  PROD_KEY , 
  TOPUP_QTY , 
  TOPUP_AMT , 
  TOPPING_QTY , 
  TOPPING_AMT , 
  TOTAL_QTY , 
  TOTAL_AMT , 
  SIM_PRICE , 
  SIM_PRICE_FLAG , 
  TP_AMT_N_NOAH , 
  NEW_VAS_TRX , 
  NEW_VAS_AMT , 
  NEW_VAS_TRX_1D , 
  CUST_ACCT_NBR , 
  VC_LOAD_DT , 
  VC_DATA_DT , 
  SOURCE  
)
SELECT
  STAGE_TM_KEY_DAY,
  ACTIVITY_TM_KEY_DAY,
  BUY_IN_DAY,
  BUY_IN_MTH,
  ACTV_TM_KEY_DAY,
  SUBS_KEY,
  MSISDN,
  PROD_KEY,
  TOPUP_QTY,
  TOPUP_AMT,
  TOPPING_QTY,
  TOPPING_AMT,
  TOTAL_QTY,
  TOTAL_AMT,
  SIM_PRICE,
  SIM_PRICE_FLAG,
  TP_AMT_N_NOAH,
  NEW_VAS_TRX,
  NEW_VAS_AMT,
  NEW_VAS_TRX_1D,
  CUST_ACCT_NBR,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_PREP_CS_ALL;

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_FCT_PREP_CS_ALL'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMM01') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_PREP_CS_ALL'
);

--4.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.TRU_FCT_PREP_CS_ALL;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_FCT_PREP_CS_ALL;
