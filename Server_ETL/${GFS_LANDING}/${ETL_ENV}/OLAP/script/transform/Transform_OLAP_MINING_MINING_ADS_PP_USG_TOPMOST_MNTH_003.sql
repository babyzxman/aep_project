/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_TOPMOST_MNTH_002.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_USG_TOPMOST_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_CUST_MNTH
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
#  1.0		Owat      	  2021-03-04  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	
DROP TABLE IF EXISTS DTPVTT.TEMP_SUM_USG_TOPMST_OUTG_MNTH ;
CREATE TABLE DTPVTT.TEMP_SUM_USG_TOPMST_OUTG_MNTH
AS
 select  
 ROOT_SBSCRPN_ID  
,ORIGNG_SBSCRPN_ID
,TRMNG_SRVC_NUM_VAL
,TRMNG_SRVC_NUM_VAL|| '{}' || NTWK_GRP_NM AS TRMNG_SRVC_NUM_VAL_NM
,NTWK_GRP_NM
,NTWK_GRP_TYPE
,CALL_TYPE_GRP
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN NO_OF_EVENTS ELSE 0 END)  AS NO_OF_EVENTS_VC
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN SUM_OF_ACTL_DUR ELSE 0 END) AS  SUM_OF_ACTL_DUR_VC
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN USG_REV ELSE 0 END) AS USG_REV
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN SUM_OF_MOU ELSE 0 END ) AS SUM_OF_MOU_VC
,SUM(CASE WHEN KEY_MNTH = ${MONTH_ID} THEN NO_OF_EVENTS ELSE 0 END ) AS NO_OF_EVENTS_LST
,SUM(CASE WHEN KEY_MNTH = ${MONTH_ID} THEN SUM_OF_ACTL_DUR ELSE 0 END ) AS SUM_OF_ACTL_DUR_LST
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND NTWK_GRP_NM = 'DTAC' AND NTWK_GRP_TYPE = 'Mobile' THEN SUM_OF_ACTL_DUR ELSE 0 END ) AS SUM_OF_ACTL_DUR_ON
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND NTWK_GRP_NM = 'DTAC' AND NTWK_GRP_TYPE = 'Mobile' THEN NO_OF_EVENTS ELSE 0 END ) AS NO_OF_EVENTS_ON
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND NTWK_GRP_NM <> 'DTAC' OR NTWK_GRP_TYPE <> 'Mobile' THEN SUM_OF_ACTL_DUR ELSE 0 END ) AS SUM_OF_ACTL_DUR_OFF
,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND NTWK_GRP_NM <> 'DTAC' OR NTWK_GRP_TYPE <> 'Mobile' THEN NO_OF_EVENTS ELSE 0 END ) AS NO_OF_EVENTS_OFF
,SUM(CASE WHEN CALL_TYPE_GRP IN ('SMS', 'MMS') THEN NO_OF_EVENTS ELSE 0 END) AS SUM_EVENTS_MMS_SMS
,SUM(CASE WHEN CALL_TYPE_GRP IN ('SMS', 'MMS') THEN USG_REV ELSE 0 END) AS SUM_REV_MMS_SMS
from DTPVTA_MN.BS_USG_TOPMST_OUTG_MNTH USAGE
INNER JOIN DTPVTA.DIM_OPTR_NTWK AS OPER 
ON USAGE.TRMNG_OPTR_ID = OPER.OPTR_ID
AND KEY_MNTH  BETWEEN ${PREV_MONTH_ID[2]}  AND ${MONTH_ID}
AND FULL_MNTH_FLG = 1 
GROUP BY  ROOT_SBSCRPN_ID  
,ORIGNG_SBSCRPN_ID
,TRMNG_SRVC_NUM_VAL
,CALL_TYPE_GRP
,NTWK_GRP_NM
,NTWK_GRP_TYPE
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_SUM_USG_TOPMST_OUTG_MNTH');


