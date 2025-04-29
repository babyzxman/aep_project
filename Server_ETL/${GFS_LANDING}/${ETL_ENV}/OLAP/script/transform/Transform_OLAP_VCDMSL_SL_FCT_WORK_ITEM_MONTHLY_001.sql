/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_WORK_ITEM_MONTHLY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_FCT_WORK_ITEM_MONTHLY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_FCT_WORK_ITEM
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-18         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ITEM
DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ITEM;

--2.CREATE TABLE EDMTMP.SL_FCT_WORK_ITEM
CREATE TABLE EDMTMP.SL_FCT_WORK_ITEM LIKE EDMACS.SL_FCT_WORK_ITEM INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_FCT_WORK_ITEM as select from EDWOACS.TRU_FCT_WORK_ITEM
INSERT INTO EDMTMP.SL_FCT_WORK_ITEM (
    PRNT_BSNS_INTRACN_ID
    ,BSNS_INTRACN_DTL_ID
    ,BSNS_INTRACN_ITEM_ID
    ,ITEM_DTL_TYP
    ,ASSET_NBR
    ,ATTR_NM
    ,ATTR_DSCR
    ,ADDR_ID
    ,INTRACN_DT
    ,DROP_WIRE_S
    ,DROP_WIRE_E
    ,BLACK_DROP_WIRE_TYPE
    ,DROP_WIRE_TYPE
    ,DISPATCH_RULE_TYPE
    ,INSTALL_TYPE_TH_VALUE
    ,DROP_WIRE_TYPE_HSI_FTTH_GPON
    ,PORT_NM
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    PRNT_BSNS_INTRACN_ID
    ,BSNS_INTRACN_DTL_ID
    ,BSNS_INTRACN_ITEM_ID
    ,ITEM_DTL_TYP
    ,ASSET_NBR
    ,ATTR_NM
    ,ATTR_DSCR
    ,ADDR_ID
    ,INTRACN_DT
    ,DROP_WIRE_S
    ,DROP_WIRE_E
    ,BLACK_DROP_WIRE_TYPE
    ,DROP_WIRE_TYPE
    ,DISPATCH_RULE_TYPE
    ,INSTALL_TYPE_TH_VALUE
    ,DROP_WIRE_TYPE_HSI_FTTH_GPON
    ,PORT_NM
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_WORK_ITEM;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_FCT_WORK_ITEM'
,CAST(TO_CHAR(ADD_MONTHS(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), -2), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_WORK_ITEM'
);

--5.DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ITEM
DROP TABLE IF EXISTS EDMTMP.SL_FCT_WORK_ITEM;

--6.truncate EDWOACS.TRU_FCT_WORK_ITEM
--TRUNCATE TABLE EDWOACS.TRU_FCT_WORK_ITEM;
