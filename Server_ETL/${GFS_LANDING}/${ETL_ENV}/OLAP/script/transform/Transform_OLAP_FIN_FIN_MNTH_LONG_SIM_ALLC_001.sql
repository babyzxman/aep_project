/*#######################################################################
#  Script          :  Transform_OLAP_FIN_FIN_MNTH_LONG_SIM_ALLC.sql
#  Project         :  DTAC - AEP
#  Process name    :  FIN_MNTH_LONG_SIM_ALLC
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_LONG_SIM_ALLC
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
#  1.0	     Kanokwan R.        10-02-2022        Initial Version
########################################################################*/

/* -------------------------------------------------------------
-- Check Pre-Validate
----------------------------------------------------------------*/
SELECT CASE WHEN NO_OF_DAY < DAYOFMONTH('${DATE_DATE}'::DATE) THEN THROW_ERROR('DAIL_SPCL_SIM_TXN incomplete number of days') END
FROM
(
SELECT COUNT(DISTINCT BUSINESS_DATE) AS NO_OF_DAY
FROM ${DB_AGG}.DAIL_SPCL_SIM_TXN
WHERE TO_CHAR(BUSINESS_DATE,'YYYYMM') = '${MONTH_ID}'
LIMIT 1
) DAIL_SPCL_SIM_TXN ;

SELECT CASE WHEN NO_OF_DAY < DAYOFMONTH('${DATE_DATE}'::DATE) THEN THROW_ERROR('DAIL_PP_REVN_SBSCRPN incomplete number of days') END
FROM
(
SELECT COUNT(DISTINCT DAY_ID) AS NO_OF_DAY
FROM ${DB_AGG}.DAIL_PP_REVN_SBSCRPN
WHERE TO_CHAR(DAY_ID,'YYYYMM') = '${MONTH_ID}'
LIMIT 1
) DAIL_PP_REVN_SBSCRPN ;

/* -------------------------------------------------------------
-- CALENDAR
----------------------------------------------------------------*/
DROP TABLE IF EXISTS MY_CALENDAR;

CREATE LOCAL TEMP TABLE MY_CALENDAR ON COMMIT PRESERVE ROWS AS 
(
	SELECT
		TS::DATE CALENDAR_DATE
		,YEAR(TS::DATE) YEAR_OF_CALENDAR 
		,MONTH(TS::DATE) MONTH_OF_YEAR
		,DAYOFWEEK(TS::DATE) DAY_OF_WEEK
		,DAYOFMONTH(TS::DATE) DAY_OF_MONTH
		,CAST(TO_CHAR(TS::DATE, 'YYYYMM') AS INT) AS MNTH_ID
	FROM (
	
		SELECT CAST(ADD_MONTHS(TRUNC('${DATE_DATE}'::date + 1, 'YY'), -24) AS TIMESTAMP) AS TM -- Change -mm here
		UNION 
		SELECT CAST(ADD_MONTHS(TRUNC('${DATE_DATE}'::date + 1, 'YY'), 24) - (1/24/60/60) AS TIMESTAMP) AS TM -- Change +mm here
		
	) AS T 
	TIMESERIES TS AS '1 DAY' OVER (ORDER BY TM)
);

------------------------------------------------------------------------------------------
-- Running Date
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;

CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS 
(
	SELECT MNTH_ID
	      ,CALENDAR_DATE AS RUN_DATE

	FROM MY_CALENDAR
	WHERE MNTH_ID = '${MONTH_ID}'
);
/*
------------------------------------------------------------------------------------------
-- List of SIM SPCL_TYPE_CD already have
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_CURR_SPCL_TYPE_MON;

CREATE LOCAL TEMP TABLE VOL_CURR_SPCL_TYPE_MON ON COMMIT PRESERVE ROWS AS
(
	SELECT A.SIM_SPCL_TYPE AS SIM_SPCL_TYPE_CD
		  ,A.SIM_SPCL_TYPE_NM AS SIM_SPCL_TYPE_NM
		  ,A.SIM_PRICE 
	FROM ${DB_AGG}.IM_SIM_COST_PRICE_MAST_CLSTR A 
	WHERE FLAG = 'M'
	AND SIM_SPCL_TYPE IN ('D77','D78','E73','E79','E80','E81','E82','E83','E84','E92','F05','F06','E95','F11','F12','F13','F01','F02','F03'
	                     ,'F20','F23','F24','F25','F30','F43','F51','F52','F54','F55')
);

------------------------------------------------------------------------------------------
-- VOL_CURR_SPCL_TYPE_LNG_VLDT
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_CURR_SPCL_TYPE_LNG_VLDT;

CREATE LOCAL TEMP TABLE VOL_CURR_SPCL_TYPE_LNG_VLDT ON COMMIT PRESERVE ROWS AS
(
	SELECT A.SIM_SPCL_TYPE_CD
		  ,A.SIM_SPCL_TYPE_NM
	FROM VOL_CURR_SPCL_TYPE_MON A
	WHERE A.SIM_SPCL_TYPE_CD NOT IN ('D77' ,'D78' ,'D98' ,'E90' ,'E94')
);

------------------------------------------------------------------------------------------
-- VOL_GA_SIM_SPCL_TXN
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_GA_SIM_SPCL_TXN;

CREATE LOCAL TEMP TABLE VOL_GA_SIM_SPCL_TXN ON COMMIT PRESERVE ROWS AS 
(
	SELECT Cast(TO_CHAR(A.ACTY_UPD_DT, 'YYYYMM') AS INT) AS ERP_MNTH_ID
		  ,Cast(TO_CHAR(A.SWON_DTTM, 'YYYYMM') AS INT) AS SWON_MNTH_ID
		  ,A.SIM_PRICE
		  ,A.SELL_PRICE		
		  ,SUM(1) AS N_REC
		  ,Count(DISTINCT A.SBSCRPN_ID) AS NSUBR

	FROM ${DB_AGG}.DAIL_SPCL_SIM_TXN AS A
	INNER JOIN ${DB_AGG}.DIM_DEF_MAST_LONGVALIDITY_SIM AS B 
	ON COALESCE(A.MAP_SPCL_TYPE_CD, A.SIM_SPCL_TYPE_CD) = B.SIM_SPCL_TYPE_CD

	WHERE Cast(TO_CHAR(A.ACTY_UPD_DT, 'YYYYMM') AS INT) IN (SELECT MNTH_ID FROM VOL_TEMP_RUN_DATE)
	AND A.SWON_DTTM IS NOT NULL
	AND COALESCE(A.MAP_SPCL_TYPE_CD, A.SIM_SPCL_TYPE_CD) IN (SELECT SIM_SPCL_TYPE_CD FROM VOL_CURR_SPCL_TYPE_LNG_VLDT)
	AND A.CNCL_DT IS NULL	
	GROUP BY 1, 2, 3, 4	
);

------------------------------------------------------------------------------------------
-- VOL_GA_128RPT
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_GA_128RPT;

CREATE LOCAL TEMP TABLE VOL_GA_128RPT ON COMMIT PRESERVE ROWS AS 
(	
	SELECT A.MNTH_ID
		 , A.SIM_PRICE
		 , A.SELL_PRICE		
		 , SUM(A.NO_OF_ACTV_SIM)  TOT_GA
		 
	FROM ${DB_AGG}.MNTH_SPCL_SIM_SUM A
	WHERE A.SIM_TYPE = 'M'
	AND A.MNTH_ID IN (SELECT MNTH_ID FROM VOL_TEMP_RUN_DATE)
	AND A.SIM_PRICE >= 450
	GROUP BY 1, 2, 3
);

------------------------------------------------------------------------------------------
-- Latest update list of long validity SIM SPCL_TYPE_CD
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_UPDT_SPCL_TYPE_LNG_VLDT;

CREATE LOCAL TEMP TABLE VOL_UPDT_SPCL_TYPE_LNG_VLDT ON COMMIT PRESERVE ROWS AS
(
	SELECT A.SIM_SPCL_TYPE_CD
		  ,A.SIM_SPCL_TYPE_NM
	FROM VOL_CURR_SPCL_TYPE_MON A
	WHERE A.SIM_SPCL_TYPE_CD NOT IN ('D77' ,'D78' ,'D98' ,'E90' ,'E94')
);
*/
------------------------------------------------------------------------------------------
-- GA LONG VALIDITY with average price and cost
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_SUBR_GA;	 

CREATE LOCAL TEMP TABLE TMP_SUBR_GA ON COMMIT PRESERVE ROWS AS 
(
	SELECT CAST(TO_CHAR(ACTY_UPD_DT, 'YYYYMM') AS INT) AS ERP_MNTH_ID
		, CAST(TO_CHAR(SWON_DTTM, 'YYYYMM') AS INT) AS SWON_MNTH_ID
		, COALESCE(A.MAP_SPCL_TYPE_CD, A.SIM_SPCL_TYPE_CD) AS SIM_SPCL_TYPE_CD
		, C.SIM_SPCL_TYPE_NM
		, A.SIM_PRICE
		, A.SELL_PRICE
		, A.TAX_RATE
		, A.SIM_PRICE  / 1.0700 AS SIM_PRICE_EXCL_VAT
		, A.SELL_PRICE / 1.0700 AS SELL_PRICE_EXCL_VAT
		, COALESCE(A.SIM_PRICE  / 1.0700, 0) - COALESCE(A.SELL_PRICE / 1.0700, 0) AS SIM_COST_EXCL_VAT
		, A.SBSCRPN_ID AS SUBR_ID
		, B.vald_day
		, (A.SIM_PRICE  / 1.0700)  / (B.vald_day*1.000000) AS AVG_D_SIM_PRICE_EXCL_VAT
		, (A.SELL_PRICE / 1.0700) / (B.vald_day*1.000000) AS AVG_D_SELL_PRICE_EXCL_VAT
		, (COALESCE(A.SIM_PRICE  / 1.0700, 0) - COALESCE(A.SELL_PRICE / 1.0700, 0)) / (B.vald_day*1.000000) AS AVG_D_SIM_COST_EXCL_VAT
		, ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY A.TXN_DTTM DESC) AS LAST_ACTY_UPD_FLAG

	FROM ${DB_AGG}.DAIL_SPCL_SIM_TXN AS A
	INNER JOIN ${DB_AGG}.DIM_DEF_MAST_LONGVALIDITY_SIM AS B 
	ON COALESCE(A.MAP_SPCL_TYPE_CD, A.SIM_SPCL_TYPE_CD) = B.SIM_SPCL_TYPE_CD
	
	INNER JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE C
	ON  B.SIM_SPCL_TYPE_CD = C.SIM_SPCL_TYPE_CD

	WHERE A.SWON_DTTM IS NOT NULL
	AND A.CNCL_DT IS NULL
	--AND COALESCE(A.MAP_SPCL_TYPE_CD, A.SIM_SPCL_TYPE_CD) IN (SELECT SIM_SPCL_TYPE_CD FROM VOL_UPDT_SPCL_TYPE_LNG_VLDT)
	AND CAST(TO_CHAR(ACTY_UPD_DT, 'YYYYMM') AS INT) IN (SELECT MNTH_ID FROM VOL_TEMP_RUN_DATE)
	--AND A.SIM_PRICE <> '200' OR SIM_SPCL_TYPE_CD <> 'F49'
);

------------------------------------------------------------------------------------------
-- REVENUE : TEMP_SUBR_REVN
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TEMP_SUBR_REVN;

CREATE LOCAL TEMP TABLE TEMP_SUBR_REVN ON COMMIT PRESERVE ROWS AS 
(
	SELECT A.SBSCRPN_ID AS SUBR_ID
		 , CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS RUN_MNTH_ID		
		 , SUM(B.AVG_D_SIM_PRICE_EXCL_VAT) AS REVN_AMT
		 , SUM(B.AVG_D_SIM_COST_EXCL_VAT ) AS COST_AMT
		 
	FROM TMP_SUBR_GA AS B
	LEFT JOIN ${DB_AGG}.DAIL_PP_REVN_SBSCRPN AS A
	ON A.SBSCRPN_ID = B.SUBR_ID	
	GROUP BY 1, 2
);

-- Pad revenue and cost with 0
INSERT INTO TEMP_SUBR_REVN
SELECT A.SUBR_ID                
	  ,A.ERP_MNTH_ID AS RUN_MNTH_ID
	  ,SUM(0) AS REVN_AMT
	  ,SUM(0) AS COST_AMT
	
FROM TMP_SUBR_GA A
LEFT JOIN TEMP_SUBR_REVN B 
ON A.SUBR_ID = B.SUBR_ID 
AND A.ERP_MNTH_ID = B.RUN_MNTH_ID

WHERE B.RUN_MNTH_ID IS NULL
GROUP BY 1, 2
;

------------------------------------------------------------------------------------------
--  Target table
------------------------------------------------------------------------------------------

INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SIM_SELL_MNTH_ID
      ,SIM_SPCL_TYPE_CD
      ,SIM_SPCL_TYPE_NM
      ,SIM_PRICE
      ,SELL_PRICE
      ,SIM_PRICE_EXCL_VAT
      ,SELL_PRICE_EXCL_VAT
      ,SIM_COST_EXCL_VAT
      ,ALLC_MNTH_ID	  
      ,SAME_MNTH_FLG
      ,NO_GA_SUBR
      ,REVN_AMT
      ,COST_AMT
	  ,BUSINESS_DATE
)
SELECT ERP_MNTH_ID as SIM_SELL_MNTH_ID 
	  ,SIM_SPCL_TYPE_CD
	  ,SIM_SPCL_TYPE_NM
	  ,SIM_PRICE
	  ,SELL_PRICE
	  ,SIM_PRICE_EXCL_VAT
	  ,SELL_PRICE_EXCL_VAT
	  ,SIM_COST_EXCL_VAT
	  ,CASE WHEN B.RUN_MNTH_ID < ERP_MNTH_ID THEN A.ERP_MNTH_ID ELSE B.RUN_MNTH_ID END AS ALLC_MNTH_ID
	  ,CASE WHEN A.ERP_MNTH_ID = B.RUN_MNTH_ID THEN 'Y' ELSE 'N' END AS SAME_MNTH_FLG
	  ,SUM(1) AS NO_GA_SUBR
	  ,SUM(CASE WHEN A.LAST_ACTY_UPD_FLAG = 1 THEN REVN_AMT ELSE 0 END) AS REVN_AMT
	  ,SUM(CASE WHEN A.LAST_ACTY_UPD_FLAG = 1 THEN COST_AMT ELSE 0 END) AS COST_AMT
	  ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM TMP_SUBR_GA AS A
LEFT OUTER JOIN TEMP_SUBR_REVN AS B 
ON A.SUBR_ID = B.SUBR_ID

GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
;