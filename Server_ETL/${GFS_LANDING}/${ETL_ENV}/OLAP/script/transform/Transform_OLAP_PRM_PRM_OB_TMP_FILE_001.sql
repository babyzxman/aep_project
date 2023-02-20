/*#######################################################################
#  Script        :  Transform_OLAP_PRM_PRM_OB_TMP_FILE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_OB_TMP_FILE
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Postpaid Revenue Sharing 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.OB_TMP_FILE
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Gun.T            2020-10-16         Initial Version
#  2.0       Naruebej H.           2022-12-27      Change Execution_ID variable to Process_Name variable
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_TMP_FILE_${PROCESS_NAME} ;
 

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.T_OB_TMP_FILE_${PROCESS_NAME} AS (
SELECT DISTINCT 
	   A.INVC_MNTH AS INVC_MNTH
       ,A.SUB_APPL_CODE AS SUB_APPL_CODE
       ,A.BLPD_CODE
       ,A.ORG_PARTY_ID
    --    ,TRIM(COALESCE(SUB_APPL_CODE::CHAR,'')||'_'||(SUBSTR(A.ORG_NM||' ', 1, INSTR(A.ORG_NM||' ',' '))
    --    ||TRIM(SUBSTR(SUBSTR(A.ORG_NM||' ', INSTR(A.ORG_NM||' ',' ') + 1), 1,INSTR(SUBSTR(A.ORG_NM||' ', INSTR(A.ORG_NM||' ',' ') + 1),' ')))
    --    ||'_'||A.BLPD_CODE||'1'||'_'||SUBSTR(TRIM(A.INVC_MNTH::CHAR),5,2)||SUBSTR(TRIM(A.INVC_MNTH::CHAR),1,4)||'_'||TRIM(A.CO_TYPE_NM)||'.txt' )) AS FILE_NAME
       ,TRIM((A.SUB_APPL_CODE) || '_' || (SUBSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ', 1, INSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ',' ')) 
        || TRIM(SUBSTR(SUBSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ', INSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ',' ') + 1), 1, 
        INSTR(SUBSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ', INSTR(COALESCE(A.ORG_NM, 'UNKNOW_PROVIDER 1') || ' ',' ') + 1),' '))) 
        || '_' || BLPD_CODE || '1' || '_' || SUBSTR('${MONTH_ID}', 5, 2) || SUBSTR('${MONTH_ID}', 1, 4) 
        || '_' || TRIM(A.CO_TYPE_NM) || '.txt' )) AS FILE_NAME
       ,COALESCE(A.ORG_NM,'') AS ORG_NM
     ,A.CO_TYPE_NM
FROM ${DB_AGG}.OB_TMP_LOG_BILL_DTL AS A 
WHERE A.INVC_MNTH = '${MONTH_ID}'
);

-- truncate target table user need to keep lastest month only.
truncate table ${DB_AGG}.OB_TMP_FILE; 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    INVC_MNTH
    ,SUB_APPL_CODE
    ,BLPD_CODE
    ,ORG_PARTY_ID
    ,ORG_NM
    ,FILE_NAME
    ,CO_TYPE_NM
    ,INS_PROC_NAME
    ,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
)
SELECT
    INVC_MNTH::INT
    ,SUB_APPL_CODE
    ,BLPD_CODE
    ,ORG_PARTY_ID::INT
    ,ORG_NM
    ,FILE_NAME
    ,CO_TYPE_NM
    ,NULL AS INS_PROC_NAME
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,'${EXECUTION_ID}'   	AS EXECUTION_ID
    ,'${PROCESS_NAME}'   	AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.T_OB_TMP_FILE_${PROCESS_NAME} ;


DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_TMP_FILE_${PROCESS_NAME} ; 
