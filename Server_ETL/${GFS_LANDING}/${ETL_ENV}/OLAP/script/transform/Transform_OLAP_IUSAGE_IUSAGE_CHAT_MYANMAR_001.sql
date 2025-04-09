/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_CHAT_MYANMAR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_CHAT_MYANMAR
#  Team                 :  BI
#  Developer            :  NattawutK.
#  SA                   :  NattawutK.
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPVTT.CHAT_MYANMAR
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

--adhoc.chat_mm
DROP TABLE IF EXISTS ${DB_STAGE}.temp_chat_myanmar;
CREATE TABLE ${DB_STAGE}.temp_chat_myanmar stored AS parquet AS
SELECT cast('${MONTH_ID}' as int) AS mnth_id
	   , b.subr_id
	   , cast(CASE
            WHEN app_nm LIKE '%LINE%' THEN 'LINE'
            WHEN app_nm LIKE '%QQ%' THEN 'QQ'
         ELSE app_nm END as varchar(500) ) AS app_nm
	   , SUM(tot_usg_dur) AS usage_duration
	   , SUM(CASE WHEN srvc_type IN ('IM','VoIP') THEN tot_usg_dur  ELSE 0 END) AS dur_imvoip
	   , SUM(CASE WHEN srvc_type IN ('VoIP') THEN tot_usg_dur  ELSE 0 END) AS dur_voip
	   , COUNT(DISTINCT CASE WHEN srvc_type IN ('VoIP') THEN par_key END) AS day_voip
FROM analytics.dtn_dna_cdr_hr a
INNER JOIN analytics.eom_subr_profile b ON a.resource_nbr = b.msisdn
	-- AND app_category = 'Communication' -- not used anymore
    AND app_nm IN ('QQ','SKYPE','WHATSAPP','BIPMESSENGER','DISCORD','FACEBOOK_MESSENGER','HANGOUTS','IMO','KAKAOTALK','KIK','LINE','TELEGRAM_MESSENGER','VIBER','WECHAT','SNAPCHAT','QQLIVE','LINE-APPS.COM','LINE-SCDN.NET','QQ.COM','AZARLIVE','FACETIME')
    AND b.acct_type_cd = 0
    AND a.tot_usg_dur > 0.1
    -- AND a.total_data_volume > 0.1 -- not used anymore
    AND a.upld_vol + a.dnld_vol > 0.1
    AND (par_key BETWEEN cast(FROM_TIMESTAMP('${MONTH_FDATE}','yyyyMMdd') as int)/*frist of month*/ AND cast(FROM_TIMESTAMP('${MONTH_LDATE}','yyyyMMdd') as int)/*end of month*/)
    AND b.mnth_id = cast('${MONTH_ID}' as int)
GROUP BY b.mnth_id
	, b.subr_id
        , cast(CASE
            WHEN app_nm LIKE '%LINE%' THEN 'LINE'
            WHEN app_nm LIKE '%QQ%' THEN 'QQ'
         ELSE app_nm END as varchar(500)) ;

--adhoc.chat_mm_desc

drop table ${DB_STAGE}.chat_myanmar;

create table ${DB_STAGE}.chat_myanmar stored AS parquet AS 
SELECT  mnth_id
,subr_id
,cast( application_name as varchar(500)) as application_name
,cast(usg_durn_chat as decimal(38,3)) as usg_durn_chat
,cast(durn_imvoip as decimal(38,3)) as durn_imvoip
,cast(durn_voip as decimal(38,3)) as durn_voip
FROM
(
SELECT mnth_id
,subr_id
,cast( app_nm as varchar(500)) as application_name
,usage_duration as usg_durn_chat
,dur_imvoip as durn_imvoip
,dur_voip as durn_voip
	   , ROW_NUMBER() OVER(PARTITION BY subr_id ORDER BY (usage_duration*-1), (DUR_VOIP*-1)) AS R
FROM ${DB_STAGE}.temp_chat_myanmar
) A
WHERE R=1;