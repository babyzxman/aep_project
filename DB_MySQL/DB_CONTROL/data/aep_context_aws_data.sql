INSERT INTO ${DB_CONTROL}.aep_context_aws (region,ctxarea,ctxjob,ctxkey,ctxval,remarks) VALUES 
('BKK','S3_MASTER','','decryptPass','MzJHPwKkQZptK3c=',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','secretKey','TpnN0Ah5aV98/E6NDCaGG/KHqaRkOrUkQXVAdNcPgY3xZzDnFMjOMA==',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','accessKey','NlwZWHbhJTskxPDtZlRFrfvA4Dc=',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','landingPath','/${GFS_LANDING}/SRC_DATA/DIGITAL/DTAC_APP',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','data_encrypt','Y',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','feedFileName','<yyyyMMdd>_DTAC_APP_ACCESSLOG_S3',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','bucketName','dtacapp-bi-prod-306931602752',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','keyPrefix','bi-report',NULL)
,('BKK','mdd','dtac_app_accesslog_s3','feedExtention','.TXT',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','secretKey','TpnN0Ah5aV98/E6NDCaGG/KHqaRkOrUkQXVAdNcPgY3xZzDnFMjOMA==',NULL)
;
INSERT INTO ${DB_CONTROL}.aep_context_aws (region,ctxarea,ctxjob,ctxkey,ctxval,remarks) VALUES 
('BKK','mdd','dtac_id_daily_data_s3','accessKey','NlwZWHbhJTskxPDtZlRFrfvA4Dc=',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','landingPath','/${GFS_LANDING}/SRC_DATA/DIGITAL/DTAC_APP',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','data_encrypt','Y',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','feedFileName','<yyyyMMdd>_DTAC_ID_DAILY_DATA_S3',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','bucketName','dtacapp-bi-prod-306931602752',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','keyPrefix','bi-report',NULL)
,('BKK','mdd','dtac_id_daily_data_s3','feedExtention','.TXT',NULL);

INSERT INTO ${DB_CONTROL}.aep_context_aws (region,ctxarea,ctxjob,ctxkey,ctxval,remarks) VALUES 
 ('BKK','mdd','mdd_app_master_s3','secretKey','HmTuWgfFHdWISPqvJ0/IN2HVZXYZ6Od06mGtWoO13oeI5MfsZndkxg==',NULL)
,('BKK','mdd','mdd_app_master_s3','accessKey','NlwZWHmKqg7+knZcpjdFjbzbMGI=',NULL)
,('BKK','mdd','mdd_app_master_s3','landingPath','/${GFS_LANDING}/SRC_DATA/DIGITAL/DTAC_APP',NULL)
,('BKK','mdd','mdd_app_master_s3','data_encrypt','Y',NULL)
,('BKK','mdd','mdd_app_master_s3','feedFileName','<yyyyMMdd>_MDD_APP_MASTER_S3',NULL)
,('BKK','mdd','mdd_app_master_s3','bucketName','dtacapp-bi-uat-667039408989',NULL)
,('BKK','mdd','mdd_app_master_s3','keyPrefix','bi-report',NULL)
,('BKK','mdd','mdd_app_master_s3','feedExtention','.TXT',NULL)
;

INSERT INTO ${DB_CONTROL}.aep_context_aws (region,ctxarea,ctxjob,ctxkey,ctxval,remarks) VALUES 
,('BKK','mdd','mdd_offer_log_s3','secretKey','TpnN0Ah5aV98/E6NDCaGG/KHqaRkOrUkQXVAdNcPgY3xZzDnFMjOMA==',NULL)
,('BKK','mdd','mdd_offer_log_s3','accessKey','NlwZWHbhJTskxPDtZlRFrfvA4Dc=',NULL)
,('BKK','mdd','mdd_offer_log_s3','landingPath','/${GFS_LANDING}/SRC_DATA/DIGITAL/DTAC_APP',NULL)
,('BKK','mdd','mdd_offer_log_s3','data_encrypt','Y',NULL)
,('BKK','mdd','mdd_offer_log_s3','feedFileName','<yyyyMMdd>_MDD_OFFER_LOG_S3',NULL)
,('BKK','mdd','mdd_offer_log_s3','bucketName','dtacapp-bi-prod-306931602752',NULL)
,('BKK','mdd','mdd_offer_log_s3','keyPrefix','bi-report',NULL)
,('BKK','mdd','mdd_offer_log_s3','feedExtention','.TXT',NULL)
;
