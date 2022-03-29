/*#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_GA_REFILL_ACC_RELL_01_D.sql
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-07-09
# FILE_NAME			: GA&Refill_by_Account_Pum_Bteq_RELL_DETL.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################*/

SELECT 'MNTH_ID'
,'RFLL_DT'
,'DAY_RFLL'
,'CHANNEL'
,'ZONE_EN'
,'RFLL_AMT'
,'RFLL_UNT';

SELECT
	 COALESCE(CAST(TMP.MNTH_ID AS VARCHAR(255)),'')
	,COALESCE(CAST(TMP.RFLL_DT AS VARCHAR(255)),'')
	,COALESCE(CAST(EXTRACT (DAY FROM TMP.RFLL_DT) AS VARCHAR(255)),'') AS DAY_RFLL
	,COALESCE(CAST(TMP.CHANNEL AS VARCHAR(255)),'')
	,COALESCE(CAST(TMP.ZONE_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(SUM(TMP.RFLL_AMT) AS VARCHAR(255)),'')AS RFLL_AMT
	,COALESCE(CAST(SUM(TMP.RFLL_UNT) AS VARCHAR(255)),'')AS RFLL_UNT
	FROM ${STGDB}.PTAB_RFLL_DETL AS TMP
	GROUP BY  1,2,3,4,5;
