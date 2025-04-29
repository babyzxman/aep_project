/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_AGG_VAS_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_AGG_VAS_MONTHLY
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_AGG_VAS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.          2025-04-18     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
DROP TABLE IF EXISTS EDMTMP.TRU_AGG_VAS;
CREATE TABLE EDMTMP.TRU_AGG_VAS LIKE EDMACS.SL_AGG_VAS INCLUDING PROJECTIONS;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.TRU_AGG_VAS
(
  BUY_DATE,
  BUY_TM_KEY_DAY,
  BUY_TM_KEY_MTH,
  PARTNER_CODE,
  GROUP_DEALER_CODE,
  PACKAGE_CODE,
  CHANNEL,
  PACKAGE_AMOUNT,
  PARTNER_CCAATT,
  SUM_PACKAGE_AMOUNT_EXCL_VAT,
  SUM_PACKAGE_AMOUNT_INCL_VAT,
  CCAATT,
  CHARGING_TYPE,
  CUSTOMER_TYPE,
  CUSTOMER_COMPANY,
  NO_TRANSACTION,
  PARTNER_NAME,
  BU_SUB_CHANNEL_CODE,
  BU_SUB_CHANNEL_2,
  BU_CHANNEL_CODE,
  TDS_SUB_CHANNEL_CODE,
  TDS_CHANNEL_CODE,
  HIERARCHY_CODE,
  HIERARCHY_NAME,
  ROUTE,
  SOURCE_DL_IND,
  FUNCTION_VAS,
  PACKAGE_DESC,
  PACKAGE_TYPE,
  DISCOUNT_IND,
  NEW_SALE_IND,
  FILENAME,
  DATA_SOURCE,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  BUY_DATE,
  BUY_TM_KEY_DAY,
  BUY_TM_KEY_MTH,
  PARTNER_CODE,
  GROUP_DEALER_CODE,
  PACKAGE_CODE,
  CHANNEL,
  PACKAGE_AMOUNT,
  PARTNER_CCAATT,
  SUM_PACKAGE_AMOUNT_EXCL_VAT,
  SUM_PACKAGE_AMOUNT_INCL_VAT,
  CCAATT,
  CHARGING_TYPE,
  CUSTOMER_TYPE,
  CUSTOMER_COMPANY,
  NO_TRANSACTION,
  PARTNER_NAME,
  BU_SUB_CHANNEL_CODE,
  BU_SUB_CHANNEL_2,
  BU_CHANNEL_CODE,
  TDS_SUB_CHANNEL_CODE,
  TDS_CHANNEL_CODE,
  HIERARCHY_CODE,
  HIERARCHY_NAME,
  ROUTE,
  SOURCE_DL_IND,
  FUNCTION_VAS,
  PACKAGE_DESC,
  PACKAGE_TYPE,
  DISCOUNT_IND,
  NEW_SALE_IND,
  FILENAME,
  SOURCE AS DATA_SOURCE,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_AGG_VAS WHERE VC_PAR_KEY BETWEEN CAST(DATE_TRUNC('month', TO_DATE('${DATE_DATE}', 'YYYY-MM-DD')) AS DATE) AND TO_DATE('${DATE_DATE}', 'YYYY-MM-DD');

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
    'EDMTMP.TRU_AGG_VAS'
    ,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMM01') AS INT)
    ,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
    ,'EDMACS.SL_AGG_VAS'
    );
    

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_AGG_VAS;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_AGG_VAS;
