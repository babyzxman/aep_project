/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_SIM_COST_PRICE_MAST_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       SASIPIN S.            13-11-2020      Initial Version
#  2.0       KRAILAS S.            07-03-2023      Add condition REGEXP_REPLACE(trim(SIM_SPCL_TYPE),'[^\\x20-\\x7E]','') for delete spacial characters
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    	SIM_SPCL_TYPE,
    	SIM_SPCL_TYPE_NM,
	PROD_TYPE_NM,
	SIM_PRICE,
	SRVC_REVN_AMT, 
	DEFAULT_REFILL,
	FLAG,
	COMP_CD,
    	FILE_DATE,
    	FILE_NAME,
    	RCRD_STRT_DT
)
SELECT
	REGEXP_REPLACE(trim(SIM_SPCL_TYPE),'[^\\x20-\\x7E]',''),
        trim(SIM_SPCL_TYPE_NM),
        trim(PROD_TYPE_NM),
        SIM_PRICE,
        SRVC_REVN_AMNT,
        DEFAULT_REFILL,
        trim(FLAG),
        trim(COMP_Code),
        FILE_DATE,
        FILE_NAME,
	'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_DEF_SIM_COST_PRICE_MAST
WHERE FILE_DATE = DATE'${DATE_DATE}';


