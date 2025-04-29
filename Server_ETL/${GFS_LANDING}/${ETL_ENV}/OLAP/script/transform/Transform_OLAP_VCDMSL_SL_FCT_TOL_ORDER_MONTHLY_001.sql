/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_TOL_ORDER_MONTHLY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_FCT_TOL_ORDER_MONTHLY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_FCT_TOL_ORDER
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-21         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_FCT_TOL_ORDER
DROP TABLE IF EXISTS EDMTMP.SL_FCT_TOL_ORDER;

--2.CREATE TABLE EDMTMP.SL_FCT_TOL_ORDER
CREATE TABLE EDMTMP.SL_FCT_TOL_ORDER LIKE EDMACS.SL_FCT_TOL_ORDER INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_FCT_TOL_ORDER as select from EDWOACS.TRU_FCT_TOL_ORDER
INSERT INTO EDMTMP.SL_FCT_TOL_ORDER (
    PRD_CATG
    ,PRD_TYP
    ,ORD_TM_KEY_DAY
    ,REGIS_TM_KEY_DAY
    ,CONT_TM_KEY_DAY
    ,DIST_TM_KEY_DAY
    ,ASSET_NUM
    ,ACCID
    ,SUI_ORDER_ID
    ,ADDR_ID
    ,DISCONNECT_TYP
    ,ORD_TYP
    ,ORD_STAT
    ,PROPOSITION_CODE
    ,SERVICE_CODE
    ,PROMOTION_CODE
    ,PARTNER_CODE
    ,SALE_REPRESENT
    ,BUILDING_ID
    ,BUILDING_NBR
    ,WAIVE_RSN_CD
    ,WAIVE_RSN_DESC
    ,REF_WAIVE_RSN
    ,HAPPY_BLOCK
    ,SCAB_CD
    ,DISC_CD
    ,SL_CMPGN_NM
    ,SL_CMPGN_DSCR
    ,SL_SPPRTR
    ,CAMPAIGN_NO
    ,PROJECT_NAME
    ,PREPAID_ARPU
    ,LEAD_TYP
    ,LEAD_CATG
    ,LEAD_CMPG
    ,FC_RCGNTN_CUST_CPTR_SRC
    ,FC_RCGNTN_CUST_CERT_SRC
    ,ACCT_TYP
    ,ACCT_SUB_TYP
    ,ACCT_CUST_CD
    ,ENTRY_FEE
    ,CLM_TRAN_ID
    ,CLM_CMPGN_CD
    ,DISC_CD_CCBS
    ,SHOP_CD
    ,SRC
    ,REMARK
    ,REMARK_DT
    ,RANK_STATUS
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    PRD_CATG
    ,PRD_TYP
    ,ORD_TM_KEY_DAY
    ,REGIS_TM_KEY_DAY
    ,CONT_TM_KEY_DAY
    ,DIST_TM_KEY_DAY
    ,ASSET_NUM
    ,ACCID
    ,SUI_ORDER_ID
    ,ADDR_ID
    ,DISCONNECT_TYP
    ,ORD_TYP
    ,ORD_STAT
    ,PROPOSITION_CODE
    ,SERVICE_CODE
    ,PROMOTION_CODE
    ,PARTNER_CODE
    ,SALE_REPRESENT
    ,BUILDING_ID
    ,BUILDING_NBR
    ,WAIVE_RSN_CD
    ,WAIVE_RSN_DESC
    ,REF_WAIVE_RSN
    ,HAPPY_BLOCK
    ,SCAB_CD
    ,DISC_CD
    ,SL_CMPGN_NM
    ,SL_CMPGN_DSCR
    ,SL_SPPRTR
    ,CAMPAIGN_NO
    ,PROJECT_NAME
    ,PREPAID_ARPU
    ,LEAD_TYP
    ,LEAD_CATG
    ,LEAD_CMPG
    ,FC_RCGNTN_CUST_CPTR_SRC
    ,FC_RCGNTN_CUST_CERT_SRC
    ,ACCT_TYP
    ,ACCT_SUB_TYP
    ,ACCT_CUST_CD
    ,ENTRY_FEE
    ,CLM_TRAN_ID
    ,CLM_CMPGN_CD
    ,DISC_CD_CCBS
    ,SHOP_CD
    ,SRC
    ,REMARK
    ,REMARK_DT
    ,RANK_STATUS
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_TOL_ORDER;


--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_FCT_TOL_ORDER'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMM01') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_TOL_ORDER'
);


--5.DROP TABLE IF EXISTS EDMTMP.SL_FCT_TOL_ORDER
DROP TABLE IF EXISTS EDMTMP.SL_FCT_TOL_ORDER;

--6.truncate EDWOACS.TRU_FCT_TOL_ORDER
--TRUNCATE TABLE EDWOACS.TRU_FCT_TOL_ORDER;
