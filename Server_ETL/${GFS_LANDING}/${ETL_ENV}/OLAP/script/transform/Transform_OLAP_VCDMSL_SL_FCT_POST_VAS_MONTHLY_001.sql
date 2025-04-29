/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_POST_VAS_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_FCT_POST_VAS_MONTHLY
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_POST_VAS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.          2025-03-19     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
DROP TABLE IF EXISTS EDMTMP.TRU_FCT_POST_VAS;
CREATE TABLE EDMTMP.TRU_FCT_POST_VAS LIKE EDMACS.SL_FCT_POST_VAS INCLUDING PROJECTIONS;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.TRU_FCT_POST_VAS
(
  RPT_KEY,
  BUY_TM_KEY_DAY,
  CANCEL_TM_KEY_DAY,
  SUBS_TYPE,
  PROD_KEY,
  SUBS_KEY,
  ACTV_TM_KEY_DAY,
  NEW_SALE_IND,
  GROUP_CUSTOMER,
  PACKAGE_CODE,
  PACKAGE_DESC,
  CHARGE_TYPE,
  CHANNEL,
  VAS_AMT,
  VAS_AMT_INC_VAT,
  DISCOUNT_AMT,
  ACTIVITY_TYPE,
  VAS_DEALER_CODE,
  VAS_SALES_CODE,
  SMB_PARTNER_CODE,
  MVP_USSD_CODE,
  MVP_PARTNER_CODE,
  MAN_PARTNER_CODE,
  PARTNER_CODE,
  TDS_SUB_PRODUCT_CODE,
  M_SCAB_CODE,
  BU_SUB_CHANNEL_CODE,
  TDS_SUB_CHANNEL_CODE,
  TDS_SP_CHANNEL_CODE,
  NO_OF_VAS,
  TRANS_ID,
  REF_TRANS_ID,
  REF_CHANNEL_TRANS_ID,
  PACK_GROUP,
  PACK_SUB_GROUP,
  PACKAGE_CATEGORY,
  FILENAME,
  DATA_SOURCE,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  RPT_KEY,
  BUY_TM_KEY_DAY,
  CANCEL_TM_KEY_DAY,
  SUBS_TYPE,
  PROD_KEY,
  SUBS_KEY,
  ACTV_TM_KEY_DAY,
  NEW_SALE_IND,
  GROUP_CUSTOMER,
  PACKAGE_CODE,
  PACKAGE_DESC,
  CHARGE_TYPE,
  CHANNEL,
  VAS_AMT,
  VAS_AMT_INC_VAT,
  DISCOUNT_AMT,
  ACTIVITY_TYPE,
  VAS_DEALER_CODE,
  VAS_SALES_CODE,
  SMB_PARTNER_CODE,
  MVP_USSD_CODE,
  MVP_PARTNER_CODE,
  MAN_PARTNER_CODE,
  PARTNER_CODE,
  TDS_SUB_PRODUCT_CODE,
  M_SCAB_CODE,
  BU_SUB_CHANNEL_CODE,
  TDS_SUB_CHANNEL_CODE,
  TDS_SP_CHANNEL_CODE,
  NO_OF_VAS,
  TRANS_ID,
  REF_TRANS_ID,
  REF_CHANNEL_TRANS_ID,
  PACK_GROUP,
  PACK_SUB_GROUP,
  PACKAGE_CATEGORY,
  FILENAME,
  DATA_SOURCE,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_POST_VAS WHERE VC_PAR_KEY BETWEEN CAST(DATE_TRUNC('month', TO_DATE('${DATE_DATE}', 'YYYY-MM-DD')) AS DATE) AND TO_DATE('${DATE_DATE}', 'YYYY-MM-DD');

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_FCT_POST_VAS'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMM01') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_POST_VAS'
);


--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_FCT_POST_VAS;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_FCT_POST_VAS;
