/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_DEF_CMAX_PAYMENT_METHOD_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DEF_CMAX_PAYMENT_METHOD_HIST.sql
#  Team            :  BI
#  Developer       :  Kosin Y.
#  SA              :  
#  Description     :  Master for Dunning Group Credit Limit
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_DEF_CMAX_PAYMENT_METHOD_HIST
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
#  1.0       Kosin Y.        	   2022-08-23      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_DEF_CMAX_PAYMENT_METHOD_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
		PMT_METH
		,SCORE
		,EFFCTV_DT
		,EXP_DT
		,FILLER
		,FILE_NAME
		,FILE_DATE
		,BUSINESS_DATE
		,RCRD_STRT_DT 
)
SELECT   
		PMT_METH
		,SCORE
		,EFFCTV_DT
		,EXP_DT
		,FILLER
		,FILE_NAME
		,FILE_DATE
		,'${DATE_DATE}'::DATE as BUSINESS_DATE
		,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT  
FROM ${DB_ODS}.DIM_DEF_CMAX_PAYMENT_METHOD

WHERE FILE_DATE = DATE '${DATE_DATE}'
;
