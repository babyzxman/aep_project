/* #######################################################################
#  Script Name   :  Transform_OLAP_SCD2_SCD2_DWR_DEF_DIGITAL_PROD_ACTL_NET_REVN_HIST.sql
#  Project       :  DTAC - AEP
#  Area          :  SCD2
#  Process Name  :  SCD2_DWR_DEF_DIGITAL_PROD_ACTL_NET_REVN_HIST
#  Team          :  N/A
#  Developer     :  Watcharin KO.
#  SA            :  
#  Description   :
#  ---------------------------------------------------------------------
#  Purpose       :  N/A
#  Target Table  :  DTPVTB.DWR_DEF_DIGITAL_PROD_ACTL_NET_REVN_HIST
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin KO.    2022-09-05         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

/* -------------------------------------------------------------
--Insert/Update => DWR_BRM_SERVICE_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     YEAR
    ,L1_MWB_GROUP
    ,L2_DIGITAL_PRODUCTS_GROUP
    ,L3_DIGITAL_PRODUCTS_CATEGORY
    ,CUSTOMER_TYPE
    ,JAN
    ,FEB
    ,MAR
    ,APR
    ,MAY
    ,JUN
    ,JUL
    ,AUG
    ,SEP
    ,OCT
    ,NOV
    ,DEC

    ,FILE_NAME
    ,FILE_DATE
    ,RCRD_STRT_DT
)
SELECT
     YEAR
    ,L1_MWB_GROUP
    ,L2_DIGITAL_PRODUCTS_GROUP
    ,L3_DIGITAL_PRODUCTS_CATEGORY
    ,CUSTOMER_TYPE
    ,JAN
    ,FEB
    ,MAR
    ,APR
    ,MAY
    ,JUN
    ,JUL
    ,AUG
    ,SEP
    ,OCT
    ,NOV
    ,DEC

    ,FILE_NAME
    ,FILE_DATE
    ,'${DATE_DATE}'::DATE AS RCRD_STRT_DT
FROM ${DB_ODS}.DIM_DEF_DIGITAL_PRODUCT_ACTUAL_NET_REVENUE
WHERE FILE_DATE = DATE'${DATE_DATE}';

