/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_DG_AGG_MAU_D_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_DG_AGG_MAU_D
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :
#  Description     :  Postpaid Revenue -1
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMTMP.VC2VCDM_DG_AGG_MAU_D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#
#  Source Tables
#  EDMACS.DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

--delete 2 months previous
DELETE FROM ${DB_TRG}.${RTG_TABLE_NAME}
WHERE DT between LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE,-2)) + interval '1 day'
            and '${DATE_DATE}'::DATE;

INSERT INTO ${DB_TRG}.${RTG_TABLE_NAME}
(
    DT,
    START_DT,
    END_DT,
	TDS_SPECIAL_CHANNEL,
    CHNL_NM,
    PROD_CTGRY,
    PROD_TYP_NM,
    SRC,
    CNT_DAU,
    CNT_DAU_ALL,
    CNT_MAU_MTH,
    CNT_MAU_30D_ALL,
    CNT_MAU_30D,
    SNAP_DT
)
WITH source_all AS (
	SELECT
		*
	FROM ${DB_AGG}.DG_FCT_MAU_ALL_CHNL
	WHERE DT between LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE,-2)) + interval '1 day'
	            and '${DATE_DATE}'::DATE
),
source_priority AS (
	SELECT 'TRUEAPP' AS CHNL_NM, 1 AS RK
	union
	SELECT 'ISERVICE' AS CHNL_NM, 2 AS RK
	union
	SELECT 'DTAC_APP' AS CHNL_NM, 3 AS RK
	union
	SELECT 'TRUEID' AS CHNL_NM, 4 AS RK
	union
	SELECT 'WEB_CLI' AS CHNL_NM, 5 AS RK
	union
	SELECT 'FB_AUTO_FLEX' AS CHNL_NM, 6 AS RK
)
SELECT
	 DT
	,START_DT
	,END_DT
	,'Digital' as TDS_SPECIAL_CHANNEL
	,CHNL_NM
	,CASE
		when PROD_TYP_NM = 'True Online'  then PROD_TYP_NM
		when PROD_TYP_NM = 'True Visions' then PROD_TYP_NM
		else PROD_CTGRY
	 END PROD_CTGRY
	,CASE
		when PROD_TYP_NM = 'True Online'  then PROD_TYP_NM
		when PROD_TYP_NM = 'True Visions' then PROD_TYP_NM
		when SRC = 'TRUE' AND PROD_TYP_NM = 'TMH Prepay' then 'True Mobile'
		when SRC = 'DTAC' AND PROD_TYP_NM = 'Postpaid'   then 'Dtac Mobile'
		when SRC = 'DTAC' AND PROD_TYP_NM = 'Prepaid'    then 'Dtac Mobile'
		else PROD_TYP_NM
	 END PROD_TYP_NM
	,SRC
	,SUM(CNT_DAU) AS CNT_DAU
	,SUM(CNT_DAU_ALL) AS CNT_DAU_ALL
	,SUM(CNT_MAU_MTH) AS CNT_MAU_MTH
	,SUM(CNT_MAU_30D_ALL) CNT_MAU_30D_ALL
	,SUM(CNT_MAU_30D) AS CNT_MAU_30D
	,current_timestamp AS SNAP_DT
FROM (
SELECT
	 DT
	,START_DT
	,END_DT
	,CHNL_NM
	,PROD_TYP_NM
	,PROD_CTGRY
	,SRC
	,SUM(CNT_DAU) AS CNT_DAU
	,SUM(CNT_DAU_ALL) AS CNT_DAU_ALL
	,SUM(CNT_MAU_MTH) AS CNT_MAU_MTH
	,SUM(CNT_MAU_30D_ALL) CNT_MAU_30D_ALL
	,SUM(CNT_MAU_30D) AS CNT_MAU_30D
FROM (
	--MAU Rolling 30 Days
	SELECT
		  '${DATE_DATE}'::date AS DT
		,('${DATE_DATE}'::date - INTERVAL '30')::date AS START_DT
		, '${DATE_DATE}'::date AS END_DT
		,PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,0 AS CNT_DAU_ALL
		,0 CNT_DAU
		,0 AS CNT_MAU_MTH
		,count(*) AS CNT_MAU_30D_ALL
		,sum(CASE when t.RANK = 1 then 1 else 0 end) AS CNT_MAU_30D
	FROM
	(
	SELECT
			 fact.DT
			,fact.REF_RESRE_NBR
			,fact.PROD_CTGRY
			,fact.PROD_TYP_NM
			,fact.SUB_CHNL
			,fact.CHNL_NM
			,fact.SRC
			,priority.RK
			,ROW_NUMBER() OVER (PARTITION BY fact.REF_RESRE_NBR
								ORDER BY priority.RK) AS RANK
		FROM (
				SELECT
					 DT
					,REF_RESRE_NBR
					,PROD_CTGRY
					,PROD_TYP_NM
					,SUB_CHNL
					,CHNL_NM
					,SRC
				FROM source_all
				WHERE
					REF_RESRE_NBR <> 'N/A'
				AND DT between '${DATE_DATE}'::date - INTERVAL '30' AND '${DATE_DATE}'::date
		) AS fact
			join source_priority priority
			on
				priority.CHNL_NM = fact.CHNL_NM
	) t
	GROUP BY
		 PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,RK
	UNION
	--DAU only service : TRUEAPP, TRUEID, DTAC_APP, DTAC + FB_AUTO_FLEX
	SELECT
		  '${DATE_DATE}'::date AS DT
		,('${DATE_DATE}'::date - INTERVAL '30')::date AS START_DT
		, '${DATE_DATE}'::date AS END_DT
		,PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,sum(CNT_DAU) AS CNT_DAU_ALL
		,sum(CASE when t.RANK = 1 then 1 else 0 end) CNT_DAU
		,0 AS CNT_MAU_MTH
		,0 AS CNT_MAU_30D_ALL
		,0 AS CNT_MAU_30D
	FROM
	(
	SELECT
			 fact.DT
			,fact.REF_RESRE_NBR
			,fact.PROD_CTGRY
			,fact.PROD_TYP_NM
			,fact.SUB_CHNL
			,fact.CHNL_NM
			,fact.SRC
			,fact.CNT_DAU
			,priority.RK
			,ROW_NUMBER() OVER (PARTITION BY fact.REF_RESRE_NBR
								ORDER BY priority.RK) AS RANK
		FROM (
				SELECT
					 DT
					,REF_RESRE_NBR
					,PROD_CTGRY
					,PROD_TYP_NM
					,SUB_CHNL
					,CHNL_NM
					,SRC
					,CNT_DAU
				FROM source_all
				WHERE
					REF_RESRE_NBR <> 'N/A'
				AND DT = DATE_TRUNC('MONTH', '${DATE_DATE}'::date)
				AND (CHNL_NM,SRC) in (	 ('TRUEAPP'     ,'TRUEAPP')
										,('TRUEID'      ,'TRUE')
										,('DTAC_APP'    ,'DTAC')
										,('FB_AUTO_FLEX','DTAC')
									 )
		) AS fact
			JOIN source_priority priority
			ON
				priority.CHNL_NM = fact.CHNL_NM
	) t
	GROUP BY
		 PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,RK
	UNION
	--DAU only manual files
	SELECT
		  '${DATE_DATE}'::date AS DT
		,('${DATE_DATE}'::date - INTERVAL '30')::date AS START_DT
		, '${DATE_DATE}'::date AS END_DT
		,PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,round(sum(CNT_DAU)/days_of_month,0) AS CNT_DAU_ALL
		,round(sum(CASE when t.RANK = 1 then 1 else 0 end)/days_of_month,0) AS CNT_DAU
		,0 AS CNT_MAU_MTH
		,0 AS CNT_MAU_30D_ALL
		,0 AS CNT_MAU_30D
	FROM
	(
	SELECT
			 fact.DT
			,fact.REF_RESRE_NBR
			,fact.PROD_CTGRY
			,fact.PROD_TYP_NM
			,fact.SUB_CHNL
			,fact.CHNL_NM
			,fact.SRC
			,fact.CNT_DAU
			,fact.days_of_month
			,priority.RK
			,ROW_NUMBER() OVER (PARTITION BY fact.REF_RESRE_NBR
								ORDER BY priority.RK) AS RANK
		FROM (
				SELECT
					 DT
					,REF_RESRE_NBR
					,PROD_CTGRY
					,PROD_TYP_NM
					,SUB_CHNL
					,CHNL_NM
					,SRC
					,CNT_DAU
					,DAYOFMONTH(last_day(DT)) AS days_of_month
				FROM source_all
				WHERE
					REF_RESRE_NBR <> 'N/A'
				AND DT = DATE_TRUNC('MONTH', '${DATE_DATE}'::date)
				AND (CHNL_NM,SRC) not in (	 ('TRUEAPP'     ,'TRUEAPP')
										,('TRUEID'      ,'TRUE')
										,('DTAC_APP'    ,'DTAC')
										,('FB_AUTO_FLEX','DTAC')
									 )
		) AS fact
			JOIN source_priority priority
			ON
				priority.CHNL_NM = fact.CHNL_NM
	) t
	GROUP BY
		 PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,RK
		,days_of_month
	UNION
	--MAU MTH
	SELECT
		 '${DATE_DATE}'::date AS DT
		,('${DATE_DATE}'::date - INTERVAL '30')::date AS START_DT
		, '${DATE_DATE}'::date AS END_DT
		,PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,0 AS CNT_DAU
		,0 AS CNT_DAU_UNIQ
		,sum(CASE when t.RANK = 1 then 1 else 0 end) AS CNT_MAU_MTH
		,0 AS CNT_MAU_30D_ALL
		,0 AS CNT_MAU_30D
	FROM
	(
	SELECT
			 fact.DT
			,fact.REF_RESRE_NBR
			,fact.PROD_TYP_NM
			,fact.PROD_CTGRY
			,fact.CHNL_NM
			,fact.SRC
			,priority.RK
			,ROW_NUMBER() OVER (PARTITION BY fact.REF_RESRE_NBR
								ORDER BY priority.RK) AS RANK
		FROM (
				SELECT
					 DT
					,REF_RESRE_NBR
					,PROD_TYP_NM
					,PROD_CTGRY
					,CHNL_NM
					,SRC
				FROM source_all
				WHERE
					REF_RESRE_NBR <> 'N/A'
				AND DT between cast(ADD_MONTHS('${DATE_DATE}'::date,-1) + interval '1 day' AS date) AND '${DATE_DATE}'::date
				AND DAYOFMONTH('${DATE_DATE}'::date) = DAYOFMONTH(LAST_DAY('${DATE_DATE}'::date))
		) AS fact
			join source_priority priority
			on
				priority.CHNL_NM = fact.CHNL_NM
	) t
	GROUP BY
		 PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,RK
	UNION
	--FINN
	SELECT
		  '${DATE_DATE}'::date AS DT
		,('${DATE_DATE}'::date - INTERVAL '30')::date AS START_DT
		, '${DATE_DATE}'::date AS END_DT
		,PROD_CTGRY
		,CHNL_NM
		,PROD_TYP_NM
		,SRC
		,0 AS CNT_DAU
		,0 AS CNT_DAU_ALL
		,CNT_MAU AS CNT_MAU_MTH
		,CNT_MAU CNT_MAU_30D_ALL
		,0 AS CNT_MAU_30D
	FROM source_all
	WHERE
	    CHNL_NM = 'FINN'
	AND DT = DATE_TRUNC('MONTH', '${DATE_DATE}'::date)
) main
GROUP BY
	 DT
	,START_DT
	,END_DT
	,PROD_CTGRY
	,CHNL_NM
	,PROD_TYP_NM
	,SRC
) dash
GROUP BY
	 1,2,3,5,6,7,8;
