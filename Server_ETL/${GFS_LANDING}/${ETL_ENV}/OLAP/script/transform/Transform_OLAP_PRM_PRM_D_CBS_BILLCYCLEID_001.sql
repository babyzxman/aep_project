/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_CBS_BILLCYCLEID_001.sql
  Developer  : Nut
  Create date: 17-JUL-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
select 
 BILL_CYCLE_MONTH
,BILL_CYCLE_TYPE
,BILL_CYCLE_ID
,OPEN_DATE
,END_DT
,NEXT_BILL_CYCLE_ID
,DUE_DATE	       
,EFFECTIVE	       
,BILL_RUN_DATE	   
,STATUS	           
,COMP_CD	       
,FILE_ID	       
,FILE_DATE	       
,${EXECUTION_ID} AS EXECUTION_ID	   
FROM ${DB_ODS}.DIM_CBS_BILLCYCLEID
WHERE FILE_DATE = '${DATE_ID}'::date;
