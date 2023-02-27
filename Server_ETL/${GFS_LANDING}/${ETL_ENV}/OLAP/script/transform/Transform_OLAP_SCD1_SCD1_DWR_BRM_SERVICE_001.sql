
/* #######################################################################
#  Script Name   :  Transform_OLAP_SCD1_SCD1_DWR_BRM_SERVICE.sql
#  Project       :  DTAC - AEP
#  Area          :  SCD1
#  Process Name  :  SCD1_DWR_BRM_SERVICE
#  Team          :  N/A
#  Developer     :  Narikorn P.
#  SA            :  Paradee 
#  Description   :  
#  ---------------------------------------------------------------------
#  Source table  :  ${DB_ODS}.DWO_BRM_SERVICE
#  ---------------------------------------------------------------------
#  Target Table  :  ${DB_BASE}.DWR_BRM_SERVICE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Narikorn P.      2022-08-22         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */
/* -------------------------------------------------------------
 -- CREATE TEMP TABLE TO FIND ODS RECORD CHANGE
 ----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_ODS_RCRD_CHANGE ON COMMIT PRESERVE ROWS AS
SELECT
	ODS.*
FROM ${DB_ODS}.DWO_BRM_SERVICE AS ODS
LEFT JOIN ${DB_BASE}.DWR_BRM_SERVICE AS TGT 
        ON ODS.SERVICE_POID = TGT.SERVICE_POID
	AND ODS.EFFECTIVE_DATE_TIME = TGT.EFFECTIVE_DATE_TIME
WHERE (TGT.SERVICE_POID IS NULL -- New Record
	OR (TGT.SERVICE_POID IS NOT NULL
	AND (COALESCE(ODS.LAST_MODIFY_DATE_TIME, '9999-12-31 23:59:59') <> COALESCE(TGT.LAST_MODIFY_DATE_TIME, '9999-12-31 23:59:59')))) -- Record Changed
AND ODS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE;

/* -------------------------------------------------------------
 -- CREATE TEMP TABLE TEMP_DWL_PRIMARY_MSISDN_LKP
 ----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWL_PRIMARY_MSISDN_LKP ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT
        SKEY_SUB_ID
        ,SUB_ID
        ,MSISDN_ENCR
FROM ${DB_ODS}.DWL_PRIMARY_MSISDN_LKP AS PML
INNER JOIN TEMP_ODS_RCRD_CHANGE AS ODS
        ON SPLIT_PART(ODS.ACCOUNT_NUMBER, '_', 1) = PML.SUB_ID
	AND ODS.MSISDN = PML.MSISDN_ENCR;

/* -------------------------------------------------------------
 -- TRUNCATE TABLE DTPVTB.DWR_BRM_SERVICE
 ----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

/* -------------------------------------------------------------
 -- INSERT INTO TABLE DTPVTB.DWR_BRM_SERVICE
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
        SERVICE_POID
        ,EFFECTIVE_DATE_TIME
        ,EXPIRE_DATE_TIME
        ,SUBSCRIBER_STATE
        ,SUBSCRIBER_TYPE
        ,SUBSCRIBER_MAIN_ACCOUNT_OBJ
        ,PREFERRED_LANG
        ,AUTO_BORROW_FLAG
        ,MSISDN
        ,IMSI
        ,ACCOUNT_NUMBER_ORIGINAL
        ,ACCOUNT_NUMBER
        ,SUBSCRIBER_STATE_EXPIRATION_DATE_TIME
        ,BUSINESS_PROFILE_ID
        ,CREATE_DATE_TIME
        ,LAST_MODIFY_DATE_TIME
        ,SBSCRPN_ID
        ,FILE_NAME
        ,FILE_DATE
        ,BUSINESS_DATE
)
SELECT
        ODS.SERVICE_POID
        ,ODS.EFFECTIVE_DATE_TIME
        ,ODS.EXPIRE_DATE_TIME
        ,ODS.SUBSCRIBER_STATE
        ,ODS.SUBSCRIBER_TYPE
        ,ODS.SUBSCRIBER_MAIN_ACCOUNT_OBJ
        ,ODS.PREFERRED_LANG
        ,ODS.AUTO_BORROW_FLAG
        ,ODS.MSISDN
        ,ODS.IMSI
        ,ODS.ACCOUNT_NUMBER AS ACCOUNT_NUMBER_ORIGINAL
        ,SPLIT_PART(ODS.ACCOUNT_NUMBER, '_', 1) AS ACCOUNT_NUMBER
        ,ODS.SUBSCRIBER_STATE_EXPIRATION_DATE_TIME
        ,ODS.BUSINESS_PROFILE_ID
        ,ODS.CREATE_DATE_TIME
        ,ODS.LAST_MODIFY_DATE_TIME
        ,LKP.SKEY_SUB_ID AS SBSCRPN_ID
        ,ODS.FILE_NAME
        ,ODS.FILE_DATE
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_ODS_RCRD_CHANGE AS ODS
LEFT JOIN TEMP_DWL_PRIMARY_MSISDN_LKP AS LKP
        ON SPLIT_PART(ODS.ACCOUNT_NUMBER, '_', 1) = LKP.SUB_ID
	AND ODS.MSISDN = LKP.MSISDN_ENCR;
