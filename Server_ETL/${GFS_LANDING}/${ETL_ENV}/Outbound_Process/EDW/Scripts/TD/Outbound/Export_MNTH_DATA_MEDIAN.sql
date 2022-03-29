/*------------------------------------------------------------------------------
-- Script Name    : Export_MNTH_DATA_MEDIAN_DTAC.sql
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
	SELECT MAX(SEQ) AS SEQ, MNTH_ID, PARAMETER_NAME, CAST(SUM(VAL) AS DECIMAL(18,4)) AS VAL
	from 
	(
		select 
			1 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Total' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A  
		UNION ALL
		select 
			2 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Prepaid' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A  
		UNION ALL
		select 
			3 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') as MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Postpaid' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A  
		UNION ALL
		SELECT 
			0 as SEQ
			,CAST(MNTH_ID AS VARCHAR)
			,'Monthly - Median data volume per data user - Total' AS Parameter_Name
			,cast(MEDIAN((SUM_KB)/1024)over (PARTITION by MNTH_ID)as decimal(18,4)) AS VAL
		FROM  ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE  MNTH_ID = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM')
		GROUP BY  Seq, MNTH_ID, Parameter_Name, OB_FIN_ACTL_VOL.SUM_KB
		UNION ALL
		SELECT 
			0 as SEQ
			,CAST(MNTH_ID AS VARCHAR)
			,'Monthly - Median data volume per data user - '|| 
				CASE WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
					 WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
					 ELSE 'N/A' 
				END AS Parameter_Name
			,cast(MEDIAN((SUM_KB)/1024)over (PARTITION by MNTH_ID)as decimal(18,4)) AS VAL
		FROM ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE MNTH_ID = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM')
		GROUP BY  Seq, MNTH_ID, Parameter_Name, OB_FIN_ACTL_VOL.SUM_KB 
	) AS MM
	GROUP BY MNTH_ID, PARAMETER_NAME 
) MM2
ORDER BY SEQ;
