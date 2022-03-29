/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_DOM_OUTG_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_DOM_OUTG_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_USG_DOM_OUTG_MNTH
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
	
DROP TABLE IF EXISTS DTPVTT.TEMP_DOM_IN_BS_CUST_MNTH ;
CREATE TABLE DTPVTT.TEMP_DOM_IN_BS_CUST_MNTH
AS SELECT 
	 BCM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,BCM.KEY_MNTH AS KEY_MNTH
	,BCM.FULL_MNTH_FLG AS FULL_MNTH_FLG
FROM DTPVTA_MN.BS_CUST_MNTH AS BCM
WHERE BCM.KEY_MNTH =  ${MONTH_ID} 
SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_DOM_IN_BS_CUST_MNTH');

