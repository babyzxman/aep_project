/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_DIC_BANK_BRANCH_001.sql
  Developer  : Sasipin S. 
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_DIC_BANK_BRANCH 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_DIC_BANK_BRANCH 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	BRANCH_CODE
	,BANK_CODE
	,comp_cd
	,BRANCH_NAME
	,BRANCH_NAME_TH
	,STATUS
	,STATUS_TIME
	,BRANCH_NAME_CODE
	,REMARK
	,CREATE_TIME
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)
select
     BANK_CODE
    ,PARENT_BANK_CODE::INTEGER
    ,B.comp_cd
    ,BANK_NAME
    ,RS.NAME_RESOURCE
    ,STATUS
    ,STATUS_TIME
    ,BANK_NAME_CODE
    ,REMARK
    ,CREATE_TIME
    ,b.FILE_NAME
    ,b.FILE_DATE
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_AR_DIC_BANK_INFO AS B
LEFT JOIN ${DB_ODS}.DIM_CBS_AR_TS_I18N_RESOURCE AS RS
  ON  B.BANK_CODE =RS.RESOURCEKEY
and B.comp_cd = RS.comp_cd
  AND RS.TABLENAME = 'DIC_BANK_INFO'
  AND RS.NAME_LANG = '4'
AND RS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE
WHERE B.FILE_DATE = '${NEXT_DATE_ID}'::date
  AND B.PARENT_BANK_CODE IS NOT NULL;

