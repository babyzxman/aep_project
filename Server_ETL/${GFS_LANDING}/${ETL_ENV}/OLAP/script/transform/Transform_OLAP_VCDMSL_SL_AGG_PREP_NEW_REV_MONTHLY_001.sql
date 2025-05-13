/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_AGG_PREP_NEW_REV_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDMSL_SL_AGG_PREP_NEW_REV_MONTHLY
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_AGG_PREP_NEW_REV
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
DROP TABLE IF EXISTS EDMTMP.TRU_AGG_PREP_NEW_REV;
CREATE TABLE EDMTMP.TRU_AGG_PREP_NEW_REV LIKE EDMACS.SL_AGG_PREP_NEW_REV INCLUDING PROJECTIONS;

--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE EDMTMP.TRU_AGG_PREP_NEW_REV;
INSERT INTO EDMTMP.TRU_AGG_PREP_NEW_REV
(
  PROD_KEY,
  MSISDN,
  SUBS_KEY,
  CDS_SUBS_KEY,
  CALL_TM_KEY_DAY,
  REV_IN_MTH,
  SUBS_ACTV_TM_KEY_DAY,
  STAGE_TM_KEY_DAY,
  TOT_AMT_EXCL_VAT,
  TOT_AMT_EXCL_VAT_SMS_CONTENT,
  TOT_AMT_EXCL_VAT_PPU,
  TOT_AMT_EXCL_VAT_VAS_MAIN,
  TOT_AMT_EXCL_VAT_VAS_RC,
  TOT_AMT_EXCL_VAT_VAS_CASH,
  TOT_AMT_EXCL_VAT_SERVICE_REV,
  TOT_AMT_INCL_V_SMS_CONTENT,
  TOT_AMT_INCL_V_PPU,
  TOT_AMT_INCL_V_VAS_MAIN,
  TOT_AMT_INCL_V_VAS_RC,
  TOT_AMT_INCL_V_VAS_CASH,
  TOT_AMT_INCL_V_SERVICE_REV,
  TOT_AMT_INCL_V_CASHBACK,
  LOAD_TM_KEY_DAY,
  VC_LOAD_DT ,
  VC_DATA_DT ,
  SOURCE
)
SELECT
  PROD_KEY,
  MSISDN,
  SUBS_KEY,
  CDS_SUBS_KEY,
  CALL_TM_KEY_DAY,
  REV_IN_MTH,
  SUBS_ACTV_TM_KEY_DAY,
  STAGE_TM_KEY_DAY,
  TOT_AMT_EXCL_VAT,
  TOT_AMT_EXCL_VAT_SMS_CONTENT,
  TOT_AMT_EXCL_VAT_PPU,
  TOT_AMT_EXCL_VAT_VAS_MAIN,
  TOT_AMT_EXCL_VAT_VAS_RC,
  TOT_AMT_EXCL_VAT_VAS_CASH,
  TOT_AMT_EXCL_VAT_SERVICE_REV,
  TOT_AMT_INCL_V_SMS_CONTENT,
  TOT_AMT_INCL_V_PPU,
  TOT_AMT_INCL_V_VAS_MAIN,
  TOT_AMT_INCL_V_VAS_RC,
  TOT_AMT_INCL_V_VAS_CASH,
  TOT_AMT_INCL_V_SERVICE_REV,
  TOT_AMT_INCL_V_CASHBACK,
  LOAD_TM_KEY_DAY,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE

FROM EDWOACS.TRU_AGG_PREP_NEW_REV WHERE VC_PAR_KEY BETWEEN CAST(DATE_TRUNC('month', TO_DATE('${DATE_DATE}', 'YYYY-MM-DD')) AS DATE) AND TO_DATE('${DATE_DATE}', 'YYYY-MM-DD');

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_AGG_PREP_NEW_REV'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMM01') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
,'EDMACS.SL_AGG_PREP_NEW_REV'
);


--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_AGG_PREP_NEW_REV;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_AGG_PREP_NEW_REV;
