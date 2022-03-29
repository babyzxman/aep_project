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
	
DROP TABLE IF EXISTS DTPVTT.TEMP_IDD_CNTRY_RANK ;

CREATE TABLE DTPVTT.TEMP_IDD_CNTRY_RANK
AS
SELECT 	 IDD_CNTRY_SUM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,IDD_CNTRY_SUM.TRMNG_CNTRY_NM AS TRMNG_CNTRY_NM
	,IDD_CNTRY_SUM.NO_OF_EVENTS AS NO_OF_EVENTS
	,IDD_CNTRY_SUM.SUM_OF_ACTL_DUR AS SUM_OF_ACTL_DUR
	,IDD_CNTRY_SUM.CNT_KEY_MNTH AS IDD_CNT_KEY_MNTH
	,CASE WHEN IDD_CNTRY_SUM.NO_OF_EVENTS > 0 THEN 
			ROW_NUMBER() OVER (PARTITION BY IDD_CNTRY_SUM.ROOT_SBSCRPN_ID ORDER BY IDD_CNTRY_SUM.SUM_OF_ACTL_DUR DESC, IDD_CNTRY_SUM.NO_OF_EVENTS DESC ) 
	      ELSE NULL END AS RNK_VC_IDD_MOU

FROM ( SELECT    IDD_CNTRY_KEY_MNTH.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
		,IDD_CNTRY_KEY_MNTH.TRMNG_CNTRY_NM AS TRMNG_CNTRY_NM
		,MAX(IDD_CNTRY_KEY_MNTH.KEY_MNTH_FLG) AS CNT_KEY_MNTH
		,SUM(IDD_CNTRY_KEY_MNTH.NO_OF_EVENTS) AS NO_OF_EVENTS
		,SUM(IDD_CNTRY_KEY_MNTH.SUM_OF_ACTL_DUR) AS SUM_OF_ACTL_DUR

       FROM ( SELECT 	 IDD_CNTRY_MNTH.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	 	 	,TRIM( UPPER(IDD_CNTRY_MNTH.TRMNG_CNTRY_NM)) AS TRMNG_CNTRY_NM
			,DENSE_RANK() OVER (PARTITION BY ROOT_SBSCRPN_ID ORDER BY KEY_MNTH)  AS KEY_MNTH_FLG
			,IDD_CNTRY_MNTH.NO_OF_EVENTS AS NO_OF_EVENTS
			,IDD_CNTRY_MNTH.SUM_OF_ACTL_DUR AS SUM_OF_ACTL_DUR
	      
	      FROM DTPVTA_MN.BS_USG_IDD_CNTRY_MNTH IDD_CNTRY_MNTH
	      WHERE FULL_MNTH_FLG = 1 
	            AND KEY_MNTH BETWEEN ${PREV_MONTH_ID[2]}  AND ${MONTH_ID}
	    ) AS IDD_CNTRY_KEY_MNTH
	GROUP BY 1, 2 ) AS IDD_CNTRY_SUM
	
  
SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_IDD_CNTRY_RANK');

