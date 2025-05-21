/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM_001.sql
#  Project         :  Datamart Consolidation
#  Process name    :  VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM
#  Team            :  BI
#  Developer       :  Kanjana D.
#  SA              :  Kanjana D.
#  Description     :  
#  --------------------------------------------------------------------
#  Target Table    :  ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM						
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_FIN}  =  DTPVTA_FIN
#
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanjana D.	           2025-04-01	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM
(	
    ROW_NUM INT,
    VENDOR_NAME VARCHAR(210),
    CNT_NAME INT,
	BUSINESS_DATE DATE NOT NULL,
	PROCESS_NAME VARCHAR(250),
	EXECUTION_ID INT,
	DW_LAST_UPDATE_TIME TIMESTAMP,
	MNTH_ID  VARCHAR(6),
	VC_DATA_DT  DATE,
	VC_LOAD_DT  TIMESTAMP
);

TRUNCATE TABLE ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_GL_EXPENSE_VENDOR_NM
(
	ROW_NUM
	,VENDOR_NAME
	,CNT_NAME
	,BUSINESS_DATE
	,PROCESS_NAME
	,EXECUTION_ID
	,DW_LAST_UPDATE_TIME
	,MNTH_ID
	,VC_DATA_DT
	,VC_LOAD_DT
)
SELECT
	ROW_NUM
	,VENDOR_NAME
	,CNT_NAME
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,PROCESS_NAME
    ,EXECUTION_ID
    ,DW_LAST_UPDATE_TIME
	,TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') AS MNTH_ID
	,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    ${DB_AGG_FIN}.FN_DIM_GL_EXPENSE_VENDOR_NM
;