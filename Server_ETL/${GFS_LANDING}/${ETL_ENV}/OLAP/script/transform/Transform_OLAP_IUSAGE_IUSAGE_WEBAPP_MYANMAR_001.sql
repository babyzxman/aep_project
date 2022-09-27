/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_WEBAPP_MYANMAR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_WEBNAPP_MYANMAR
#  Team                 :  BI
#  Developer            :  NattawutK.
#  SA                   :  NattawutK.
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPVTA.WEBNAPP_MYANMAR 
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                 Descriptions
#  ---------------------------------------------------------------------
#  1.0     NattawutK.                2022-09-07            Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
 


-- APP ---------------------------------------------------------------------------------------------------------
--adhoc.web_mm

alter table ${DB_AGG}.web_myanmar drop if exists partition (mnth_id = ${MONTH_ID});

INSERT INTO ${DB_AGG}.web_myanmar(
subr_id,
cnt_web,
usage_duration,
mnth_id
)
SELECT  b.subr_id
	   , COUNT(DISTINCT website) AS cnt_web
       , SUM(total_usage_duration) AS usage_duration
	   ,cast('${MONTH_ID}' as int) AS mnth_id
FROM analytics.dna_web a
INNER JOIN analytics.eom_subr_profile b ON a.msisdn = b.msisdn
    AND b.acct_type_cd = 0
    AND a.total_usage_duration > 0.1
    AND a.total_data_volume > 0.1
    AND (date_id BETWEEN FROM_TIMESTAMP('${MONTH_FDATE}','yyyyMMdd')/*frist of month*/ AND FROM_TIMESTAMP('${MONTH_LDATE}','yyyyMMdd')/*end of month*/)
    AND b.mnth_id = cast('${MONTH_ID}' as int)
    AND (LOWER(website) LIKE '%.mm'
        OR LOWER(website) LIKE '%thithtoolwin.com'
        OR LOWER(website) LIKE '%7daydaily.com'
        OR LOWER(website) LIKE '%imyanmarhouse.com'
        OR LOWER(website) LIKE '%myanmarmobileapp.com'
        OR LOWER(website) LIKE '%phothutaw.com'
        OR LOWER(website) LIKE '%burmeseclassic.com'
        OR LOWER(website) LIKE '%burmeseclassic.tv'
        OR LOWER(website) LIKE '%burmesevideos.com'
        OR LOWER(website) LIKE '%irrawaddy.com'
        OR LOWER(website) LIKE '%mizzimaburmese.com'
        OR LOWER(website) LIKE '%mmtimes.com'
        OR LOWER(website) LIKE '%myanmarload.com'
        OR LOWER(website) LIKE '%thadinatin.com'
        OR LOWER(website) LIKE '%channelmyanmar.org'
        OR LOWER(website) LIKE '%goldchannelmovies.org'
        OR LOWER(website) LIKE '%7daydaily.com'
        OR LOWER(website) LIKE '%myanmar%'
        OR LOWER(website) LIKE '%burmar%'
        OR LOWER(website) LIKE '%burmese%')
GROUP BY b.mnth_id
		 , b.subr_id;
		 
--adhoc.app_mm
alter table ${DB_AGG}.app_myanmar drop if exists partition (mnth_id = ${MONTH_ID});

INSERT INTO ${DB_AGG}.app_myanmar(
subr_id,
cnt_app,
usage_duration,
mnth_id
)
SELECT  b.subr_id
	   , COUNT(DISTINCT application_name) AS cnt_app
       , SUM(total_usage_duration) AS usage_duration
	   , cast('${MONTH_ID}' as int) AS mnth_id
FROM analytics.dna_app a
INNER JOIN analytics.eom_subr_profile b ON a.msisdn = b.msisdn
    AND b.acct_type_cd = 0
    AND a.total_usage_duration > 0.1
    AND a.total_data_volume > 0.1
    AND (date_id BETWEEN FROM_TIMESTAMP('${MONTH_FDATE}','yyyyMMdd')/*frist of month*/ AND FROM_TIMESTAMP('${MONTH_LDATE}','yyyyMMdd')/*end of month*/)
    AND b.mnth_id = cast('${MONTH_ID}' as int)
    AND (LOWER(application_name) LIKE '%myanmar%'
    	OR LOWER(application_name) IN ('zapya','tubemate','zawgyi one flipfont'))
GROUP BY 1,4;

--adhoc.webnapp_mm
DROP TABLE IF EXISTS {DB_STAGE}.webapp_myanmar;
CREATE TABLE {DB_STAGE}.webapp_myanmar stored AS parquet AS
WITH temp_mm AS (
SELECT subr_id
	   , cast('myanmar' as varchar) AS country
	   , COUNT(DISTINCT mnth_id) AS mnth
	   , SUM(usage_duration) AS usage_duration
FROM
(
	SELECT * FROM ${DB_AGG}.web_myanmar WHERE mnth_id>= cast(FROM_TIMESTAMP(ADD_MONTHS('${DATE_DATE}',-5 ),'yyyyMM') as int) --prv6month
	UNION ALL
	SELECT * FROM ${DB_AGG}.app_myanmar WHERE mnth_id>= cast(FROM_TIMESTAMP(ADD_MONTHS('${DATE_DATE}',-5 ),'yyyyMM') as int) --prv6month
) a
GROUP BY 1,2
)
SELECT subr_id
	   , MAX(CASE WHEN country = 'myanmar' THEN mnth ELSE 0 END) AS mnth_used 
	   , MAX(CASE WHEN country = 'myanmar' THEN usage_duration ELSE 0 END) AS usg_durn_webapp 
FROM temp_mm
GROUP BY 1;