/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_CNTC_MNTH_003.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_USG_CNTC_MNTH  
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.ADS_PP_USG_CNTC_MNTH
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
#  1.0		Owat      	  2021-03-08  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	

DROP TABLE IF EXISTS DTPVTT.CNT_TOP_INOUT;
CREATE TABLE DTPVTT.CNT_TOP_INOUT
AS
SELECT 
	 SUM_TOP_INOUT.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,SUM_TOP_INOUT.KEY_MNTH AS KEY_MNTH
	,COUNT(DISTINCT CASE WHEN SUM_TOP_INOUT.NO_OF_EVENTS_VC >= 10 THEN SUM_TOP_INOUT.MSISDN ELSE NULL END) AS DOC_UNQSUBGQ10
	,COUNT(DISTINCT CASE WHEN (SUM_TOP_INOUT.NO_OF_EVENTS_VC < 10) AND (SUM_TOP_INOUT.NO_OF_EVENTS_VC > 0) THEN SUM_TOP_INOUT.MSISDN ELSE NULL END) AS DOC_UNQSUBLT10
	,COUNT(DISTINCT CASE WHEN SUM_TOP_INOUT.NO_OF_EVENTS_SMS >= 10 THEN SUM_TOP_INOUT.MSISDN ELSE NULL END) AS MSG_UNQSUBGQ10
	,COUNT(DISTINCT CASE WHEN (SUM_TOP_INOUT.NO_OF_EVENTS_SMS < 10) AND (SUM_TOP_INOUT.NO_OF_EVENTS_SMS > 0) THEN SUM_TOP_INOUT.MSISDN ELSE NULL END) AS MSG_UNQSUBLT10
FROM 
( SELECT 
	 TOPMST_INOUT.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,TOPMST_INOUT.KEY_MNTH AS KEY_MNTH
	,TOPMST_INOUT.MSISDN AS MSISDN
	,SUM(TOPMST_INOUT.NO_OF_EVENTS_VC) AS NO_OF_EVENTS_VC
	,SUM(TOPMST_INOUT.NO_OF_EVENTS_SMS) AS NO_OF_EVENTS_SMS
	FROM DTPVTT.TOPMST_INOUT
	GROUP BY 1, 2, 3
) AS SUM_TOP_INOUT
GROUP BY 1, 2 
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;

SELECT ANALYZE_STATISTICS('DTPVTT.CNT_TOP_INOUT');



