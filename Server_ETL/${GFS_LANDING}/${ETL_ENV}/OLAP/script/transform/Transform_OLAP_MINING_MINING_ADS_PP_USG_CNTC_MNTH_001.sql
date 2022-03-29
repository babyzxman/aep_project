/*############################################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_CNTC_MNTH_001.sql   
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
###############################################################################################*/
	

DROP TABLE IF EXISTS DTPVTT.TEMP_USG_CNTC_VLD_SUBR_MNTH ;

CREATE TABLE DTPVTT.TEMP_USG_CNTC_VLD_SUBR_MNTH
AS 
SELECT CUST_MAIN.ROOT_SBSCRPN_ID
      ,CUST_MAIN.CURR_SBSCRPN_ID 
      ,CUST_MAIN.KEY_MNTH
      ,SUM(CUST_ALT.FULL_MNTH_FLG) AS FULL_MNTH_CNT
      ,CAST(CUST_MAIN.IN_CE_DTTM AS DATE) AS CE_DT
      ,CUST_MAIN.ACCT_TYPE_CD
FROM DTPVTA_MN.BS_CUST_MNTH AS CUST_MAIN
LEFT OUTER JOIN DTPVTA_MN.BS_CUST_MNTH AS CUST_ALT
  ON CUST_ALT.ROOT_SBSCRPN_ID = CUST_MAIN.ROOT_SBSCRPN_ID
 AND CUST_ALT.KEY_MNTH <= CUST_MAIN.KEY_MNTH 
 AND CUST_ALT.KEY_MNTH >= ${PREV_MONTH_ID[2]}
 AND CUST_ALT.FULL_MNTH_FLG = 1
WHERE CUST_MAIN.FULL_MNTH_FLG = 1
AND CUST_MAIN.KEY_MNTH =  ${MONTH_ID}
GROUP BY CUST_MAIN.ROOT_SBSCRPN_ID
        ,CUST_MAIN.CURR_SBSCRPN_ID 
        ,CUST_MAIN.KEY_MNTH
        ,CUST_MAIN.IN_CE_DTTM
        ,CUST_MAIN.ACCT_TYPE_CD
SEGMENTED BY HASH(ROOT_SBSCRPN_ID)  ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_USG_CNTC_VLD_SUBR_MNTH');

