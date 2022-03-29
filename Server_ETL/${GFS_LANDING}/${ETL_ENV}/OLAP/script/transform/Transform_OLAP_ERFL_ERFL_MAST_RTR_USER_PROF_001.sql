/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_MAST_RTR_USER_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MAST_RTR_USER_PROF.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  E-Refill Master
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MAST_RTR_USER_PROF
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

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_RTR_USER_PROF ;
CREATE TABLE ${DB_STAGE}.VOL_MAST_RTR_USER_PROF AS
SELECT PP.PARTNER_CODE AS RTR_ID
 ,UP.USER_ID AS RTR_USR_ID
 ,PP.PARTNER_CODE AS RTR_CD
 ,UP.USER_ID AS RTR_USER_CD
 ,UP.FRST_NAME AS RTR_USR_FRST_NM
 ,UP.LAST_NAME AS RTR_USR_LAST_NM
 ,UP.USER_STTS AS RTR_USR_STAT
 ,UP.PRFL_STTS AS RTR_USR_PROF_STAT
 ,UP.REGS_DATE AS RTR_USR_CRTD_DTTM
 ,UP.SUBR_NUMB AS RTR_MSISDN
FROM  (SELECT * FROM ${DB_ODS}.DIM_DMS_USER_PROFILE WHERE FILE_DATE = DATE'${DATE_DATE}' ) AS UP
LEFT  JOIN (SELECT DEALER_CODE_UTIBA, PARTNER_CODE
            FROM ${DB_BASE}.DWR_DMS_PARTNER_PROFILE 
            LIMIT 1 OVER(PARTITION BY DEALER_CODE_UTIBA ORDER BY STATUS ASC, CREATED_DATE DESC)
           ) AS PP 
ON    UP.COMP_ID = PP.DEALER_CODE_UTIBA
WHERE 1=1
AND   UP.USER_TYPE = 'RTR_USER'
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      RTR_ID
      ,RTR_USR_ID
      ,RTR_CD
      ,RTR_USER_CD
      ,RTR_USR_FRST_NM
      ,RTR_USR_LAST_NM
      ,RTR_USR_STAT
      ,RTR_USR_PROF_STAT
      ,RTR_USR_CRTD_DTTM
      ,RTR_MSISDN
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
SELECT RTR_ID
      ,RTR_USR_ID
      ,RTR_CD
      ,RTR_USER_CD
      ,RTR_USR_FRST_NM
      ,RTR_USR_LAST_NM
      ,RTR_USR_STAT
      ,RTR_USR_PROF_STAT
      ,RTR_USR_CRTD_DTTM
      ,RTR_MSISDN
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
FROM  ${DB_STAGE}.VOL_MAST_RTR_USER_PROF
;


DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_RTR_USER_PROF ;
