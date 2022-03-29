/*------------------------------------------------------------------------------
-- Script Name    : Export_MNTH_DATA_USER_DTAC.sql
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
	SELECT 
		MAX(SEQ) AS SEQ, MNTH_ID, PARAMETER_NAME, SUM(VAL) AS VAL
	from 
	(
		select 
			1 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: 0KB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			2 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >0-50KB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			3 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >50KB-10MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			4 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >10MB-100MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			5 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >100MB-500MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			6 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >500MB-1GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			7 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >1GB-5GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			8 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Prepaid: >5GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			9 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: 0KB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			10 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >0-50KB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			11 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >50KB-10MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			12 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >10MB-100MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			13 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >100MB-500MB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			14 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >500MB-1GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			15 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >1GB-5GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			16 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Data User - Postpaid: >5GB' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS INTEGER) as VAL 
		FROM (SELECT 'A' AS AA) AS A 
		UNION ALL
		SELECT 
			0 AS SEQ, cast(MNTH_ID as varchar) AS MNTH_ID, 
			'Monthly - Data User - ' || CASE WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'  
											   WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid' 
											   ELSE 'N/A' 
										  END ||  ':' || substr(DATA_BAND,3) AS Parameter_Name, COUNT(DISTINCT SUBR_ID) AS VAL
		FROM ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE cast(MNTH_ID as varchar) = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AND COMP_CD = 10
		GROUP BY  SEQ, MNTH_ID, Parameter_Name
	) AS MM
	GROUP BY MNTH_ID, PARAMETER_NAME 
) MM2
ORDER BY SEQ;
