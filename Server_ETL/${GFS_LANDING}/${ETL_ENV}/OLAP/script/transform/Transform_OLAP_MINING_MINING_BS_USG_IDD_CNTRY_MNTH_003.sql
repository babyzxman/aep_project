/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_IDD_CNTRY_MNTH_003.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_CNTRY_OUTG_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_USG_CNTRY_OUTG_MNTH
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
#  1.0		Owat      	  2021-03-07  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
 ROOT_SBSCRPN_ID
,CURR_SBSCRPN_ID
,KEY_MNTH
,FULL_MNTH_FLG
,TRMNG_CNTRY_CD
,TRMNG_CNTRY_NM
,NO_OF_EVENTS
,SUM_OF_ACTL_DUR
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,PROCESS_NAME
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS	
,BUSINESS_DATE
)
SELECT 
	 BCM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,BCM.KEY_MNTH AS KEY_MNTH
	,BCM.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,FCT.TRMNG_CNTRY_CD AS TRMNG_CNTRY_CD
	,FCT.TRMNG_CNTRY_NM AS TRMNG_CNTRY_NM
	,SUM(FCT.NO_OF_EVENTS) AS NO_OF_EVENTS
	,SUM(FCT.SUM_OF_ACTL_DUR) AS SUM_OF_ACTL_DUR
	,'${DATE_DATE}'::DATE 	AS START_DATE
	,'9999-12-31' 		AS END_DATE
	,'0'			AS RECORD_DELETED_FLAG
	,'0'			AS CTL_ID
    ,'${PROCESS_NAME}'      as process_name
	,NULL 			AS PROCESS_ID
	,NULL 			AS UPDATE_PROCESS_NAME
	,NULL 			AS UPDATE_PROCESS_ID
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP)	AS START_TS
	,'9999-12-31 23:59:59'::TIMESTAMP 			AS END_TS
	,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
FROM DTPVTT.TEMP_IDD_CNTRY_BS_CUST_MNTH AS BCM
	INNER JOIN DTPVTT.TEMP_IDD_CNTRY_FCT_USG_DAIL AS FCT
		ON BCM.ROOT_SBSCRPN_ID = FCT.SUBR_ID
	INNER JOIN DTPVTA.DIM_CALL_TYPE AS CALL_TYPE
		ON FCT.USG_SRVC_PROD_ID = CALL_TYPE.USG_SRVC_PROD_ID
WHERE CALL_TYPE.CALL_TYPE_GRP = 'Voice'
GROUP BY 1, 2, 3, 4, 5, 6
;

DROP TABLE DTPVTT.TEMP_IDD_CNTRY_BS_CUST_MNTH ;
DROP TABLE DTPVTT.TEMP_IDD_CNTRY_FCT_USG_DAIL ;


