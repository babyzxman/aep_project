/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_MAST_DTR_USER_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MAST_DTR_USER_PROF.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  E-Refill Master
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MAST_DTR_USER_PROF
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		.	         		  21-01-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_DTR_USER_PROF ;
CREATE TABLE ${DB_STAGE}.VOL_MAST_DTR_USER_PROF AS 
SELECT PP.PARTNER_CODE AS DTR_ID
      ,UP.USER_ID AS DTR_USER_ID
      ,PP.PARTNER_CODE AS DTR_CD
      ,UP.USER_ID AS DTR_USER_CD
      ,UP.SUBR_NUMB AS DTR_MSISDN
FROM  (SELECT * FROM ${DB_ODS}.DIM_DMS_USER_PROFILE WHERE FILE_DATE = DATE'${DATE_DATE}') AS UP
LEFT  JOIN (SELECT DEALER_CODE_UTIBA, PARTNER_CODE
            FROM ${DB_BASE}.DWR_DMS_PARTNER_PROFILE 
            LIMIT 1 OVER(PARTITION BY DEALER_CODE_UTIBA ORDER BY STATUS ASC, CREATED_DATE DESC)
           ) AS PP 
ON    UP.COMP_ID = PP.DEALER_CODE_UTIBA
WHERE UP.USER_TYPE = 'DTR_USER'
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      DTR_ID
      ,DTR_USER_ID
      ,DTR_CD
      ,DTR_USER_CD
      ,DTR_MSISDN
      ,START_DATE
      ,END_DATE
      ,RECORD_DELETED_FLAG
      ,CTL_ID
      ,PROCESS_ID
      ,UPDATE_PROCESS_NAME
      ,UPDATE_PROCESS_ID
      ,START_TS
      ,END_TS
      ,BUSINESS_DATE
)
SELECT DTR_ID
      ,DTR_USER_ID
      ,DTR_CD
      ,DTR_USER_CD
      ,DTR_MSISDN
      ,'${DATE_DATE}' AS START_DATE
      ,'9999-12-31' AS END_DATE
      ,'0' AS RECORD_DELETED_FLAG
      ,0 AS CTL_ID
      ,NULL AS PROCESS_ID
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID
      ,NULL AS START_TS
      ,NULL AS END_TS
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_STAGE}.VOL_MAST_DTR_USER_PROF
;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_DTR_USER_PROF ;
