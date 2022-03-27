/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_MAST_RTR_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  ERFL_MAST_RTR_PROF
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.MAST_RTR_PROF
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
#  1.0        Kanokwan R.        04-11-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* --------------------------------------
 --  TEMPORARY TABLE MAST_RTR_PROF
-----------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_RTR_PROF ON COMMIT PRESERVE ROWS AS 
SELECT     PN_INFO.DTR_ID_HRCY AS DTR_ID
	  ,PN_INFO.PARTNER_ID  AS RTR_ID
	  ,PN_INFO.DTR_CODE_HRCY AS DTR_CD
	  ,PN_INFO.PARTNER_CODE AS RTR_CD
	 -- ,(PS.FIRST_NAME || ' ' || PS.LAST_NAME) AS RTR_NM
	  ,PS.FIRST_NAME as RTR_FIRST_NAME
	  ,PS.LAST_NAME  as RTR_LAST_NAME
	  ,PN_INFO.OWNER_ID AS RTR_IDFCN_NUM
	  ,'9' AS RTR_IDFCN_TYPE_CD
	  ,'PARTNER_PERSON_OWNER_ID' AS RTR_IDFCN_TYPE_NM
	  ,PN_ADD.ADDRESS_LINE1 AS RTR_ADDR_LN_1_TXT
	  ,PN_ADD.ADDRESS_LINE2 AS RTR_ADDR_LN_2_TXT	  
	  ,NULL AS RTR_ADDR_LN_3_TXT
	  ,PN_ADD.TAMBON_NAME AS RTR_TAMBON_NM
	  ,PN_ADD.AMPHUR_NAME AS RTR_AMPHUR_NM
	  ,PN_ADD.PROVINCE_NAME AS RTR_PROVINCE_NM
	  ,PN_PF.CREATED_DATE AS RTR_FRST_REGS_DATE
	  ,PN_PF.STATUS AS RTR_PROF_STAT
	  ,NULL AS RTR_CAMPAIGN
	  ,CASE WHEN PN_INFO.PARTNER_STATUS = 'Active' THEN 'E' 
	        WHEN PN_INFO.PARTNER_STATUS = 'Suspension In-Progress' THEN 'E'  
	        WHEN PN_INFO.PARTNER_STATUS = 'Deboarding Completed' THEN 'D'  
			ELSE PN_PF.STATUS 
	   END AS RTR_STAT	
	  ,CAST('${DATE_DATE}'||' 00:00:00' AS TIMESTAMP(6)) AS START_DATE
	  ,'9999-12-31 23:59:59'::TIMESTAMP AS END_DATE
	  ,'0' AS RECORD_DELETED_FLAG
	  ,'0' AS CTL_ID
	  ,'0' AS FILE_ID
	  ,NULL AS PROCESS_ID
	  ,NULL AS UPDATE_PROCESS_NAME
	  ,NULL AS UPDATE_PROCESS_ID
	  ,CAST('${DATE_DATE}'||' 00:00:00' AS TIMESTAMP(6)) AS START_TS
	  ,'9999-12-31 23:59:59'::TIMESTAMP AS END_TS
	  ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  ,ROW_NUMBER() OVER(PARTITION BY DEALER_CODE ORDER BY STATUS ASC , PN_PF.CREATED_DATE DESC ) AS ROW_NUM
	  
FROM ${DB_COMMON}.DMS_D_PARTNER_INFO PN_INFO

LEFT JOIN ${DB_COMMON}.DMS_D_PARTNER_ADDRESS PN_ADD
ON PN_INFO.LOCATION_ID = PN_ADD.LOCATION_ID

LEFT JOIN ${DB_BASE}.DWR_DMS_PARTNER_PROFILE PN_PF
ON PN_INFO.PARTNER_CODE = PN_PF.PARTNER_CODE

LEFT JOIN ${DB_BASE}.DWR_DMS_PARTNER_PERSON PS 
ON PN_PF.PARTNER_ID = PS.PARTNER_ID

WHERE PN_INFO.PARTNER_TYPE = 'Retailer'
AND PN_INFO.DEALER_CODE IS NOT NULL ;

/* -------------------------------------------------------------
 --Clear memory
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY();

/* -------------------------------------------------------------
 --Insert/Update => MAST_RTR_PROF
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
DTR_ID
,RTR_ID
,DTR_CD
,RTR_CD
,RTR_NM
,RTR_IDFCN_NUM
,RTR_IDFCN_TYPE_CD
,RTR_IDFCN_TYPE_NM
,RTR_ADDR_LN_1_TXT
,RTR_ADDR_LN_2_TXT
,RTR_ADDR_LN_3_TXT
,RTR_TAMBON_NM
,RTR_AMPHUR_NM
,RTR_PROVINCE_NM
,RTR_FRST_REGS_DATE
,RTR_PROF_STAT
,RTR_CAMPAIGN
,RTR_STAT
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,FILE_ID
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS
,BUSINESS_DATE
)
SELECT CAST(DTR_ID as INT)
	  ,RTR_ID
	  ,DTR_CD
	  ,RTR_CD
	 -- ,RTR_NM
          ,(RTR_FIRST_NAME || ' ' || RTR_LAST_NAME) AS RTR_NM
	  ,RTR_IDFCN_NUM
	  ,RTR_IDFCN_TYPE_CD
	  ,RTR_IDFCN_TYPE_NM
	  ,RTR_ADDR_LN_1_TXT
	  ,RTR_ADDR_LN_2_TXT
	  ,RTR_ADDR_LN_3_TXT
	  ,RTR_TAMBON_NM
	  ,RTR_AMPHUR_NM
	  ,RTR_PROVINCE_NM
	  ,RTR_FRST_REGS_DATE
	  ,RTR_PROF_STAT
	  ,RTR_CAMPAIGN
	  ,RTR_STAT
	  ,START_DATE
	  ,END_DATE
	  ,RECORD_DELETED_FLAG
	  ,CTL_ID
	  ,FILE_ID
	  ,PROCESS_ID
	  ,UPDATE_PROCESS_NAME
	  ,UPDATE_PROCESS_ID
	  ,START_TS
	  ,END_TS
	  ,BUSINESS_DATE
	  
FROM TEMP_MAST_RTR_PROF
WHERE ROW_NUM = 1 ;
