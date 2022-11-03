/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_COR_WIFI_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_COR_WIFI
#  Team                 :  BI
#  Developer            :  NattawutK.
#  SA                   :  NattawutK.
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPVTC.DAIL_COR_WIFI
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
#  1.0     NattawutK.                2022-04-12            Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

refresh ${DB_ODS}.dwo_cdr_cor_wifi;

DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T01;
   
CREATE TABLE ${DB_STAGE}.T_DAIL_COR_WIFI_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT
    *
FROM 
     ${DB_ODS}.dwo_cdr_cor_wifi
WHERE FILE_Date  = '${DATE_DATE}'
);

refresh ${DB_STAGE}.T_DAIL_COR_WIFI_T01;
refresh ${DB_ODS}.dim_master_cor_wifi;

DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T02;

CREATE TABLE ${DB_STAGE}.T_DAIL_COR_WIFI_T02
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
select STRLEFT(a.acct_start_time,10) as usage_date
,a.username
,a.location_name
,a.location_group
,a.servicename
,b.pk_name
,b.pk_code as usage_package_code
,b.service_code as usage_service_code
,b.pk_description as usage_package_name
,cast(b.price_price as varchar(20)) as package_fee_thb
,b.pk_type as package_type
,b.acct_type as package_acct_type
,b.charge_type as package_charge_type
,b.bu_bu as package_bu
,a.auth_type
,a.acct_session_id
,sum(acct_input_octets+acct_output_octets)/(1024*1024) as Volume_MB
,sum(acct_input_octets)/(1024*1024)  as Volume_Upload_MB
,sum(acct_output_octets)/(1024*1024)  as Volume_Download_MB
,SUBSTRING(cast(cast(sum(acct_session_time) as timestamp)as string),12) as Duration_M
from ${DB_STAGE}.T_DAIL_COR_WIFI_T01 a 
left join ${DB_ODS}.dim_master_cor_wifi b
on a.servicename = b.rim_code
and b.FILE_DATE = '${DATE_DATE}'
where a.acct_status_type = '2'
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
);

refresh ${DB_STAGE}.T_DAIL_COR_WIFI_T02;
refresh ${DB_COMMON}.sub_d_profile_subscription_daily;

DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T03;

CREATE TABLE ${DB_STAGE}.T_DAIL_COR_WIFI_T03
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
select cast(a.usage_date as varchar(10)) as usage_date
,b.sbscrpn_id
,b.acct_id
,b.msisdn 
,a.username
,cast((case when b.sbscrpn_id is not null then 'DTAC'
 else 'NoN-DTAC' end) as varchar(10)) as dtac_flg
,a.location_name
,a.location_group
,a.servicename
,a.pk_name
,a.usage_package_code
,a.usage_service_code
,a.usage_package_name
,a.package_fee_thb
,a.package_type
,a.package_acct_type
,a.package_charge_type
,a.package_bu
,a.auth_type
,a.acct_session_id
,a.volume_mb
,a.volume_upload_mb
,a.volume_download_mb
,cast(a.duration_m as varchar(8)) as duration_m
from ${DB_STAGE}.T_DAIL_COR_WIFI_T02 a
left join ${DB_COMMON}.sub_d_profile_subscription_daily b
on a.username = b.msisdn
and b.day_id = '${DATE_DATE}'
);

refresh ${DB_STAGE}.T_DAIL_COR_WIFI_T03;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
usage_date
,sbscrpn_id
,acct_id
,msisdn
,username
,dtac_flg
,location_name
,location_group
,servicename
,pk_name
,usage_package_code
,usage_service_code
,usage_package_name
,package_fee_thb
,package_type
,package_acct_type
,package_charge_type
,package_bu
,auth_type
,acct_session_id
,volume_mb
,volume_upload_mb
,volume_download_mb
,duration_m
,business_date
)
SELECT
    usage_date
    ,sbscrpn_id
    ,acct_id
    ,msisdn
    ,username
    ,dtac_flg
    ,location_name
    ,location_group
    ,servicename
    ,pk_name
    ,usage_package_code
    ,usage_service_code
    ,usage_package_name
    ,package_fee_thb
    ,package_type
    ,package_acct_type
    ,package_charge_type
    ,package_bu
    ,auth_type
    ,acct_session_id
    ,cast(volume_mb as decimal(12,4)) as volume_mb
    ,cast(volume_upload_mb as decimal(12,4)) as volume_upload_mb
    ,cast(volume_download_mb as decimal(12,4)) as volume_download_mb
    ,duration_m
    ,CAST('${DATE_DATE}' AS VARCHAR(10)) AS business_date
FROM ${DB_STAGE}.T_DAIL_COR_WIFI_T03 ;
--DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T01;
--DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T02;
--DROP TABLE IF EXISTS ${DB_STAGE}.T_DAIL_COR_WIFI_T03;

