/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE_001.sql
#  Project         :  Datamart Consolidation
#  Process name    :  VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE
#  Team            :  BI
#  Developer       :  Kanjana D.
#  SA              :  Kanjana D.
#  Description     :  Master account NPAE
#  --------------------------------------------------------------------
#  Target Table    :  ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE						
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

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE
(	
    GL			VARCHAR(60),
	GL_NAME		VARCHAR(300),
	GL_GRP_L1	VARCHAR(300),
	GL_GRP_L2	VARCHAR(300),
	GL_GRP_L3	VARCHAR(300),
	GL_GRP_L4	VARCHAR(300),
	GL_GRP_L5	VARCHAR(300),
	GL_GRP_L6	VARCHAR(300),
	GL_GRP_L7	VARCHAR(300),
	GL_GRP_L8	VARCHAR(300),
	GL_GRP_L9	VARCHAR(300),
	GL_GRP_L10	VARCHAR(300),
	GL_GRP_L11	VARCHAR(300),
	LOADATETIME	TIMESTAMP,
	GL_FLG		VARCHAR(30),
	BUSINESS_DATE DATE NOT NULL,
	PROCESS_NAME VARCHAR(250),
	EXECUTION_ID INT,
	DW_LAST_UPDATE_TIME TIMESTAMP,
	MNTH_ID VARCHAR(6),
	VC_DATA_DT DATE,
	VC_LOAD_DT TIMESTAMP
);

TRUNCATE TABLE ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_FN_DIM_ACCT_LEVEL_NPAE
(
	GL			
	,GL_NAME		
    ,GL_GRP_L1	
	,GL_GRP_L2	
    ,GL_GRP_L3	
	,GL_GRP_L4	
    ,GL_GRP_L5	
    ,GL_GRP_L6	
    ,GL_GRP_L7	
	,GL_GRP_L8	
    ,GL_GRP_L9	
    ,GL_GRP_L10	
	,GL_GRP_L11	
    ,LOADATETIME	
    ,GL_FLG	
	,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
	,MNTH_ID
	,VC_DATA_DT
	,VC_LOAD_DT
)
SELECT
	NPAE.GL			
	,NPAE.GL_NAME		
    ,NPAE.GL_GRP_L1	
	,NPAE.GL_GRP_L2	
    ,NPAE.GL_GRP_L3	
	,NPAE.GL_GRP_L4	
    ,NPAE.GL_GRP_L5	
    ,NPAE.GL_GRP_L6	
    ,NPAE.GL_GRP_L7	
	,NPAE.GL_GRP_L8	
    ,NPAE.GL_GRP_L9	
    ,NPAE.GL_GRP_L10	
	,NPAE.GL_GRP_L11	
    ,NPAE.LOADATETIME	
    ,NPAE.GL_FLG	
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,NPAE.EXECUTION_ID
    ,NPAE.PROCESS_NAME
    ,NPAE.DW_LAST_UPDATE_TIME
	,TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') AS MNTH_ID
	,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    ${DB_AGG_FIN}.FN_DIM_ACCT_LEVEL_NPAE NPAE
;