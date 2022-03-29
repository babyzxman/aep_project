/*#######################################################################
#  Script          :  Transform_OLAP_ERFL_ERFL_MAST_DTR_NODE_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MAST_DTR_NODE_PROF.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  E-Refill Master
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MAST_DTR_NODE_PROF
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

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_DTR_NODE_PROF;
CREATE TABLE ${DB_STAGE}.VOL_MAST_DTR_NODE_PROF AS 
SELECT DMS_DTR.PARTNER_CODE AS DTR_ID
      ,RTR_COMP.PARTNER_CODE AS DTR_NODE_ID
      ,DMS_DTR.PARTNER_CODE AS DTR_CD
      ,RTR_COMP.PARTNER_CODE AS DTR_NODE_CD
      ,PS.FIRST_NAME||' '||PS.LAST_NAME AS DTR_NODE_NM
      ,RTR_COMP.STATUS AS DTR_NODE_PROF_STAT
      ,CASE WHEN RTR_COMP.STATUS = 'Active' THEN 'E' 
            WHEN RTR_COMP.STATUS = 'SUSPNSN_INPRGS' THEN 'E'  
            WHEN RTR_COMP.STATUS = 'DEBRDNG_COMPLTD' THEN 'D'
			ELSE RTR_COMP.STATUS END AS DTR_NODE_COMP_STAT
FROM  ${DB_BASE}.DWR_DMS_PARTNER_PROFILE AS RTR_COMP
INNER JOIN  (SELECT  PARTNER_TYPE_ID,PARTNER_TYPE
			FROM (	SELECT  PARTNER_TYPE_ID,PARTNER_TYPE
					FROM ${DB_ODS}.DIM_DMS_PARTNER_TYPE 
					WHERE FILE_DATE = DATE'${DATE_DATE}'
					UNION ALL 
					SELECT PARTNER_TYPE_ID,PARTNER_TYPE
					FROM ${DB_BASE}.DEF_PARTNER_TYPE_NODE
					) XX
			WHERE PARTNER_TYPE = 'NODE') AS PT
ON    RTR_COMP.PARTNER_TYPE_ID = PT.PARTNER_TYPE_ID
AND   RTR_COMP.DEALER_CODE_UTIBA IS NOT NULL
LEFT  JOIN ${DB_BASE}.DWR_DMS_PARTNER_PERSON AS PS
ON    RTR_COMP.PARTNER_ID = PS.PARTNER_ID
LEFT  JOIN ${DB_BASE}.DWR_DMS_PARTNER_PROFILE AS DMS_DTR 
ON    RTR_COMP.PARENT_PARTNER_ID = DMS_DTR.PARTNER_ID
LIMIT 1 OVER(PARTITION BY RTR_COMP.DEALER_CODE_UTIBA ORDER BY RTR_COMP.STATUS ASC, RTR_COMP.CREATED_DATE DESC ) 
;
 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(      DTR_ID
      ,DTR_NODE_ID
      ,DTR_CD
      ,DTR_NODE_CD
      ,DTR_NODE_NM
      ,DTR_NODE_PROF_STAT
      ,DTR_NODE_COMP_STAT
      ,REC_START_DT
      ,REC_END_DT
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
      ,DTR_NODE_ID
      ,DTR_CD
      ,DTR_NODE_CD
      ,DTR_NODE_NM
      ,DTR_NODE_PROF_STAT
      ,DTR_NODE_COMP_STAT
      ,'${DATE_DATE}' AS REC_START_DT
      ,'9999-12-31' AS REC_END_DT
      ,'${DATE_DATE}' AS START_DATE
      ,'9999-12-31' AS END_DATE
      ,0 AS RECORD_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS PROCESS_ID
      ,NULL AS UPDATE_PROCESS_NAME
      ,NULL AS UPDATE_PROCESS_ID
      ,NULL AS START_TS
      ,NULL AS END_TS
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_STAGE}.VOL_MAST_DTR_NODE_PROF ;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAST_DTR_NODE_PROF;
