/*------------------------------------------------------------------------------
-- Script Name    : Export_DAIL_FIN_DATA_DTN.sql
-- Description    : 
-- Script Author  : 
-- Created Date   : 
-- 2020-09-08     : 
------------------------------------------------------------------------------*/

SELECT COALESCE(CAST('Date' AS VARCHAR(255)),'')||','||
     COALESCE(CAST('Parameter Name' AS VARCHAR(255)),'')||','||
	 COALESCE(CAST('Value' AS VARCHAR(255)),'');


SELECT --TO_CHAR(DAY_ID,'YYYY-MM-DD') AS Date, PARAMETER_NAME AS "Parameter Name", MTD_VAL AS Value
     COALESCE(CAST( DAY_ID AS VARCHAR(255)),'')||','||
     COALESCE(CAST(PARAMETER_NAME AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(MTD_VAL AS VARCHAR(255)),'')
FROM
(
	SELECT SEQ, DAY_ID, TRIM(PARAMETER_NAME) AS PARAMETER_NAME, SUM(MTD_VAL) AS MTD_VAL
	from 
	(
		select 
			1 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - Activation' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			2 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - Port-in' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select
			3 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			4 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - Activation' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			5 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - Port-in' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			6 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - Pre2Post' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			7 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - Individual' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			8 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			9 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Gross Add - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			10 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - Individual' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			11 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			12 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			13 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - Individual' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			14 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			15 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Average Pack Fee - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			16 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Total Revenue - Individual' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			17 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Total Revenue - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			18 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Total Revenue - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			19 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - Switch-off' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			20 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - Forced Churn' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			21 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Churn - Post2Pre' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			22 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Monthly Fee - Individual' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			23 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Monthly Fee - Corporate' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			24 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Monthly Fee - SME' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			25 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - Voice' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			26 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - Data' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			27 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - CPA' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			28 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - DOB' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			29 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - IR' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			30 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - SMS' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			31 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Postpaid Excess Charge - MMS' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			32 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Gross Add - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			33 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Gross Add - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			34 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Gross Add - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			35 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Churn - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			36 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Churn - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			37 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Churn - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			38 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Ending Subscriber - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			39 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Ending Subscriber - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			40 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Ending Subscriber - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			41 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Active Caller - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			42 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Active Caller - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			43 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Active Caller - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			44 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Revenue - Tourist' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			45 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Revenue - Migrant' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		select 
			46 AS Seq,  CAST('${BUSINESSDATE}' AS DATE) as DAY_ID, 
			CAST ('MTD Prepaid Revenue - Mass' AS VARCHAR(255)) as Parameter_Name , CAST( 0 AS DECIMAL(18,4)) as MTD_VAL   
		from (SELECT 'A' AS AA) AS A 
		UNION ALL
		SELECT * 
		FROM
		(
			SELECT
				CASE  
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - Activation' THEN 1
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - Port-in' THEN 2
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - Pre2Post' THEN 3
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Activation' THEN 4
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Port-in' THEN 5
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Pre2Post' THEN 6
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - Individual' THEN 7
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - Corporate' THEN 8
					WHEN Parameter_Name = 'MTD Postpaid Gross Add - SME' THEN 9
					WHEN Parameter_Name = 'MTD Postpaid Churn - Individual' THEN 10
					WHEN Parameter_Name = 'MTD Postpaid Churn - Corporate' THEN 11
					WHEN Parameter_Name = 'MTD Postpaid Churn - SME' THEN 12
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Individual' THEN 13
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - Corporate' THEN 14
					WHEN Parameter_Name = 'MTD Postpaid Average Pack Fee - SME' THEN 15
					WHEN Parameter_Name = 'MTD Postpaid Total Revenue - Individual' THEN 16
					WHEN Parameter_Name = 'MTD Postpaid Total Revenue - Corporate' THEN 17
					WHEN Parameter_Name = 'MTD Postpaid Total Revenue - SME' THEN 18
					WHEN Parameter_Name = 'MTD Postpaid Churn - Switch-off' THEN 19
					WHEN Parameter_Name = 'MTD Postpaid Churn - Forced Churn' THEN 20
					WHEN Parameter_Name = 'MTD Postpaid Churn - Post2Pre' THEN 21
					WHEN Parameter_Name = 'MTD Postpaid Monthly Fee - Individual' THEN 22
					WHEN Parameter_Name = 'MTD Postpaid Monthly Fee - Corporate' THEN 23
					WHEN Parameter_Name = 'MTD Postpaid Monthly Fee - SME' THEN 24
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - Voice' THEN 25
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - Data' THEN 26
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - CPA' THEN 27
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - DOB' THEN 28
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - IR' THEN 29
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - SMS' THEN 30
					WHEN Parameter_Name = 'MTD Postpaid Excess Charge - MMS' THEN 31
					WHEN Parameter_Name = 'MTD Prepaid Gross Add - Tourist' THEN 32
					WHEN Parameter_Name = 'MTD Prepaid Gross Add - Migrant' THEN 33
					WHEN Parameter_Name = 'MTD Prepaid Gross Add - Mass' THEN 34
					WHEN Parameter_Name = 'MTD Prepaid Churn - Tourist' THEN 35
					WHEN Parameter_Name = 'MTD Prepaid Churn - Migrant' THEN 36
					WHEN Parameter_Name = 'MTD Prepaid Churn - Mass' THEN 37
					WHEN Parameter_Name = 'MTD Prepaid Ending Subscriber - Tourist' THEN 38
					WHEN Parameter_Name = 'MTD Prepaid Ending Subscriber - Migrant' THEN 39
					WHEN Parameter_Name = 'MTD Prepaid Ending Subscriber - Mass' THEN 40
					WHEN Parameter_Name = 'MTD Prepaid Active Caller - Tourist' THEN 41
					WHEN Parameter_Name = 'MTD Prepaid Active Caller - Migrant' THEN 42
					WHEN Parameter_Name = 'MTD Prepaid Active Caller - Mass' THEN 43
					WHEN Parameter_Name = 'MTD Prepaid Revenue - Tourist' THEN 44
					WHEN Parameter_Name = 'MTD Prepaid Revenue - Migrant' THEN 45
					WHEN Parameter_Name = 'MTD Prepaid Revenue - Mass' THEN 46
				END as Seq
				,CAST('${BUSINESSDATE}' AS DATE) AS DAY_ID 
				,Parameter_Name
				,CAST( MTD_VAL AS DECIMAL(18,4)) AS MTD_VAL
			FROM ${TGTVDB}.OB_DAIL_FIN_PLANNING
			WHERE DAY_ID = CAST('${BUSINESSDATE}' AS DATE) AND COMP_CD = 20
		) A1 
		WHERE A1.Seq BETWEEN 1 and 46
	) AS MM  
	GROUP BY SEQ ,DAY_ID ,PARAMETER_NAME 
) MM2
ORDER BY SEQ;
