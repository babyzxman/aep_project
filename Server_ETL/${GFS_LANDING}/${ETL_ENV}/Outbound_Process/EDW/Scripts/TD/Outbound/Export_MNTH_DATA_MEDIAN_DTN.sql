/*------------------------------------------------------------------------------
-- Script Name    : Export_MNTH_DATA_MEDIAN_DTN.sql
-- Description    : 
-- Script Author  : 
-- Created Date   : 
-- 2020-09-08     : 
------------------------------------------------------------------------------*/


SELECT COALESCE(CAST('Month' AS VARCHAR(255)),'')||','||
     COALESCE(CAST('Parameter Name' AS VARCHAR(255)),'')||','||
	 COALESCE(CAST('Value' AS VARCHAR(255)),'');
	 
	 
	 
select --MNTH_ID AS Month, PARAMETER_NAME AS "Parameter Name",VAL AS Value
     COALESCE(CAST(MNTH_ID AS VARCHAR(255)),'')||','||
     COALESCE(CAST(PARAMETER_NAME AS VARCHAR(255)),'')||','||
	 COALESCE(CAST(VAL AS VARCHAR(255)),'')
from
(
	SELECT MAX(SEQ) AS SEQ,MNTH_ID,PARAMETER_NAME,SUM(VAL) AS VAL
	from 
	(
		select 
			1 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Total' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A  
		UNION ALL
		select 
			2 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Prepaid' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A   
		UNION ALL
		select 
			3 AS SEQ, to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AS MNTH_ID, 
			CAST ( 'Monthly - Median data volume per data user - Postpaid' AS VARCHAR(255)) AS Parameter_Name, CAST( 0 AS DECIMAL(18,4)) as VAL 
		from (SELECT 'A' AS AA) AS A   
		UNION ALL
		SELECT 
			0 as SEQ,
			CAST(MNTH_ID AS VARCHAR(10)),
			'Monthly - Median data volume per data user - Total' AS Parameter_Name ,
			cast(MEDIAN((SUM_KB)/1024)over (PARTITION by MNTH_ID)as decimal(18,4)) AS VAL
		FROM ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE  CAST(MNTH_ID AS VARCHAR(10)) = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AND COMP_CD = 20
		GROUP BY  Seq, MNTH_ID, Parameter_Name,SUM_KB
		UNION ALL
		SELECT 
			0 as SEQ,
			CAST(MNTH_ID AS VARCHAR(10)),
			'Monthly - Median data volume per data user - '||
			CASE WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid'
				 WHEN ACCT_TYPE_CD = 1 THEN 'Postpaid'
				 ELSE 'N/A' END AS Parameter_Name ,
			cast(MEDIAN((SUM_KB)/1024)over (PARTITION by MNTH_ID)as decimal(18,4)) AS VAL
		FROM ${TGTVDB}.OB_FIN_ACTL_VOL
		WHERE  CAST(MNTH_ID AS VARCHAR(10)) = to_char(TO_DATE('${BUSINESSDATE}','YYYY-MM'),'YYYYMM') AND COMP_CD = 20
		GROUP BY  Seq, MNTH_ID, Parameter_Name,SUM_KB
	)a
	GROUP by MNTH_ID,Parameter_Name
)MM 
order by seq;
