/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_WORK_ORDER_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_FCT_WORK_ORDER_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.SL_FCT_WORK_ORDER
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    17-03-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ORDER;

--- DDL CREATE TABLE: EDMTMP.SL_FCT_WORK_ORDER
CREATE TABLE EDMTMP.SL_FCT_WORK_ORDER LIKE EDMACS.SL_FCT_WORK_ORDER INCLUDING PROJECTIONS;

--1.insert TABLE EDMTMP.SL_FCT_WORK_ORDER as select from EDWOACS.TRU_FCT_WORK_ORDER
INSERT INTO EDMTMP.SL_FCT_WORK_ORDER (
    SUI_ORDER_ID
    ,REF_VCARE_ORDR_ID
    ,PHY_NBR
    ,ASSET_NBR
    ,ORD_TM_KEY_DAY
    ,INTRACN_DT
    ,INTRACN_DT_CMPLET
    ,APNMNT_DT
    ,INTRACN_STAT
    ,BSNS_INTRACN_TYP
    ,WRK_ORDR_TYP
    ,CUST_GRAD
    ,CUST_ID
    ,PHONE_NBR
    ,CNTCT_NBR_1
    ,CNTCT_NBR_2
    ,OTH_CNTCT_NBR
    ,ADDR_ID
    ,SCAB_CODE
    ,ENTRY_FEE
    ,LATITUDE
    ,LONGITUDE
    ,BLDG_ID
    ,BLDG_NBR
    ,BLDG_NM
    ,BLDG_NM_TH
    ,WAIVE_AMT
    ,ORDR_LOAD_TYP
    ,SRVC_TYP
    ,INTRACN_ITEM_EFF_DT
    ,INTRACN_ITEM_END_DT
    ,INTRACN_ITEM_STAT
    ,ODS_ITEM_STAT
    ,INTRACN_ITEM_RSLT_CD
    ,TECHNCN_CD
    ,TECHNCN_NM
    ,TEAM_ID
    ,TEAM_NAME
    ,DEPO_ID
    ,DEPO_NM
    ,RSN
    ,AREA_ID
    ,ADDR_DSCR
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    SUI_ORDER_ID
    ,REF_VCARE_ORDR_ID
    ,PHY_NBR
    ,ASSET_NBR
    ,ORD_TM_KEY_DAY
    ,INTRACN_DT
    ,INTRACN_DT_CMPLET
    ,APNMNT_DT
    ,INTRACN_STAT
    ,BSNS_INTRACN_TYP
    ,WRK_ORDR_TYP
    ,CUST_GRAD
    ,CUST_ID
    ,PHONE_NBR
    ,CNTCT_NBR_1
    ,CNTCT_NBR_2
    ,OTH_CNTCT_NBR
    ,ADDR_ID
    ,SCAB_CODE
    ,ENTRY_FEE
    ,LATITUDE
    ,LONGITUDE
    ,BLDG_ID
    ,BLDG_NBR
    ,BLDG_NM
    ,BLDG_NM_TH
    ,WAIVE_AMT
    ,ORDR_LOAD_TYP
    ,SRVC_TYP
    ,INTRACN_ITEM_EFF_DT
    ,INTRACN_ITEM_END_DT
    ,INTRACN_ITEM_STAT
    ,ODS_ITEM_STAT
    ,INTRACN_ITEM_RSLT_CD
    ,TECHNCN_CD
    ,TECHNCN_NM
    ,TEAM_ID
    ,TEAM_NAME
    ,DEPO_ID
    ,DEPO_NM
    ,RSN
    ,AREA_ID
    ,ADDR_DSCR
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_WORK_ORDER;

----2. swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_FCT_WORK_ORDER'
,CAST(TO_CHAR(ADD_MONTHS(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), -2), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_WORK_ORDER'
);

--3.Drop EDMTMP.table_name
DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ORDER;

--4.truncate EDMOACS.table_name
--TRUNCATE TABLE EDWOACS.TRU_FCT_WORK_ORDER;