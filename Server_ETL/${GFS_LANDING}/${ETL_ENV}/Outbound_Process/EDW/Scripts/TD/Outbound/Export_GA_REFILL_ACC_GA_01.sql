/*##################################################################################################
#
# DESCRIPTION		: Export_GA_REFILL_ACC_GA_01.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: GA&Refill_by_Account_Pum_Bteq_GA_Summmary_YYYYMMDD.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################*/

--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
--##File2 - GA Summmary
--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX


SELECT 'DAY_ID|MNTH_ID|ZONE_EN|CLSTR_NM|DIST_CHNL|PRTNR_CHNL_TYPE|PRTNR_CHNL_SUB_TYPE|PRTNR_COMP_NM|PRTNR_CD|PRTNR_NM|GA|DAY_NO|Project' AS '';


SELECT  TO_CHAR(DAY_ID , 'YYYY-MM-DD' )
|| '|' || COALESCE(CAST(MNTH_ID AS VARCHAR(6)) , '')
|| '|' || COALESCE(ZONE_EN  , '')
|| '|' || COALESCE(CLSTR_NM  , '')
|| '|' || COALESCE(DIST_CHNL  , '')
|| '|' || COALESCE(PRTNR_CHNL_TYPE  , '')
|| '|' || COALESCE(PRTNR_CHNL_SUB_TYPE  , '')
|| '|' || COALESCE(PRTNR_COMP_NM  , '')
|| '|' || COALESCE(PRTNR_CD  , '')
|| '|' || COALESCE(PRTNR_NM  , '')
|| '|' || COALESCE(CAST(GA AS VARCHAR(50)) , '')
|| '|' || COALESCE(CAST(DAY_NO AS VARCHAR(2)) , '')
|| '|' || COALESCE(Project  , '') AS ''
FROM (
    SELECT DAY_ID	
           ,MNTH_ID	
           ,ZONE_EN	
           ,CLSTR_NM	
           ,DIST_CHNL
           ,PRTNR_CHNL_TYPE	
           ,PRTNR_CHNL_SUB_TYPE	
           ,PRTNR_COMP_NM	
           ,PRTNR_CD	
           ,PRTNR_NM	
           ,GA
           ,DAY_NO
           ,PROJECT
	FROM ${STGDB}.REFILL_ACC_GA_SUMMMARY
)TMPEXP
;
