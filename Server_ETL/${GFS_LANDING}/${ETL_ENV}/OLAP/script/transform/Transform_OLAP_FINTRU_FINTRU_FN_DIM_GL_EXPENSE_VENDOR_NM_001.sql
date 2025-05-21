/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_FN_DIM_GL_EXPENSE_VENDOR_NM_001.sql
#  Project       :  Datamart Consolidation
#  Process name  :  
#  Team          :  BI
#  Developer     :  KanjanaD
#  SA            :  KanjanaD
#  Description   :  
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTDVTA_FIN.FN_FCT_GL_EXPENSE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTDVTT
#      ${DB_ODS}      =  DTDVTO
#      ${DB_AGG}      =  DTDVTA_FIN
#      ${DB_TRG}      =  DTDVTA_FIN
#      ${DB_COMMON}   =  DTDVTC
#      ${DB_BASE}     =  DTDVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       KanjanaD     2024-12-03         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

/* CREATE TABLE IF NOT EXISTS ${DB_STAGE}.FN_DIM_GL_EXPENSE_VENDOR_NM (
	ROW_NUM NUMERIC,
    VENDOR_NAME VARCHAR(210),
    CNT_NAME NUMERIC
); */
--##### DELETE DATA BEFORE INSERT TO TARGET ####--
--DELETE FROM ${DB_STAGE}.FN_DIM_GL_EXPENSE_VENDOR_NM;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	ROW_NUM
	,VENDOR_NAME
	,CNT_NAME
	,BUSINESS_DATE
)

SELECT 
	ROW_NUM
	,VENDOR_NAME
	,CNT_NAME
	,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM
       (
        SELECT 
        	GL_EXP.ROW_NUM
        	,V_NAME.VENDOR_NAME
        	,COUNT(V_NAME.VENDOR_NAME) OVER (PARTITION BY GL_EXP.ROW_NUM)  AS CNT_NAME
                       FROM ${DB_TRG}.FN_FCT_GL_EXPENSE GL_EXP
                       LEFT JOIN 
                       	(SELECT DISTINCT UPPER(REPLACE(TRIM(VENDOR_NAME),'"','')) AS VENDOR_NAME
                                 FROM ${DB_ODS}.DIM_SAP_VENDOR_NAME
                                 WHERE UPPER(REPLACE(TRIM(VENDOR_NAME),'"','')) 
                                 	IN (
                                 		SELECT DISTINCT UPPER(REPLACE(TRIM(ASSIGNMENT),'"',''))
                                 		FROM ${DB_TRG}.FN_FCT_GL_EXPENSE
                                 		WHERE VENDOR_NAME IS NULL
                                              AND ASSIGNMENT IS NOT NULL
                                              AND NOT REGEXP_LIKE(TRIM(ASSIGNMENT), '^[0-9]+$'))
                        ) V_NAME
                       ON UPPER(REPLACE(TRIM(V_NAME.VENDOR_NAME),'"','')) = UPPER(REPLACE(TRIM(GL_EXP.ASSIGNMENT),'"',''))
                       WHERE GL_EXP.VENDOR_NAME IS NULL
                       AND GL_EXP.ASSIGNMENT IS NOT NULL
                       AND  NOT REGEXP_LIKE(TRIM(GL_EXP.ASSIGNMENT), '^[0-9]+$')
         ) CONV_NAME
  WHERE CONV_NAME.CNT_NAME = 1;
  

