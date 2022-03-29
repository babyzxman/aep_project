/*------------------------------------------------------------------------------
-- Script Name    : Export_DAIL_NPS_SURVEY.sql
-- Description    : export file NPS data for analytic
-- Script Author  : Sunisa N.
-- Created Date   : 2018-12-17
-- Change Log     : 2019-03-04 : Change '${BUSINESSDATE}' -3 to '${BUSINESSDATE}' -2
--                : 2019-04-04 : Modify condition to filter source only SURVEY_TYPE_FLAG = '01) Normal'
--                : 2020-06-11 : Add field SIM_SPCL_TYPE_SEGMENT
--                : 2020-08-08 : Watcharin KO. SR363167 
--                               Add Field NPS_WHY_COMMENT,NTWK_COVERAGE_FLAG
--                                        ,VOICE_QUALITY_FLAG,DATA_QUALITY_FLAG
--                                        ,BILLING_FLAG,AGENT_SRVC_FLAG,OTHER_FLAG
--                                        ,COVERAGE_LOCN,COVERAGE_LOCN_COMMENT,COVERAGE_LOCN_DESC
--                : 2021-09-02 : Maytavee J. Add Field SURVEY_GRP , SUBS_GROUP , MOST_USED_CELL_SITE
------------------------------------------------------------------------------*/
SELECT
       CAST('NPS_SEND_DT' AS VARCHAR(255))|| '|' ||
       CAST('MSISDN' AS VARCHAR(255))|| '|' ||
       CAST('PROVINCE_EN' AS VARCHAR(255))|| '|' ||
       CAST('AMPHUR_EN' AS VARCHAR(255))|| '|' ||
       CAST('TUMBON_EN' AS VARCHAR(255))|| '|' ||
       CAST('NPS_SCORE' AS VARCHAR(255))|| '|' ||
       CAST('NPS_COMMENT' AS VARCHAR(255))|| '|' ||
       CAST('SEGMENT' AS VARCHAR(255)) || '|' ||
--Add By SR363167 
       CAST('NPS_WHY_COMMENT' AS VARCHAR(255)) || '|' ||
       CAST('NTWK_COVERAGE_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('VOICE_QUALITY_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('DATA_QUALITY_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('BILLING_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('AGENT_SRVC_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('OTHER_FLAG' AS VARCHAR(255)) || '|' ||
       CAST('COVERAGE_LOCN' AS VARCHAR(255)) || '|' ||
       CAST('COVERAGE_LOCN_COMMENT' AS VARCHAR(255)) || '|' ||
       CAST('COVERAGE_LOCN_DESC' AS VARCHAR(255)) || '|' ||
       CAST('SURVEY_GRP' AS VARCHAR(255)) || '|' ||
       CAST('SUBS_GROUP' AS VARCHAR(255)) || '|' ||
       CAST('MOST_USED_CELL_SITE' AS VARCHAR(255))
       AS TXT
-- FROM ${CTLVWDB}.CTLFW_PROCESS
-- WHERE PROCESS_NAME = 'P_OB_DAIL_NPS_SURVEY_D'
;

SELECT
  COALESCE(to_char(COALESCE(NPS_SEND_DT,CONTACT_DT), 'YYYY-MM-DD'), '') || '|' ||
  COALESCE(CAST(${DB_BASE}.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(PROVINCE_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(AMPHUR_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(TUMBON_EN) AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(NPS_SCORE AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(NPS_COMMENT AS VARCHAR (255)), '') || '|' ||
  COALESCE(CAST(TRIM(SIM_SPCL_TYPE_SEGMENT) AS VARCHAR (255)), '') || '|' ||
--Add By SR363167 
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
-- WHERE CAST(COALESCE(NPS_SEND_DT,CONTACT_DT) AS DATE) BETWEEN TO_DATE((DATE '${BUSINESSDATE}' -2)::VARCHAR(30),'YYYYMM') AND (DATE '${BUSINESSDATE}' -2)
WHERE CAST(COALESCE(NPS_SEND_DT,CONTACT_DT) AS DATE) BETWEEN TO_DATE((date_trunc('MONTH', DATE '${BUSINESSDATE}'-2) -2)::VARCHAR(30),'YYYY-MM-DD') AND (DATE '${BUSINESSDATE}' -2)
  AND NPS_SCORE IS NOT NULL
  AND AOU_DAY > 30
  AND SURVEY_TYPE_FLAG = '01) Normal'
;
