/***********************************************************************
#######################################################################
#  Script		   : Transform_OLAP_SCD2_SCD2_DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SCD2_DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  ${DB_BASE}.DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST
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
#  1.0  	 Kosin Y.              2022-02-02      Initial Version

########################################################################
***********************************************************************/

SELECT DROP_PARTITIONS('${DB_BASE}.DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE,'true');
SELECT PARTITION_TABLE('${DB_BASE}.DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST');

/* -------------------------------------------------------------
 --Insert/Update => DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	INSTALMENT_ID
	,SALE_ORDER_ID
	,INSTALMENT_CYCLE_NUMBER 
	,STATUS 
	,CLOSURE_DESCRIPTION
	,CHARGED_DATE 
	,CHARGED_AMOUNT 
	,SEND_CHARGED 
	,CHARGED_STATUS 
	,STATUS_DATE_TIME
	,FILE_NAME 
	,FILE_DATE
    ,RCRD_STRT_DT
)
SELECT  
	A.INSTALMENT_ID
	,A.SALE_ORDER_ID
	,A.INSTALMENT_CYCLE_NUMBER 
	,A.STATUS 
	,A.CLOSURE_DESCRIPTION
	,A.CHARGED_DATE 
	,A.CHARGED_AMOUNT 
	,A.SEND_CHARGED 
	,A.CHARGED_STATUS 
	,A.STATUS_DATE_TIME
	,A.FILE_NAME 
	,A.FILE_DATE
	,A.UPDATE_DATE_TIME as RCRD_STRT_DT
FROM ${DB_ODS}.DWO_LCBS_INSTALLMENT_PLAN_DETAIL_BAK_JOY AS A
LEFT JOIN ${DB_BASE}.DWR_INSTALLMENT_PLAN_DETAIL_STATUS_HIST AS B
	ON A.INSTALMENT_ID = B.INSTALMENT_ID
	AND A.INSTALMENT_CYCLE_NUMBER = B.INSTALMENT_CYCLE_NUMBER
WHERE A.FILE_DATE = '${DATE_DATE}'::DATE
AND A.STATUS_DATE_TIME IS NOT NULL
AND B.INSTALMENT_ID IS NULL
;
