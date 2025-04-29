/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_PREP_NRT_CS_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_FCT_PREP_NRT_CS
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_PREP_NRT_CS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.          2025-03-20     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.DROP AND CREATE EDMTMP.table_name 
DROP TABLE IF EXISTS EDMTMP.TRU_FCT_PREP_NRT_CS;
CREATE TABLE EDMTMP.TRU_FCT_PREP_NRT_CS LIKE EDMACS.SL_FCT_PREP_NRT_CS INCLUDING PROJECTIONS;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.TRU_FCT_PREP_NRT_CS
(
  ACTV_TM_KEY_DAY,
  ACTV_TM_KEY_DAY_HR,
  ACTV_TM_KEY_HR,
  ACTIVITY_TYPE_CODE,
  MSISDN,
  ORIG_SIM,
  ORIG_IMSI,
  FIRST_ACTV_PP_CODE,
  FIRST_ACTV_PP_DESC,
  SIM_OWNER_CODE,
  HPA_PPN_TM_KEY_HR,
  HPA_UPD_TM_KEY_HR,
  BSNS_INTRACN_ITEM_ID,
  BSNS_INTRACN_ID,
  ACTN,
  REF_CUST_ID,
  REF_CMPNY_CD,
  SIM_SRL_NBR,
  ITEM_STAT,
  OITEM_PPN_TM_KEY_HR,
  PARTNER_CODE,
  PARTNER_CODE_IND,
  MAX_ACTV_TM_KEY_HR,
  TOPUP_AMT,
  TOPPING_AMT,
  MAX_TPUP_TM_KEY_HR,
  MAX_TOPPING_TM_KEY_HR,
  TDS_SUB_CHANNEL_CODE,
  BU_SUB_CHANNEL_CODE,
  PARTNER_SCAB_CODE,
  PARTNER_CCAATT,
  CS20,
  CS20P,
  CS90,
  CS90P,
  CS150,
  VAS_SUBS,
  VAS_AMT,
  ST_LOAD_TM_KEY_DAY,
  ST_DEALER_CODE,
  PARTNER_CODE2,
  PARTNER_CODE_IND2,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  ACTV_TM_KEY_DAY,
  ACTV_TM_KEY_DAY_HR,
  ACTV_TM_KEY_HR,
  ACTIVITY_TYPE_CODE,
  MSISDN,
  ORIG_SIM,
  ORIG_IMSI,
  FIRST_ACTV_PP_CODE,
  FIRST_ACTV_PP_DESC,
  SIM_OWNER_CODE,
  HPA_PPN_TM_KEY_HR,
  HPA_UPD_TM_KEY_HR,
  BSNS_INTRACN_ITEM_ID,
  BSNS_INTRACN_ID,
  ACTN,
  REF_CUST_ID,
  REF_CMPNY_CD,
  SIM_SRL_NBR,
  ITEM_STAT,
  OITEM_PPN_TM_KEY_HR,
  PARTNER_CODE,
  PARTNER_CODE_IND,
  MAX_ACTV_TM_KEY_HR,
  TOPUP_AMT,
  TOPPING_AMT,
  MAX_TPUP_TM_KEY_HR,
  MAX_TOPPING_TM_KEY_HR,
  TDS_SUB_CHANNEL_CODE,
  BU_SUB_CHANNEL_CODE,
  PARTNER_SCAB_CODE,
  PARTNER_CCAATT,
  CS20,
  CS20P,
  CS90,
  CS90P,
  CS150,
  VAS_SUBS,
  VAS_AMT,
  ST_LOAD_TM_KEY_DAY,
  ST_DEALER_CODE,
  PARTNER_CODE2,
  PARTNER_CODE_IND2,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_PREP_NRT_CS WHERE VC_PAR_KEY BETWEEN CAST(DATE_TRUNC('month', TO_DATE('${DATE_DATE}', 'YYYY-MM-DD')) AS DATE) AND TO_DATE('${DATE_DATE}', 'YYYY-MM-DD');

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
    'EDMTMP.TRU_FCT_PREP_NRT_CS'
    ,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
    ,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD') , 'YYYYMMDD') AS INT)
    ,'EDMACS.SL_FCT_PREP_NRT_CS'
    );
    

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_FCT_PREP_NRT_CS;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_FCT_PREP_NRT_CS;
