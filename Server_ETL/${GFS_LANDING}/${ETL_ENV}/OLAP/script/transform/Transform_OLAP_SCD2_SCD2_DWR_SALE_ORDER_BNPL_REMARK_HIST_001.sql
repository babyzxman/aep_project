/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_SALE_ORDER_BNPL_REMARK_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_SALE_ORDER_BNPL_REMARK_HIST.sql
#  Team            :  BI
#  Developer       :  Kosin Y.
#  SA              :  
#  Description     :  Master for DPDP-Product DOB-Partial
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_SALE_ORDER_BNPL_REMARK_HIST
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
#  1.0       Krailas S.        	   2023-10-04      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 


/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > dwr_sale_order_bnpl_remark_hist
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	SALE_ORDER_ID
	,REMARK
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	,RCRD_STRT_DT 
)
SELECT   
	SALE_ORDER_ID
	,REMARK
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE as BUSINESS_DATE
	,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT  
FROM ${DB_ODS}.dwo_sale_order_bnpl_remark
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;
