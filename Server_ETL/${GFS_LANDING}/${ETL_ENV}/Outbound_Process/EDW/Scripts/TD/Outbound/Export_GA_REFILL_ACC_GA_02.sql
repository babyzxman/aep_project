/*##################################################################################################
#
# DESCRIPTION		: Export_GA_REFILL_ACC_GA_02.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: GA&Refill_by_Account_Pum_Bteq_GA_Moderntrade_YYYYMMDD.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################*/

--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
--##File2 - GA Moderntrade
--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX


SELECT 'DAY_ID|MNTH_ID|ZONE_EN|CLSTR_NM|DIST_CHNL|PRTNR_CHNL_TYPE|PRTNR_CHNL_SUB_TYPE|PRTNR_COMP_NM|PRTNR_CD|PRTNR_NM|RTR_CD|RTR_NM|SPCL_TYPE_CD|SIM_SPCL_TYPE_NM|DTR_CLASS|GA|SIM_SEGEMNT|DAY_NO' AS '';

SELECT TO_CHAR(DAY_ID , 'YYYY-MM-DD' )
|| '|' || COALESCE(CAST(MNTH_ID AS VARCHAR(6)) , '')
|| '|' || COALESCE(ZONE_EN  , '')
|| '|' || COALESCE(CLSTR_NM  , '')
|| '|' || COALESCE(DIST_CHNL  , '')
|| '|' || COALESCE(PRTNR_CHNL_TYPE  , '')
|| '|' || COALESCE(PRTNR_CHNL_SUB_TYPE  , '')
|| '|' || COALESCE(PRTNR_COMP_NM  , '')
|| '|' || COALESCE(PRTNR_CD  , '')
|| '|' || COALESCE(PRTNR_NM  , '')
|| '|' || COALESCE(RTR_CD  , '')
|| '|' || COALESCE(RTR_NM  , '')
|| '|' || COALESCE(SPCL_TYPE_CD  , '')
|| '|' || COALESCE(SIM_SPCL_TYPE_NM  , '')
|| '|' || COALESCE(DTR_CLASS  , '')
|| '|' || COALESCE(TRIM(CAST(GA AS VARCHAR(50)) ), '')
|| '|' || COALESCE(SIM_SEGEMNT  , '')
|| '|' || COALESCE(TRIM(CAST(DAY_NO AS VARCHAR(50))) , '') AS ''
FROM (
    SELECT
DAY_ID	
,MNTH_ID	
,ZONE_EN	
,CLSTR_NM	
,DIST_CHNL
,PRTNR_CHNL_TYPE	
,PRTNR_CHNL_SUB_TYPE	
,PRTNR_COMP_NM	
,PRTNR_CD	
,PRTNR_NM	
,RTR_CD	
,RTR_NM	
,SPCL_TYPE_CD	
,SIM_SPCL_TYPE_NM	
,DTR_CLASS	
,GA	
,SIM_SEGEMNT
,DAY_NO
FROM ${STGDB}.REFILL_ACC_GA_MODERNTRADE
)TMP
;