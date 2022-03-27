/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_D_MASTER_PRODUCT_DISCOVERY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_D_MASTER_PRODUCT_DISCOVERY
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DMS_D_MASTER_PRODUCT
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.	         29-04-2021	   Initial Version
#  ---------------------------------------------------------------------*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DMS_D_MASTER_PRODUCT
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DMS_D_MASTER_PRODUCT ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT
	 	DCV.PRODUCT_CODE AS PROD_SKU_ID,
        DCV.PRODUCT_CODE AS PROD_SKU_CD,
        DCV.PRODUCT_NAME AS PROD_SKU_NM,
        CAST(NULL AS NUMERIC) AS PROD_TYPE_CD,
        NULL AS PROD_TYPE_NM,
        NULL AS PROD_TYPE_PART_GRP,
        NULL AS PROD_TYPE_SIM_CODE,
        CAST(NULL AS NUMERIC) AS PROD_CD,
        NULL AS PROD_NM,
        CAST(NULL AS NUMERIC) AS PROD_GRP_CD,
        NULL AS PROD_GRP_NM,
        NULL AS PROD_GRP_TYPE
        
FROM  ${DB_ODS}.DIM_DCVRY_PRODUCT_SKU DCV
WHERE DCV.FILE_DATE = '${DATE_DATE}'::DATE
AND   DCV.PRODUCT_CODE NOT IN (SELECT PRODUCT_CODE FROM ${DB_ODS}.DIM_DMS_PRODUCT_MASTER WHERE FILE_DATE = '${DATE_DATE}'::DATE)
;

/* -------------------------------------------------------------
 --Insert/Update => DMS_D_MASTER_PRODUCT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(  PROD_SKU_ID
  ,PROD_SKU_CD
  ,PROD_SKU_NM
  ,PROD_TYPE_CD
  ,PROD_TYPE_NM
  ,PROD_TYPE_PART_GRP
  ,PROD_TYPE_SIM_CODE
  ,PROD_CD
  ,PROD_NM
  ,PROD_GRP_CD
  ,PROD_GRP_NM
  ,PROD_GRP_TYPE
  ,BUSINESS_DATE
)
SELECT  DMR.PROD_SKU_ID        AS PROD_SKU_ID
       ,DMR.PROD_SKU_CD        AS PROD_SKU_CD
       ,DMR.PROD_SKU_NM        AS PROD_SKU_NM
       ,DMR.PROD_TYPE_CD       AS PROD_TYPE_CD
       ,DMR.PROD_TYPE_NM       AS PROD_TYPE_NM
       ,DMR.PROD_TYPE_PART_GRP AS PROD_TYPE_PART_GRP
       ,DMR.PROD_TYPE_SIM_CODE AS PROD_TYPE_SIM_CODE
       ,DMR.PROD_CD            AS PROD_CD
       ,DMR.PROD_NM            AS PROD_NM
       ,DMR.PROD_GRP_CD        AS PROD_GRP_CD
       ,DMR.PROD_GRP_NM        AS PROD_GRP_NM
       ,DMR.PROD_GRP_TYPE      AS PROD_GRP_TYPE     
       ,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
	  
FROM  TEMP_DMS_D_MASTER_PRODUCT DMR
;