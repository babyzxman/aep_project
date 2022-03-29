/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_DUNNING_EXTRA_CREDIT_TERM_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DUNNING_EXTRA_CREDIT_TERM_HIST.sql
#  Team            :  BI
#  Developer       :  Wasin P.
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_DUNNING_EXTRA_CREDIT_TERM_HIST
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
#  1.0        Wasin P.        	25-01-2022      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_DUNNING_EXTRA_CREDIT_TERM_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
        DUNNING_GROUP
		,EXTRA_CREDIT
		,START_DATE			
        ,FILE_NAME
        ,FILE_DATE
		,BUSINESS_DATE
        ,RCRD_STRT_DT
)
SELECT   DUN.DUNNING_GROUP
		,DUN.EXTRA_CREDIT
		,DUN.START_DATE
        ,DUN.FILE_NAME
		,DUN.FILE_DATE
		,'${DATE_DATE}'::DATE as BUSINESS_DATE
		,DUN.START_DATE::timestamp AS RCRD_STRT_DT
			
FROM   ${DB_BASE}.DWR_DUNNING_EXTRA_CREDIT_TERM as DUN
WHERE  BUSINESS_DATE = '${DATE_DATE}'::DATE;