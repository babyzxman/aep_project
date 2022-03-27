/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_D_SWITCH_ON_RSN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_D_SWITCH_ON_RSN
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_D_SWITCH_ON_RSN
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

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_D_SWTCH_ON_RSN
ON COMMIT PRESERVE ROWS AS 
SELECT SNRS.SWON_RESN_CODE AS SWON_RSN_CD --WAIT CHECK
    ,SNRS.SWON_RESN_CODE AS SWON_RSN_SRC_CD
    ,SNRS.SNRS_DESC AS SWON_RSN_NM
    ,SNRT.SNRT_DESC AS SWON_RSN_TYPE_NM
    ,SWON_ANLS.ANLS_DESC AS SWON_ANLS_NM
    ,SWON_ANLS.SALE_FLAG AS SWON_ANLS_GRP_CD
    ,CASE WHEN SWON_ANLS.SALE_FLAG = 0 THEN 'NON SALE' ELSE 'SALE' END AS SWON_ANLS_GRP_NM
    ,'Switch On' AS SWON_RSN_CLASS 
    
FROM  ${DB_ODS}.DIM_CCB_CS_SNRS_PCN SNRS

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SNRT SNRT
ON SNRS.SWON_RESN_TYPE = SNRT.SWON_RESN_TYPE
AND SNRT.FILE_DATE = '${DATE_DATE}'::DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_SWON_ANLS SWON_ANLS
ON SNRS.ANLS_CODE = SWON_ANLS.ANLS_CODE
AND SWON_ANLS.FILE_DATE = '${DATE_DATE}'::DATE 
WHERE SNRS.FILE_DATE = '${DATE_DATE}'::DATE

;

/*-------------------------------------------------------------
 --INSERT/UPDATE => SUB_D_SWITCH_ON_RSN_SUB
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(SWON_RSN_CD
,SWON_RSN_SRC_CD
,SWON_RSN_NM
,SWON_RSN_TYPE_NM
,SWON_ANLS_NM
,SWON_ANLS_GRP_CD
,SWON_ANLS_GRP_NM
,SWON_RSN_CLASS
,BUSINESS_DATE
)
SELECT 
SWON_RSN_CD
,SWON_RSN_SRC_CD
,SWON_RSN_NM
,SWON_RSN_TYPE_NM
,SWON_ANLS_NM
,SWON_ANLS_GRP_CD
,SWON_ANLS_GRP_NM
,SWON_RSN_CLASS
,'${DATE_DATE}' AS BUSINESS_DATE

FROM TEMP_SUB_D_SWTCH_ON_RSN ;
