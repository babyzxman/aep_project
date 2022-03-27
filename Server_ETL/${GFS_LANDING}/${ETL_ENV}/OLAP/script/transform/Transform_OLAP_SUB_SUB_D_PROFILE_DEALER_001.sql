/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_D_PROFILE_DEALER_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.SUB_D_PROFILE_DEALER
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
#  1.0		Krailas S.	           04-08-2020	   Initial Version
#
########################################################################
***********************************************************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT DTL.DEAL_NUMB AS DEAL_ID
    	,DTL.DEAL_NUMB AS DEAL_CD
    	,DTL.DEAL_MAST AS DEAL_MAST
    	,DTL.PRET_DEAL_NUMB AS DEAL_PARENT_CD  
    	,DEAL.DEAL_NAME AS  DEAL_NM  
--        ,${DB_BASE}.secureaccess('Unicode',DEAL.DEAL_NAME) AS DEAL_NM
    	,DTL.DEAL_TYPE  AS DEALER_TYPE_CD
    	,TYP.LONG_DESC   AS DEALER_TYPE_DESC
    	,DTL.BRNC_CODE   AS DEAL_BRCH_CD
    	,BRNC.LONG_DESC AS DEAL_BRCH_DESC
    	,DEAL.ADDR_1  AS ADDR_LN_1_TXT
    	,DEAL.ADDR_2  AS ADDR_LN_2_TXT 
--        ,${DB_BASE}.secureaccess('Unicode',DEAL.ADDR_1) AS ADDR_LN_1_TXT
--       ,${DB_BASE}.secureaccess('Unicode',DEAL.ADDR_2) AS ADDR_LN_2_TXT   
    	,PSCD.AMPR_DESC AS AMPHUR_NM
    	,PSCD.PVNC_CODE AS PRVNC_CD
    	,PVNC.PVNC_DESC AS PROVNC_NM
    	,DEAL.POST_CODE AS PSTL_CD
    	,DEAL.CNTY_CODE AS CNTRY_CD
	,CNTY.CNTY_DESC AS CNTRY_NM
    	,REGN.REGN_DESC AS REGION_NM
    	,DEAL.TAX_ID AS DELR_TAX_ID
	,DTL.BLPD_CODE	AS  BLPD_CODE
	,PRDT.LONG_DESC AS BLPD_DESC
	,DTL.PRNT_CONX	AS  PRNT_CONX
	,DTL.PRNT_DPST	AS  PRNT_DPST
	,DTL.AE_CODE AS AE_CODE
	,DTL.EFFC_DATE	AS  EFFC_DATE
	,DTL.EXPR_DATE	AS  EXPR_DATE
	,DTL.REMK	AS  REMK
	,DTL.BLPD_CODE AS SECR_BLPD_CODE
	,DTL.DEAL_NUMB AS SECR_DEAL_NUMB
	,DTL.BRNC_CODE AS SECR_BRNC_CODE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_ODS}.DIM_CCB_RD_DEAL_DETL  DTL

INNER JOIN ${DB_ODS}.DIM_CCB_RD_DEAL  DEAL
ON DTL.DEAL_MAST = DEAL.DEAL_MAST
AND DTL.FILE_DATE = DEAL.FILE_DATE

INNER JOIN ${DB_ODS}.DIM_CCB_RD_DEAL_TYPE TYP
ON DTL.DEAL_TYPE = TYP.DEAL_TYPE
AND DTL.FILE_DATE = TYP.FILE_DATE

INNER JOIN ${DB_ODS}.DIM_CCB_RD_TAC_BRNC AS BRNC
ON DTL.BRNC_CODE = BRNC.BRNC_CODE
AND DTL.FILE_DATE = BRNC.FILE_DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_PSCD AS PSCD
ON DEAL.POST_CODE= PSCD.POST_CODE
AND DEAL.PSCD_SEQN_NUMB = PSCD.PSCD_SEQN_NUMB
AND DEAL.CNTY_CODE = PSCD.CNTY_CODE
AND DEAL.FILE_DATE = PSCD.FILE_DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_PVNC  AS PVNC
ON  PSCD.CNTY_CODE = PVNC.CNTY_CODE
AND PSCD.PVNC_CODE = PVNC.PVNC_CODE
AND PSCD.FILE_DATE = PVNC.FILE_DATE

LEFT JOIN ${DB_BASE}.DEF_MAP_REGN  MAPP
ON CAST(PVNC.PVNC_CODE AS INTEGER)= MAPP.PVNC_CODE

LEFT JOIN ${DB_BASE}.DEF_MAST_REGN REGN
ON MAPP.REGN_CODE = REGN.REGN_CODE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_CNTY CNTY
ON DEAL.CNTY_CODE = CNTY.CNTY_CODE
AND DEAL.FILE_DATE = CNTY.FILE_DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_RD_BILL_PRDT PRDT
ON DTL.BLPD_CODE = PRDT.BLPD_CODE
AND DTL.FILE_DATE = PRDT.FILE_DATE

WHERE DTL.FILE_DATE = '${DATE_DATE}'::DATE );

/* -------------------------------------------------------------
 --Clear memory
----------------------------------------------------------------*/
--SELECT RELEASE_JVM_MEMORY();