/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DMS_D_MASTER_PRODUCT.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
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
#  1.0		Kanokwan R.	           30-07-2020	   Initial Version

########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => DMS_D_MASTER_PRODUCT_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DMS_D_MASTER_PRODUCT_TEMP ON COMMIT PRESERVE ROWS AS 
SELECT PROD_SKU.PRODUCT_CODE AS PROD_SKU_ID
	,PROD_SKU.PRODUCT_CODE AS PROD_SKU_CD
	,PROD_SKU.PRODUCT_NAME AS PROD_SKU_NM
	,PG_TYP.PRODCT_GROP_ID AS PROD_TYPE_CD
	,PG_TYP.PRODCT_GROP_NAME AS PROD_TYPE_NM
	,PG_TYP.PRODCT_PART_GROP AS PROD_TYPE_PART_GRP
	,PG_TYP.PRODCT_SIM_CODE AS PROD_TYPE_SIM_CODE
	,PG_PRD.PRODCT_GROP_ID AS PROD_CD
	,PG_PRD.PRODCT_GROP_NAME AS PROD_NM
	,PG_GRP.PRODCT_GROP_ID AS PROD_GRP_CD
	,PG_GRP.PRODCT_GROP_NAME AS PROD_GRP_NM
	,PG_ERP.PRODCT_GROP_DESCRPTN AS PROD_GRP_TYPE
	,'${DATE_DATE}'::date AS BUSINESS_DATE

	
FROM ${DB_ODS}.dim_dms_product_master PROD_SKU

LEFT JOIN (SELECT * 
           FROM   ${DB_ODS}.dim_dms_product_master
            WHERE  PRODUCT_CODE IS NOT NULL 
            AND PRODCT_GROP_ID IS NOT NULL 
            AND FILE_DATE = '${DATE_DATE}'::date
           ) AS PGA_TYP
ON  PROD_SKU.PRODUCT_CODE = PGA_TYP.PRODUCT_CODE

LEFT JOIN (SELECT * 
			FROM   ${DB_ODS}.dim_dms_prodct_grop
			WHERE  STATUS = 'Y' AND PRODCT_GROP_ID IS NOT NULL
			AND FILE_DATE = '${DATE_DATE}'::date
			) AS PG_TYP
ON PGA_TYP.PRODCT_GROP_ID = PG_TYP.PRODCT_GROP_ID 

LEFT JOIN (SELECT * 
			FROM   ${DB_ODS}.dim_dms_prodct_grop
			WHERE  PRODCT_GROP = 'TYPE' AND STATUS='Y' 
			AND FILE_DATE = '${DATE_DATE}'::date
			) AS PRGH_PRD  /* Name = 'DMS Product - Product Type' */
ON PG_TYP.PRODCT_GROP_ID = PRGH_PRD.PRODCT_GROP_ID  

LEFT JOIN  (SELECT * 
			FROM   ${DB_ODS}.dim_dms_prodct_grop
			WHERE  STATUS = 'Y' AND PRODCT_GROP_ID IS NOT NULL
			AND FILE_DATE = '${DATE_DATE}'::date
			) AS PG_PRD
ON PRGH_PRD.PRODCT_GROP_PARNT_ID = PG_PRD.PRODCT_GROP_ID 

LEFT JOIN (SELECT * 
           FROM   ${DB_ODS}.dim_dms_prodct_grop
           WHERE  PRODCT_GROP = 'PROCT' AND STATUS='Y' 
           AND FILE_DATE = '${DATE_DATE}'::date
           ) AS PRGH_GRP /* Name = 'DMS Product Group - Product' */
ON PG_PRD.PRODCT_GROP_ID = PRGH_GRP.PRODCT_GROP_ID

LEFT JOIN (SELECT * 
           FROM   ${DB_ODS}.dim_dms_prodct_grop
           WHERE  STATUS = 'Y' AND PRODCT_GROP_ID IS NOT NULL
           AND FILE_DATE = '${DATE_DATE}'::date
          ) AS PG_GRP
ON PRGH_GRP.PRODCT_GROP_PARNT_ID = PG_GRP.PRODCT_GROP_ID 

LEFT JOIN (SELECT * 
           FROM   ${DB_ODS}.dim_dms_prodct_grop
           WHERE  PRODCT_GROP_TYPE is not null 
           AND FILE_DATE = '${DATE_DATE}'::date
          ) AS PRGH_ERP  /** PROD_GRP_REL_RSN_NM = 'DMS ERP Group' **/
ON PG_TYP.PRODCT_GROP_ID = PRGH_ERP.PRODCT_GROP_ID

LEFT JOIN (SELECT * 
           FROM ${DB_ODS}.dim_dms_prodct_grop
           WHERE  STATUS = 'Y' AND PRODCT_GROP_ID IS NOT NULL
           AND FILE_DATE = '${DATE_DATE}'::date
           ) AS PG_ERP
ON PRGH_ERP.PRODCT_GROP_PARNT_ID = PG_ERP.PRODCT_GROP_ID

WHERE PROD_SKU.FILE_DATE = '${DATE_DATE}'::date;


/* -------------------------------------------------------------
 --Insert table  => DMS_D_MASTER_PRODUCT_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
PROD_SKU_ID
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
SELECT 
PROD_SKU_ID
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

FROM DMS_D_MASTER_PRODUCT_TEMP ;