/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_TOPMOST_MNTH_004.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_USG_TOPMOST_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.ADS_PP_USG_TOPMOST_MNTH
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
	
DROP TABLE IF EXISTS DTPVTT.TEMP_RANK_TOP_NUMBER ;
CREATE TABLE DTPVTT.TEMP_RANK_TOP_NUMBER
AS
SELECT    
 ROOT_SBSCRPN_ID  
,ORIGNG_SBSCRPN_ID
,TRMNG_SRVC_NUM_VAL
,TRMNG_SRVC_NUM_VAL_NM
,NTWK_GRP_NM
,CALL_TYPE_GRP
,NO_OF_EVENTS_VC
,NO_OF_EVENTS_LST
,SUM_OF_MOU_VC
,SUM_OF_ACTL_DUR_VC
,SUM_OF_ACTL_DUR_LST
,SUM_EVENTS_MMS_SMS
,SUM_REV_MMS_SMS
,SUM_OF_ACTL_DUR_ON
,SUM_OF_ACTL_DUR_OFF
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY NO_OF_EVENTS_VC  DESC, SUM_OF_ACTL_DUR_VC  DESC, USG_REV  DESC )  AS RNK_VC_NCALL
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_OF_ACTL_DUR_VC  DESC, NO_OF_EVENTS_VC  DESC, USG_REV  DESC )  AS RNK_VC_ACTL_DUR
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_OF_ACTL_DUR_LST DESC, NO_OF_EVENTS_LST DESC ,USG_REV  DESC ) AS RNK_VC_ACTL_DUR_LST
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_OF_MOU_VC DESC, NO_OF_EVENTS_VC DESC ,USG_REV  DESC ) AS RNK_VC_MOU
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_OF_ACTL_DUR_ON DESC, NO_OF_EVENTS_ON DESC)  AS RNK_VC_ONN_ACTL_DUR
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_OF_ACTL_DUR_OFF DESC, NO_OF_EVENTS_OFF DESC)  AS RNK_VC_OFFN_ACTL_DUR
,ROW_NUMBER() OVER (PARTITION BY ROOT_SBSCRPN_ID  ORDER BY SUM_EVENTS_MMS_SMS DESC, SUM_REV_MMS_SMS DESC ) AS RNK_SMS_MMS
from DTPVTT.TEMP_SUM_USG_TOPMST_OUTG_MNTH
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_RANK_TOP_NUMBER');


