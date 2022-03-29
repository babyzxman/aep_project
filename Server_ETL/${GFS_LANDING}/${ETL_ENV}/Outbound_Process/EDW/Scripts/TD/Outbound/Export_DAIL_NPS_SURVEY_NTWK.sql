/*-----------------------------------------------------------------------------
-- Script Name    :  EXPORT_DAIL_NPS_SURVEY_NTWK.sql
-- Description    :  export file NPS data for analytic
-- Script Author  :  Watcharin KO.
-- Created Date   :  2019-10-08
-- Change Log     : 
-- Dated           Changed By             Descriptions
-- 2020-06-04      Sunisa N.              Add field SIM_SPCL_TYPE_SEGMENT
-- 2020-08-19      Watcharin Ko.          Add Field NPS_WHY_COMMENT,NTWK_COVERAGE_FLAG
--                                                 ,VOICE_QUALITY_FLAG,DATA_QUALITY_FLAG
--                                                 ,BILLING_FLAG,AGENT_SRVC_FLAG,OTHER_FLAG
--                                                 ,COVERAGE_LOCN,COVERAGE_LOCN_COMMENT,COVERAGE_LOCN_DESC
-- 2021-09-02      Maytavee J.            Add Field SURVEY_GRP , SUBS_GROUP , MOST_USED_CELL_SITE
------------------------------------------------------------------------------*/
SELECT
       'NPS_SEND_DATE'
       ,'MSISDN'
       ,'PROVINCE_EN'
       ,'AMPHUR_EN'
       ,'TUMBON_EN'
       ,'NPS_SCORE'
       ,'NPS_COMMENT' 
       ,'FILE_DATE'
       ,'UPDATED_DATE'
       ,'Subs type'
       ,'NPS feedback date'
       ,'data usage MB total'
       ,'data usage MB - L23'
       ,'data usage MB - L21'
       ,'data usage MB - E18'
       ,'data usage MB - U21'
       ,'data usage MB - U08'
       ,'data usage MB - G18'
       ,'Voice MOU total'
       ,'Voice MOU - L23'
       ,'Voice MOU - L21'
       ,'Voice MOU - E18'
       ,'Voice MOU - U21'
       ,'Voice MOU - U08'
       ,'Voice MOU - G18'
       ,'AOU'
       ,'SEGMENT'
       --Add By SR364792  
       ,'NPS_WHY_COMMENT'
       ,'NTWK_COVERAGE_FLAG'
       ,'VOICE_QUALITY_FLAG'
       ,'DATA_QUALITY_FLAG'
       ,'BILLING_FLAG'
       ,'AGENT_SRVC_FLAG'
       ,'OTHER_FLAG'
       ,'COVERAGE_LOCN'
       ,'COVERAGE_LOCN_COMMENT'
       ,'COVERAGE_LOCN_DESC'
       ,'SURVEY_GRP'
       ,'SUBS_GROUP'
       ,'MOST_USED_CELL_SITE'
;

SELECT
--Profile
  COALESCE(to_char(COALESCE(NPS_SEND_DT,CONTACT_DT), 'YYYY-MM-DD'), '') || '|' ||
  COALESCE(CAST(${DB_BASE}.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(PROVINCE_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(AMPHUR_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(TUMBON_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(NPS_SCORE AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(NPS_COMMENT) AS VARCHAR (255)), '') || '|' ||
  COALESCE(to_char(DATE '${BUSINESSDATE}', 'YYYY-MM-DD'), '') || '|' || --FILE_DATE
  COALESCE(to_char(CURRENT_DATE, 'YYYY-MM-DD'), '') || '|' || --UPDATED_DATE
  COALESCE(CAST(TRIM(ACCOUNT_TYPE) AS VARCHAR (255)), '') || '|' || --Subs type
  COALESCE(to_char(NPS_RESP_DT, 'YYYY-MM-DD'), '') || '|' || --NPS feedback date
--Data
  COALESCE(to_char(TOTAL_DATA_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
--COALESCE(CAST(COALESCE(TOTAL_2300MHZ_MBYTES,0)+COALESCE(DATA_4G2100MHZ_MBYTES,0)+
--COALESCE(DATA_4G1800MHZ_MBYTES,0)+COALESCE(DATA_3G2100MHZ_MBYTES,0)+
--COALESCE(DATA_3G850MHZ_MBYTES,0)+COALESCE(DATA_2G_MBYTES,0)+
--COALESCE(DATA_NA_MBYTES,0) AS VARCHAR (255)), '') || '|' ||
  COALESCE(to_char(TOTAL_2300MHZ_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(DATA_4G2100MHZ_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(DATA_4G1800MHZ_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(DATA_3G2100MHZ_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(DATA_3G850MHZ_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(DATA_2G_MBYTES::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
--COALESCE(DATA_NA_MBYTES,0)
--Voice
  COALESCE(to_char((COALESCE(VC_4G2300MHZ_MOU,0) +
  COALESCE(VC_4G2100MHZ_MOU,0) + COALESCE(VC_4G1800MHZ_MOU,0) +
  COALESCE(VC_3G2100MHZ_MOU,0) + COALESCE(VC_3G850MHZ_MOU,0) +
  COALESCE(VC_2G_MOU,0) + COALESCE(VC_NA_MOU,0))::DECIMAL(18,4),'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_4G2300MHZ_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_4G2100MHZ_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_4G1800MHZ_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_3G2100MHZ_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_3G850MHZ_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
  COALESCE(to_char(VC_2G_MOU::DECIMAL(18,4), 'FM9999999990.9990'), '') || '|' ||
--COALESCE(VC_NA_MOU,0)
--AOU
  --COALESCE(CAST('FUP' AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(AOU_BAND AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(SIM_SPCL_TYPE_SEGMENT AS VARCHAR (255)), '') || '|' ||
  
  --Add By SR364792  
  COALESCE(CAST(TRIM(NPS_WHY_COMMENT) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(NTWK_COVERAGE_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(VOICE_QUALITY_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(DATA_QUALITY_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(BILLING_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(AGENT_SRVC_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(OTHER_FLAG) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(COVERAGE_LOCN AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(COVERAGE_LOCN_COMMENT) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(COVERAGE_LOCN_DESC) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(SURVEY_GRP) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(CASE WHEN SURVEY_GRP IN ('Myanmar','Cambodia','IVR Myanmar','IVR Cambodia' ) THEN 'Migrant'
			  WHEN ACCOUNT_TYPE = 'POSTPAID' THEN 'Postpaid'
			  WHEN ACCOUNT_TYPE = 'PREPAID' THEN 'Prepaid' END) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(MOST_USED_CELL_SITE) AS VARCHAR (255)), '')  
  AS TXT
FROM ${DB_AGG}.DAIL_NPS_SURVEY
WHERE CAST(COALESCE(NPS_SEND_DT,CONTACT_DT) AS DATE) BETWEEN TO_DATE( '${BUSINESSDATE}' ,'YYYY-MM') AND (DATE '${BUSINESSDATE}')
  AND NPS_SCORE IS NOT NULL
  AND SURVEY_TYPE_FLAG = '01) Normal'
;
