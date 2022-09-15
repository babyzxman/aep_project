/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DRS_SALES_HRCY_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DRS_SALES_HRCY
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
#  1.0	     Krailas S.	           29-09-2020	   Initial Version
#  2.0       Sunisa N.             05-12-2021      Change load type from UPDATE_INSERT TO HISTORY_INSERT TO MAST_DRS_SALES_HRCY_HIST  
#  3.0       Anon Y.               15-09-2022      Modify process DMS_MAST_DRS_SALES_HRCY : Add column PRTNR_NM,ZBH_NM,CBH_NM,ASM_SSV_NM,RS_NM  
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTA.MAST_DRS_SALES_HRCY
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
       DMS_DTR_PRTNR_ID
      ,DMS_DTR_CD
      ,DMS_RTR_PRTNR_ID
      ,DMS_RTR_CD
      ,PRTNR_NM
      ,HOL_RTR_PRTNR_ID
      ,HOL_RTR_CD
      ,REGION_CD
      ,REGION_NM
      ,ZONE_CD
      ,ZONE_NM
      ,TERRITORY_NM
      ,CLSTR_CD
      ,CLSTR_NM
      ,ZBH_CD
      ,ZBH_NM
      ,CBH_CD
      ,CBH_NM
      ,ASM_SSV_CD
      ,ASM_SSV_NM
      ,ASM_SSV_SALES_TYPE
      ,RS_CD
      ,RS_NM
      ,SVH_CD
      ,SVH_NM
      ,DTC_CD
      ,DTC_NM
      ,SALES_ROLE
      ,SALES_TYPE
      ,ACCT_TYPE_CD
      ,BUSINESS_DATE
      ,RCRD_STRT_DT
)
SELECT SALE_HRCY.DTR_ID AS DMS_DTR_PRTNR_ID
      ,SALE_HRCY.DTR_CODE AS DMS_DTR_CD
      ,SALE_HRCY.RTR_ID AS DMS_RTR_PRTNR_ID
      ,SALE_HRCY.RTR_CODE AS DMS_RTR_CD
      ,SALE_HRCY.RTR_NAME AS PRTNR_NM
      ,SALE_HRCY.DEALER_CODE AS HOL_RTR_PRTNR_ID
      ,SALE_HRCY.DEALER_CODE AS HOL_RTR_CD
      ,SALE_HRCY.REGION_CODE AS REGION_CD
      ,SALE_HRCY.REGION_NAME AS REGION_NM
      ,SALE_HRCY.ZONE_CODE AS ZONE_CD
      ,SALE_HRCY.ZONE_NAME AS ZONE_NM
      ,SALE_HRCY.TERRITORY_NAME AS TERRITORY_NM
      ,SALE_HRCY.CLSTR_CODE AS CLSTR_CD
      ,SALE_HRCY.CLSTR_NAME AS CLSTR_NM
      ,SALE_HRCY.ZBH_CODE AS ZBH_CD
      ,SALE_HRCY.ZBH_NAME AS ZBH_NM
      ,SALE_HRCY.CBH_CODE AS CBH_CD
      ,SALE_HRCY.CBH_NAME AS CBH_NM
      ,SALE_HRCY.ASM_SSV_CODE AS ASM_SSV_CD
      ,SALE_HRCY.ASM_SSV_NAME AS ASM_SSV_NM
      ,SALE_HRCY.ASM_SALES_TYPE AS ASM_SSV_SALES_TYPE
      ,SALE_HRCY.RS_CODE AS RS_CD
      ,SALE_HRCY.RS_NAME AS RS_NM
      ,SALE_HRCY.SVH_CODE AS SVH_CD
      ,SALE_HRCY.SVH_NAME AS SVH_NM
      ,SALE_HRCY.DTC_CODE AS DTC_CD
      ,SALE_HRCY.DTC_NAME AS DTC_NM
      ,SALE_HRCY.SALES_ROLE AS SALES_ROLE
      ,SALE_HRCY.SALES_TYPE AS SALES_TYPE
      ,CASE WHEN SALE_HRCY.SALES_ROLE IN ('AMG','BC') then 1 else 0 END AS ACCT_TYPE_CD
      ,CASE WHEN TGT.DMS_RTR_CD IS NULL THEN '${DATE_DATE}'::DATE ELSE TGT.BUSINESS_DATE END AS BUSINESS_DATE
      ,CASE WHEN TGT.DMS_RTR_CD IS NULL THEN '${DATE_DATE} 00:00:00' ELSE TGT.RCRD_STRT_DT END AS RCRD_STRT_DT
FROM ${DB_COMMON}.DRS_D_SALE_HRCY SALE_HRCY
LEFT JOIN ${DB_AGG}.MAST_DRS_SALES_HRCY_HIST TGT
ON   SALE_HRCY.RTR_CODE = TGT.DMS_RTR_CD
AND  COALESCE(SALE_HRCY.DTR_CODE,'-')     = COALESCE(TGT.DMS_DTR_CD,'-')
AND  COALESCE(SALE_HRCY.DEALER_CODE,'-')  = COALESCE(TGT.HOL_RTR_CD,'-')
AND  COALESCE(SALE_HRCY.REGION_CODE,'-')  = COALESCE(TGT.REGION_CD,'-')
AND  COALESCE(SALE_HRCY.ZONE_CODE,'-')    = COALESCE(TGT.ZONE_CD,'-')
AND  COALESCE(SALE_HRCY.CLSTR_CODE,'-')   = COALESCE(TGT.CLSTR_CD,'-')
AND  COALESCE(SALE_HRCY.ZBH_CODE,'-')     = COALESCE(TGT.ZBH_CD,'-')
AND  COALESCE(SALE_HRCY.CBH_CODE,'-')     = COALESCE(TGT.CBH_CD,'-')
AND  COALESCE(SALE_HRCY.ASM_SSV_CODE,'-') = COALESCE(TGT.ASM_SSV_CD,'-')
AND  COALESCE(SALE_HRCY.RS_CODE,'-')      = COALESCE(TGT.RS_CD,'-')
AND  COALESCE(SALE_HRCY.SVH_CODE,'-')     = COALESCE(TGT.SVH_CD,'-')
AND  COALESCE(SALE_HRCY.DTC_CODE,'-')     = COALESCE(TGT.DTC_CD,'-')
AND  COALESCE(SALE_HRCY.SALES_ROLE,'-')   = COALESCE(TGT.SALES_ROLE,'-')
AND  COALESCE(SALE_HRCY.RS_NM,'-')     = COALESCE(TGT.RS_NM,'-')
AND  COALESCE(SALE_HRCY.PRTNR_NM,'-')   = COALESCE(TGT.PRTNR_NM,'-')
AND  COALESCE(SALE_HRCY.ZBH_NM,'-')   = COALESCE(TGT.ZBH_NM,'-')
AND  COALESCE(SALE_HRCY.CBH_NM,'-')   = COALESCE(TGT.CBH_NM,'-')
AND  COALESCE(SALE_HRCY.ASM_SSV_NM,'-')   = COALESCE(TGT.ASM_SSV_NM,'-')
AND  TGT.RCRD_END_DT = '9999-12-31 23:59:59'
;
