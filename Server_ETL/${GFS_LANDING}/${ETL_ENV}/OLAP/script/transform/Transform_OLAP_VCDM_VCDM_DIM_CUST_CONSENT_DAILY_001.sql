/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_DIM_CUST_CONSENT_DAILY_001.sql
#  Project         :  Cust360
#  Process name    :  VCDM_DIM_CUST_CONSENT
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.DIM_CUST_CONSENT
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_ODS}      =  EDWOACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Nattaya P.           2025-05-30      Initial Version
#  2.0		 Natthamon R.	      2025-06-09	  Develop process
#  ---------------------------------------------------------------------
########################################################################*/   

--1.truncate target table
TRUNCATE TABLE ${DB_TRG}.DIM_CUST_CONSENT;

--2.insert TABLE EDMACS.table_name as select from EDWOACS
INSERT INTO ${DB_TRG}.DIM_CUST_CONSENT
(
    KEY_DAY
    ,DATA_DT
    ,CUST_KEY
    ,CUST_TYPE_CD
    ,CONSENT_COMPANY_CD
    ,PURPOSE_CD
    ,PURPOSE_NM
    ,PURPOSE_CONVERTION
    ,CONSENT_FLAG
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
(
SELECT
    PAR_KEY AS KEY_DAY
    ,VC_PAR_KEY AS DATA_DT
    ,CAST(CUST_KEY AS NUMERIC(38,0)) AS CUST_KEY 
    ,CUST_TYP_CD AS CUST_TYPE_CD
    ,CONSENT_CMPY_CD AS CONSENT_COMPANY_CD
    ,PURPOSE AS PURPOSE_CD
    ,PURPONSE_NM AS PURPOSE_NM
    ,PURPOSE_CONVERTION AS PURPOSE_CONVERTION
    ,'Y' AS CONSENT_FLAG
    ,'TRUE' AS SOURCE 
    ,VC_PAR_KEY AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM EDWOACS.TRU_DIM_CUST_CONSENT
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE
);
