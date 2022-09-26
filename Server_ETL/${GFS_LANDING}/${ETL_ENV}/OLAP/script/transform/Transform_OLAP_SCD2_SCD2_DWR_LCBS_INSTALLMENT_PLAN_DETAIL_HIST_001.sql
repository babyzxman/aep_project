/***********************************************************************
#######################################################################
#  Script          : Transform_OLAP_SCD2_SCD2_DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SCD2_DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  ${DB_BASE}.DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST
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

--SELECT DROP_PARTITIONS('${DB_BASE}.DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE,'true');
--SELECT PARTITION_TABLE('${DB_BASE}.DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST');

/* -------------------------------------------------------------
 --Insert/Update => DWR_LCBS_INSTALLMENT_PLAN_DETAIL_HIST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	INSTALMENT_ID
	,ACCOUNT_CODE
	,SUBSCRIBER_NUMBER
	,SALE_ORDER_ID
	,INSTALMENT_CURRENT_CYCLE
	,INSTALMENT_TOTAL_CYCLE
	,INSTALMENT_ITEM
	,INSTALMENT_ITEM_DESC
	,ITEM_PRICE
	,INSTALMENT_START_DATE
	,INSTALMENT_END_DATE
	,STATUS
	,LATEST_INSTALMENT_DATE
	,NEXT_INSTALMENT_DATE
	,CREATE_DATE_TIME
	,UPDATE_DATE_TIME
	,EXPIRE_DATE
	,CLOSURE_DESCRIPTION
	,INSTALMENT_CYCLE_NUMBER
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
	,A.ACCOUNT_CODE
	,A.SUBSCRIBER_NUMBER
	,A.SALE_ORDER_ID
	,A.INSTALMENT_CURRENT_CYCLE
	,A.INSTALMENT_TOTAL_CYCLE
	,A.INSTALMENT_ITEM
	,A.INSTALMENT_ITEM_DESC
	,A.ITEM_PRICE
	,A.INSTALMENT_START_DATE
	,A.INSTALMENT_END_DATE
	,A.STATUS
	,A.LATEST_INSTALMENT_DATE
	,A.NEXT_INSTALMENT_DATE
	,A.CREATE_DATE_TIME
	,A.UPDATE_DATE_TIME
	,A.EXPIRE_DATE
	,A.CLOSURE_DESCRIPTION
	,A.INSTALMENT_CYCLE_NUMBER
	,A.CHARGED_DATE
	,A.CHARGED_AMOUNT
	,A.SEND_CHARGED
	,A.CHARGED_STATUS
	,A.STATUS_DATE_TIME
	,A.FILE_NAME 
	,A.FILE_DATE
	,A.UPDATE_DATE_TIME as RCRD_STRT_DT
FROM ${DB_ODS}.DWO_LCBS_INSTALLMENT_PLAN_DETAIL AS A
WHERE A.FILE_DATE = '${DATE_DATE}'::DATE
AND A.STATUS_DATE_TIME IS NOT NULL 
;
