/*------------------------------------------------------------------------------
-- Script Name    : Export_MNTH_FIN_USER_DTAC.sql
-- Description    : 
-- Script Author  : 
-- Created Date   : 
-- 2020-09-08     : 
------------------------------------------------------------------------------*/



SELECT COALESCE(CAST('Month' AS VARCHAR(255)),'')||','||
     COALESCE(CAST('Parameter Name' AS VARCHAR(255)),'')||','||
	 COALESCE(CAST('Value' AS VARCHAR(255)),'');
	 
	 
SELECT --G_MNTH AS Month, PARAMETER_NAME AS "Parameter Name", VAL AS Value

     COALESCE(CAST(G_MNTH AS VARCHAR(255)),'')||','||
     COALESCE(CAST(PARAMETER_NAME AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(VAL AS VARCHAR(255)),'')
FROM
(
	SELECT SEQ, G_MNTH, PARAMETER_NAME, SUM(VAL) AS VAL
	from 
	(
		select 
			1 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			2 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Prepaid Gross Add' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			3 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Prepaid Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			4 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Prepaid Subs' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			5 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Gross Add - Port-in' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			6 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Gross Add - Normal Gross Add' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			7 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Churn - PO2PP' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			8 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Churn - Forced Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			9 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Churn - Port Out' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			10 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Postpaid Churn - Switch Off' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			11 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Domestic Outgoing Minutes - Prepaid - On-net' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			12 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Domestic Outgoing Minutes - Prepaid - Off-net' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			13 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Domestic Outgoing Minutes - Postpaid - On-net' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			14 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - Domestic Outgoing Minutes - Postpaid - Off-net' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			15 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - International Outgoing Minutes - Prepaid' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			16 AS Seq, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as G_MNTH, 
			CAST ('Monthly - International Outgoing Minutes - Postpaid' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		SELECT Seq, G_MNTH, Parameter_Name, VAL
		FROM
		(
			SELECT
				CASE 
					WHEN Parameter_Name = 'Monthly - Pre2Post' THEN 1
					WHEN Parameter_Name = 'Monthly - Prepaid Gross Add' THEN 2
					WHEN Parameter_Name = 'Monthly - Prepaid Churn' THEN 3
					WHEN Parameter_Name = 'Monthly - Prepaid Subs' THEN 4
					WHEN Parameter_Name = 'Monthly - Postpaid Gross Add - Port-in' THEN 5
					WHEN Parameter_Name = 'Monthly - Postpaid Gross Add - Normal Gross Add' THEN 6
					WHEN Parameter_Name = 'Monthly - Postpaid Churn - PO2PP' THEN 7
					WHEN Parameter_Name = 'Monthly - Postpaid Churn - Forced Churn' THEN 8
					WHEN Parameter_Name = 'Monthly - Postpaid Churn - Port Out' THEN 9
					WHEN Parameter_Name = 'Monthly - Postpaid Churn - Switch Off' THEN 10
					WHEN Parameter_Name = 'Monthly - Domestic Outgoing Minutes - Prepaid - On-net' THEN 11
					WHEN Parameter_Name = 'Monthly - Domestic Outgoing Minutes - Prepaid - Off-net' THEN 12
					WHEN Parameter_Name = 'Monthly - Domestic Outgoing Minutes - Postpaid - On-net' THEN 13
					WHEN Parameter_Name = 'Monthly - Domestic Outgoing Minutes - Postpaid - Off-net' THEN 14
					WHEN Parameter_Name = 'Monthly - International Outgoing Minutes - Prepaid' THEN 15
					WHEN Parameter_Name = 'Monthly - International Outgoing Minutes - Postpaid' THEN 16 
				END AS Seq
				,to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS G_MNTH 
				,Parameter_Name
				,CAST( VAL AS DECIMAL(18,4)) as VAL
			FROM ${TGTVDB}.OB_MNTH_FIN_PLANNING
			WHERE TO_CHAR(MNTH_ID ,'YYYYMM') = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AND COMP_CD = 10
		) A1 
		WHERE A1.Seq BETWEEN 1 and 16
	) AS MM  
	GROUP BY SEQ ,G_MNTH ,PARAMETER_NAME 
) MM2
ORDER BY SEQ;

