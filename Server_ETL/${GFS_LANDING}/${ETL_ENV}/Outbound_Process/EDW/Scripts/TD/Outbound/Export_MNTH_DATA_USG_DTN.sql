/*------------------------------------------------------------------------------
-- Script Name    : Export_MNTH_DATA_USG_DTN.sql
-- Description    : 
-- Script Author  : 
-- Created Date   : 
-- 2020-09-08     : 
------------------------------------------------------------------------------*/

SELECT COALESCE(CAST('Month' AS VARCHAR(255)),'')||','||
     COALESCE(CAST('Parameter Name' AS VARCHAR(255)),'')||','||
	 COALESCE(CAST('Value' AS VARCHAR(255)),'');
	 
	 
SELECT --MNTH_ID AS Month, PARAMETER_NAME AS "Parameter Name", VAL AS Value
     COALESCE(CAST(MNTH_ID AS VARCHAR(255)),'')||','||
     COALESCE(CAST(PARAMETER_NAME AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(VAL AS VARCHAR(255)),'')

FROM
(
	SELECT MAX(SEQ) AS SEQ,MNTH_ID,PARAMETER_NAME,CAST(SUM(VAL) AS DECIMAL(18,4)) AS VAL
	from 
	(
		select 
			1 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID,
			CAST ('Monthly - Data Usage (MB) - Prepaid: >0-50KB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			2 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >50KB-10MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			3 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >10MB-100MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			4 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >100MB-500MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			5 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >500MB-1GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			6 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >1GB-5GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			7 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Prepaid: >5GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			8 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >0-50KB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			9 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >50KB-10MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			10 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >10MB-100MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			11 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >100MB-500MB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			12 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >500MB-1GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			13 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >1GB-5GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A
		UNION ALL
		select 
			14 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ('Monthly - Data Usage (MB) - Postpaid: >5GB' AS VARCHAR(255)) as Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		SELECT 
			0 as Seq
			,CAST(MNTH_ID AS VARCHAR) --TBD 
			,'Monthly - Data Usage (MB) - ' || 
				CASE WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'  
					 WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
					 ELSE 'N/A' 
				END 
			||  ':' || substr(DATA_BAND,3) AS Parameter_Name
			,SUM(SUM_KB/1024)   AS VAL
		FROM ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE MNTH_ID = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM')
		AND DATA_BAND <> '1) 0KB' AND COMP_CD = 20
	GROUP BY  Seq, MNTH_ID, Parameter_Name
	) AS MM
	GROUP BY MNTH_ID,PARAMETER_NAME 
) MM2
ORDER BY SEQ
;
