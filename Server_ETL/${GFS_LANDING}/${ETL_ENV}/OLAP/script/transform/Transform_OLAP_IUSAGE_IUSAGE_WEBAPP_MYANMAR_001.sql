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
#  Target Table         :  DTPVTA.WEBAPP_MYANMAR 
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
	   , COUNT(DISTINCT app_nm) AS cnt_web
       , SUM(cast(tot_usg_dur as DECIMAL(38,3))) AS usage_duration
	   ,cast('${MONTH_ID}' as int) AS mnth_id
FROM analytics.dtn_dna_cdr_hr a
INNER JOIN analytics.eom_subr_profile b ON a.resource_nbr = b.msisdn
    AND b.acct_type_cd = 0
    AND a.tot_usg_dur > 0.1
    -- AND a.total_data_volume > 0.1
    AND a.upld_vol + a.dnld_vol > 0.1
    AND (par_key BETWEEN cast(FROM_TIMESTAMP('${MONTH_FDATE}','yyyyMMdd') as int)/*frist of month*/ AND cast(FROM_TIMESTAMP('${MONTH_LDATE}','yyyyMMdd') as int)/*end of month*/)
    AND b.mnth_id = cast('${MONTH_ID}' as int)
    AND (LOWER(app_nm) LIKE '%.mm'
        OR LOWER(app_nm) LIKE '%thithtoolwin.com'
        OR LOWER(app_nm) LIKE '%7daydaily.com'
        OR LOWER(app_nm) LIKE '%imyanmarhouse.com'
        OR LOWER(app_nm) LIKE '%myanmarmobileapp.com'
        OR LOWER(app_nm) LIKE '%phothutaw.com'
        OR LOWER(app_nm) LIKE '%burmeseclassic.com'
        OR LOWER(app_nm) LIKE '%burmeseclassic.tv'
        OR LOWER(app_nm) LIKE '%burmesevideos.com'
        OR LOWER(app_nm) LIKE '%irrawaddy.com'
        OR LOWER(app_nm) LIKE '%mizzimaburmese.com'
        OR LOWER(app_nm) LIKE '%mmtimes.com'
        OR LOWER(app_nm) LIKE '%myanmarload.com'
        OR LOWER(app_nm) LIKE '%thadinatin.com'
        OR LOWER(app_nm) LIKE '%channelmyanmar.org'
        OR LOWER(app_nm) LIKE '%goldchannelmovies.org'
        OR LOWER(app_nm) LIKE '%7daydaily.com'
        OR LOWER(app_nm) LIKE '%myanmar%'
        OR LOWER(app_nm) LIKE '%burmar%'
        OR LOWER(app_nm) LIKE '%burmese%')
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
	   , COUNT(DISTINCT app_nm) AS cnt_app
       , SUM(cast(tot_usg_dur as DECIMAL(38,3))) AS usage_duration
	   , cast('${MONTH_ID}' as int) AS mnth_id
FROM analytics.dtn_dna_cdr_hr a
INNER JOIN analytics.eom_subr_profile b ON a.resource_nbr = b.msisdn
    AND b.acct_type_cd = 0
    AND a.tot_usg_dur > 0.1
    -- AND a.total_data_volume > 0.1
    AND a.upld_vol + a.dnld_vol > 0.1
    AND (par_key BETWEEN cast(FROM_TIMESTAMP('${MONTH_FDATE}','yyyyMMdd') as int)/*frist of month*/ AND cast(FROM_TIMESTAMP('${MONTH_LDATE}','yyyyMMdd') as int)/*end of month*/)
    AND b.mnth_id = cast('${MONTH_ID}' as int)
    AND (LOWER(app_nm) LIKE '%myanmar%'
    	OR LOWER(app_nm) IN ('zapya','tubemate','zawgyi one flipfont'))
GROUP BY 1,4;

--adhoc.webnapp_mm
DROP TABLE IF EXISTS ${DB_STAGE}.webapp_myanmar;
CREATE TABLE ${DB_STAGE}.webapp_myanmar stored AS parquet AS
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
	   , MAX(CASE WHEN country = 'myanmar' THEN cast(usage_duration as DECIMAL(38,3)) ELSE 0 END) AS usg_durn_webapp 
FROM temp_mm
GROUP BY 1;