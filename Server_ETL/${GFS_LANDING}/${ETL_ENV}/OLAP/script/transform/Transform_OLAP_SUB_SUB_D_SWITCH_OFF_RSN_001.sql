/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_D_SWITCH_OFF_RSN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_D_SWITCH_OFF_RSN
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_D_SWITCH_OFF_RSN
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
#  1.0		Nattawut K.	           15-09-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_SWTCH_OFF_RSN
ON COMMIT PRESERVE ROWS AS 
SELECT SFRS.SWOF_RESN_CODE AS SWOF_RSN_CD --WAIT CONFIG
    ,SFRS.SWOF_RESN_CODE AS  SWOF_RSN_SRC_CD
    ,SFRS.SFRS_DESC AS SWOF_RSN_TYPE_NM
    ,SWOF_ANLS.ANLS_DESC AS SWOF_RSN_ANLS_NM
    ,CASE WHEN SWOF_ANLS.CHRN_TYPE = '0' THEN 'NON CHURN' 
          WHEN SWOF_ANLS.CHRN_TYPE = '1' THEN 'CHURN' 
          WHEN SWOF_ANLS.CHRN_TYPE = '2' THEN 'ADJUST' 
     END AS SWOF_RSN_ANLS_GRP_NM
	,'Switch Off' AS SWOF_RSN_CLASS

FROM ${DB_ODS}.DIM_CCB_CS_SFRS_PCN SFRS

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SFRT SFRT
ON SFRS.SWOF_RESN_TYPE = SFRT.SWOF_RESN_TYPE
AND SFRT.FILE_DATE =  '${DATE_DATE}'::DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SWOF_ANLS SWOF_ANLS
ON SFRS.ANLS_CODE = SWOF_ANLS.ANLS_CODE
AND SWOF_ANLS.FILE_DATE =  '${DATE_DATE}'::DATE 
WHERE SFRS.FILE_DATE = '${DATE_DATE}'::DATE 
;

/*-------------------------------------------------------------
 --INSERT/UPDATE => SUB_D_SWITCH_OFF_RSN_SUB
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(SWOF_RSN_CD
,SWOF_RSN_SRC_CD
,SWOF_RSN_TYPE_NM
,SWOF_RSN_ANLS_NM
,SWOF_RSN_ANLS_GRP_NM
,SWOF_RSN_CLASS
,BUSINESS_DATE
)
SELECT 
SWOF_RSN_CD
,SWOF_RSN_SRC_CD
,SWOF_RSN_TYPE_NM
,SWOF_RSN_ANLS_NM
,SWOF_RSN_ANLS_GRP_NM
,SWOF_RSN_CLASS
,'${DATE_DATE}' AS BUSINESS_DATE

FROM TEMP_SUB_D_SWTCH_OFF_RSN ;
