/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_PARTNER_PROFILE_001.sql
  Developer  : Nut
  Create date: 9-JULY-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
     PROVIDERCODE     
    ,PROVIDERNAME
    ,EFFECTIVE_DTTM
    ,EXPIRED_DTTM
    ,CREATE_DTTM
    ,CREATEDBY
    ,LASTCHANGE_DTTM
    ,LASTCHANGEBY
    ,FILE_ID
    ,FILE_DATE
    ,EXECUTION_ID
)
select 
     PROVIDERCODE
    ,PROVIDERNAME
    ,EFFECTIVE_DTTM
    ,EXPIRED_DTTM
    ,CREATE_DTTM
    ,CREATEDBY
    ,LASTCHANGE_DTTM
    ,LASTCHANGEBY
    ,FILE_ID
    ,FILE_DATE
    ,${EXECUTION_ID} as EXECUTION_ID
-- FROM ${DB_ODS}.DIM_PRM_PARTNER_PROFILE
FROM DTPVTT.DIM_PRM_PARTNER_PROFILE
WHERE FILE_DATE = '${DATE_ID}'::date;

