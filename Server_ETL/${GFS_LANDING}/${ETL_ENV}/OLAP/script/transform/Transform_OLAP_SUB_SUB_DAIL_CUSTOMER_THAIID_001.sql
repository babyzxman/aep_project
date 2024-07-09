/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_DAIL_CUSTOMER_THAIID_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTDVTA.DAIL_CUSTOMER_THAIID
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
#  1.0		Apipa K.	           28-03-2023	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert => DTDVTA.DAIL_CUSTOMER_THAIID
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} ( 
 DAY_ID,
 PARTY_ID,
 CUST_IDFCN_TYPE_NM,
 CUST_IDFCN_NUM,
 HASH_IDNT_NBR,
 BUSINESS_DATE
)
SELECT 
 SNP_CUS.DAY_ID             AS DAY_ID
,SNP_CUS.PARTY_ID::INT      AS PARTY_ID
,SNP_CUS.CUST_IDFCN_TYPE_NM AS CUST_IDFCN_TYPE_NM
,SNP_CUS.CUST_IDFCN_NUM     AS CUST_IDFCN_NUM 
,sha256(concat(concat('240079#DataMonetiz@tion' 
                    ,VoltageSecureAccess(LOWER(CUST_IDFCN_NUM) USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )
                    )
        ,bash64encode(VoltageSecureAccess(LOWER(CUST_IDFCN_NUM) USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )))) AS HASH_IDNT_NBR
,'${DATE_DATE}'::DATE       AS BUSINESS_DATE
FROM ${DB_AGG}.SNP_CUSTOMER SNP_CUS
WHERE SNP_CUS.DAY_ID = '${DATE_DATE}'::DATE ;