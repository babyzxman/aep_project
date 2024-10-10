/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_DIM_SHOP_STAFF_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_DIM_SHOP_STAFF_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_DIM_SHOP_STAFF
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDWACS.SL_DIM_SHOP_STAFF;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_DIM_SHOP_STAFF
(
    KEY_MTH 
    ,EMP_ID 
    ,FIRST_NM_TH 
    ,LAST_NM_TH 
    ,FIRST_NM_EN 
    ,LAST_NM_EN 
    ,POSITION 
    ,EMP_TYPE 
    ,EMP_TYPE_1 
    ,EMP_TYPE_2 
    ,SHOP_CD 
    ,START_DT 
    ,END_DT 
    ,EMP_NM_TH 
    ,EMP_NM_EN 
    ,EXTRA_COMM_DAY 
    ,EMP_WALLET 
    ,COMPANY_CD 
    ,RET_MULTI_SKILL 
    ,LEAVE_RSN 
    ,SHOP_CD_MAP 
    ,HD_LOADDATE 
    ,SOURCE 
    ,PAR_KEY 
    ,SRC_CTGRY_IND 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT    
    KEY_MTH 
    ,EMP_ID 
    ,FIRST_NM_TH 
    ,LAST_NM_TH 
    ,FIRST_NM_EN 
    ,LAST_NM_EN 
    ,POSITION 
    ,EMP_TYPE 
    ,EMP_TYPE_1 
    ,EMP_TYPE_2 
    ,SHOP_CD 
    ,START_DT 
    ,END_DT 
    ,EMP_NM_TH 
    ,EMP_NM_EN 
    ,EXTRA_COMM_DAY 
    ,EMP_WALLET 
    ,COMPANY_CD 
    ,RET_MULTI_SKILL 
    ,LEAVE_RSN 
    ,SHOP_CD_MAP 
    ,HD_LOADDATE  
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,SRC_CTGRY_IND
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_DIM_SHOP_STAFF
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






