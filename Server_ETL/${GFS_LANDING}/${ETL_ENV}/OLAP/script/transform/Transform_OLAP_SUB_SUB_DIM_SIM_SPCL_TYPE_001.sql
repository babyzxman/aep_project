/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_SIM_SPCL_TYPE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_SIM_SPCL_TYPE
#  Team            :  BI
#  Developer       :  Jenjira L.
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_SIM_SPCL_TYPE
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
#  1.0		Jenjira L.	           28-08-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --CREATE TEMP TABLE 
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_DIM_SIM_SPCL_TYPE 
ON COMMIT PRESERVE ROWS AS
SELECT 
		 SPCL_TYPE AS SIM_SPCL_TYPE_CD
		,SPCL_DESC AS SIM_SPCL_TYPE_NM
		,CASE WHEN  TRIM(DIST_TYPE) = 'T' THEN 'Trade SIM'
                WHEN TRIM(DIST_TYPE) = 'S' THEN 'Smart SIM' 
                WHEN TRIM(DIST_TYPE) = 'I' THEN 'Internal Use' 
            	ELSE 'Other SIM'
       			END AS SIM_DIST_TYPE
		,CASE WHEN UPPER(SPCL_DESC) LIKE '%MASS%' THEN 'Mass SIM'
               WHEN UPPER(SPCL_DESC) LIKE '%TOUR%' 
                   OR UPPER(SPCL_DESC) LIKE '%FOREIGN%' 
                   OR UPPER(SPCL_DESC) LIKE '%HOLIDAY%' 
                   OR UPPER(SPCL_DESC) LIKE '%TOURGUIDE%'  THEN 'Tourist SIM'
               WHEN SPCL_DESC LIKE '%MM%' 
                   OR UPPER(SPCL_DESC) LIKE '%MYANMAR%'  
                   OR UPPER(SPCL_DESC) LIKE '%BURMESE%' 
                   OR SPCL_TYPE IN ('D21', 'D22', 'D23') THEN 'Migrant SIM'
               WHEN UPPER(SPCL_DESC) LIKE '%LAO%' THEN 'Migrant SIM'
               WHEN SPCL_DESC LIKE '%CM%' 
                   OR UPPER(SPCL_DESC) LIKE '%CAMBODIA%' 
                   OR UPPER(SPCL_DESC) LIKE '%KHMER%' THEN  'Migrant SIM'
               ELSE 'Mass SIM' 
        		END AS SEGMENT_NM
		,CASE WHEN SPCL_TYPE IN ('B84', 'B85') THEN '+ Reward Troop'
               WHEN SPCL_TYPE IN ('B86') THEN '+ Virus'
               WHEN SPCL_TYPE IN ('B95', 'D25') THEN '+ PineApple'
               WHEN SPCL_TYPE IN ('B68') THEN '4G SIM'
               WHEN SPCL_TYPE IN ('B99') THEN 'Super 4G'
               WHEN SPCL_TYPE IN ('A48', 'A65') THEN 'Any Net SIM'
               WHEN SPCL_TYPE IN ('A48', 'A65', 'A53') THEN 'Go Plern Anynet'
               WHEN SPCL_TYPE IN ('B98', 'D24') THEN 'Go Plern'
               WHEN SPCL_TYPE IN ('B45') THEN 'Social Hero'
               WHEN UPPER(SPCL_DESC) LIKE '%TOUR%' 
                    OR UPPER(SPCL_DESC) LIKE '%FOREIGN%' 
                    OR UPPER(SPCL_DESC) LIKE '%HOLIDAY%' 
                    OR UPPER(SPCL_DESC) LIKE '%TOURGUIDE%'  THEN 'Tourist'
               WHEN SPCL_DESC LIKE '%MM%' 
                    OR UPPER(SPCL_DESC) LIKE '%MYANMAR%'  
                    OR UPPER(SPCL_DESC) LIKE '%BURMESE%' 
                    OR SPCL_TYPE IN ('D21', 'D22', 'D23') THEN 'Myanmar'
               WHEN UPPER(SPCL_DESC) LIKE '%LAO%' THEN 'Lao'
               WHEN SPCL_DESC LIKE '%CM%' 
                    OR UPPER(SPCL_DESC) LIKE '%CAMBODIA%' 
                    OR UPPER(SPCL_DESC) LIKE '%KHMER%' THEN 'Cambodia'
               ELSE 'Other Mass'
        		END AS SUB_SEGMENT_NM
		,PMPT_TYPE  AS SPCL_GRP_CD
		,CASE WHEN PMPT_TYPE = 'P' THEN 'Phonekit'  
            WHEN PMPT_TYPE = 'S' THEN 'Starterkit'
          	END AS SPCL_GRP_NM		
		,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_ODS}.DIM_CCB_RD_SPCL_TYPE
WHERE FILE_DATE = '${DATE_DATE}';

/* -------------------------------------------------------------
 --Insert => DIM_SIM_SPCL_TYPE
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
SIM_SPCL_TYPE_CD
,SIM_SPCL_TYPE_NM
,SIM_DIST_TYPE
,SEGMENT_NM
,SUB_SEGMENT_NM
,SPCL_GRP_CD
,SPCL_GRP_NM
,BUSINESS_DATE
)
SELECT
	SIM_SPCL_TYPE_CD
	,SIM_SPCL_TYPE_NM
	,SIM_DIST_TYPE
	,SEGMENT_NM
	,SUB_SEGMENT_NM
	,SPCL_GRP_CD
	,SPCL_GRP_NM 
	,BUSINESS_DATE
	
FROM TEMP_DIM_SIM_SPCL_TYPE;