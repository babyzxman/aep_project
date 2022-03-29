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
	

DROP TABLE IF EXISTS DTPVTT.TEMP_SUM_BS_USG_DOM_OUTG_MNTH ;
CREATE TABLE DTPVTT.TEMP_SUM_BS_USG_DOM_OUTG_MNTH
AS 
SELECT 
	 ROOT_SBSCRPN_ID
	,SUM(DOM_OUTG_VC_ACTL_DUR) AS DOM_OUTG_VC_ACTL_DUR
	,SUM(DOM_OUTG_VC_CNT)      AS DOM_OUTG_VC_CNT
	,SUM(DOM_OUTG_SMS_CNT) + SUM(DOM_OUTG_MMS_CNT) AS DOM_OUTG_SMS_MMS_CNT
	,SUM(DOM_OUTG_VC_DTAC_ACTL_DUR) AS DOM_OUTG_VC_ONN_ACTL_DUR
	,SUM(DOM_OUTG_VC_OFNT_ACTL_DUR) AS DOM_OUTG_VC_OFNT_ACTL_DUR
	,SUM(DOM_OUTG_VC_MOU) AS DOM_OUTG_VC_MOU
	FROM DTPVTA_MN.BS_USG_DOM_OUTG_MNTH
	WHERE  KEY_MNTH BETWEEN ${PREV_MONTH_ID[2]}  AND ${MONTH_ID}
		   AND FULL_MNTH_FLG = 1
	GROUP BY 1
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_SUM_BS_USG_DOM_OUTG_MNTH');

