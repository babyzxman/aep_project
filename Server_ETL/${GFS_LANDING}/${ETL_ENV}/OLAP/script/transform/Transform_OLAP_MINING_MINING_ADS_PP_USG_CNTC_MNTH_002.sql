/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_CNTRY_MNTH_002.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_USG_CNTRY_MNTH  
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.ADS_PP_USG_CNTRY_MNTH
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
	
DROP TABLE IF EXISTS DTPVTT.TOPMST_INOUT ; 

CREATE TABLE DTPVTT.TOPMST_INOUT AS
SELECT 
	 TOP_MOST.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,TOP_MOST.KEY_MNTH AS KEY_MNTH
	,TOP_MOST.TRMNG_SRVC_NUM_VAL AS MSISDN
	,SUM(CASE WHEN TOP_MOST.CALL_TYPE_GRP = 'Voice' THEN TOP_MOST.NO_OF_EVENTS ELSE 0 END) AS NO_OF_EVENTS_VC
	,SUM(CASE WHEN TOP_MOST.CALL_TYPE_GRP IN ('SMS', 'MMS') THEN TOP_MOST.NO_OF_EVENTS ELSE 0 END) AS NO_OF_EVENTS_SMS
FROM DTPVTA_MN.BS_USG_TOPMST_OUTG_MNTH AS TOP_MOST
WHERE TOP_MOST.KEY_MNTH BETWEEN ${PREV_MONTH_ID[2]} AND ${MONTH_ID}
AND TOP_MOST.FULL_MNTH_FLG = 1
GROUP BY 1, 2, 3
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;


INSERT INTO DTPVTT.TOPMST_INOUT
SELECT
 	 ROOT_SBSCRPN_ID
	,KEY_MNTH
	,MSISDN
	,NO_OF_EVENTS_VC
	,NO_OF_EVENTS_SMS
FROM 
( SELECT 
	 TOPMST_INCM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,TOPMST_INCM.KEY_MNTH AS KEY_MNTH
	,TOPMST_INCM.ORIGNG_SRVC_NUM_VAL AS MSISDN
	,SUM(CASE WHEN TOPMST_INCM.CALL_TYPE_GRP = 'Voice' THEN TOPMST_INCM.NO_OF_EVENTS ELSE 0 END) AS NO_OF_EVENTS_VC
	,SUM(CASE WHEN TOPMST_INCM.CALL_TYPE_GRP IN ('SMS', 'MMS') THEN TOPMST_INCM.NO_OF_EVENTS ELSE 0 END) AS NO_OF_EVENTS_SMS
FROM DTPVTA_MN.BS_USG_TOPMST_INCM_MNTH AS TOPMST_INCM
WHERE TOPMST_INCM.KEY_MNTH BETWEEN ${PREV_MONTH_ID[2]} AND ${MONTH_ID}
AND TOPMST_INCM.FULL_MNTH_FLG = 1
GROUP BY 1, 2, 3
) AS SUM_TOPMST_INCM ;

SELECT ANALYZE_STATISTICS('DTPVTT.TOPMST_INOUT');


