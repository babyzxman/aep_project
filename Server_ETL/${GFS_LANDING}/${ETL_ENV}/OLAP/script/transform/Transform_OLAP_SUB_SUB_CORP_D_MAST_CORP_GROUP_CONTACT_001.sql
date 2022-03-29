/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_CORP_D_MAST_CORP_GROUP_CONTACT_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.CORP_D_MAST_CORP_GROUP_CONTACT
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
#  1.0  	 Krailas s.            22-10-2020    Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > CORP_D_MAST_CORP_GROUP_CONTACT
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
PARTY_ID
,CORP_GRP_PARTY_ID
,CORP_GRP_CD
,ORG_NM
,CORP_CNTACT_PREFX
,CORP_CNTACT_FM
,CORP_CNTACT_LM
,CORP_POSITION   
,ADDR_LN_1
,ADDR_LN_2
,ADDR_LN_3
,CORP_ADDR
,CORP_CNTRY_CD
,CORP_CNTRY_NAME
,CORP_POST_CD
,CORP_PROVNC_CD
,CORP_PROVNC_NAME
,CORP_AMPHUR_CD 
,CORP_AMPHUR_NAME
,CORP_TUMBOL_CD 
,CORP_TUMBOL_NAME 
,CORP_OFFC_NO 
,CORP_MOBILE_NO 
,CORP_EMAIL_ADDR
,BUSINESS_DATE
)
SELECT CORP_GROUP.CORP_GRP_CD||'_'||CORP_CNTC.LINE_NUMB  	AS PARTY_ID
      ,CORP_GROUP.CORP_GRP_CD      AS CORP_GRP_PARTY_ID
      ,CORP_GROUP.CORP_GRP_CD||'_'||CORP_CNTC.LINE_NUMB  AS CORP_GRP_CD
      ,CORP_GROUP.ORG_NM AS ORG_NM
      ,CORP_CNTC.TITL AS CORP_CNTACT_PREFX
      ,CORP_CNTC.FRST_NAME  AS CORP_CNTACT_FM
      ,CORP_CNTC.LAST_NAME AS CORP_CNTACT_LM
      ,PSTN.PSTN_DESC AS CORP_POSITION   
      ,COALESCE(CORP_CNTC.ADR1,'') AS ADDR_LN_1
      ,COALESCE(CORP_CNTC.ADR2,'') AS ADDR_LN_2
      ,NULL AS  ADDR_LN_3
      ,COALESCE(CORP_CNTC.ADR1,'')||' '||COALESCE(CORP_CNTC.ADR2,'')   AS CORP_ADDR
      ,CORP_CNTC.CNTY_CODE AS CORP_CNTRY_CD
      ,CS_CNTY.CNTY_DESC    AS CORP_CNTRY_NAME
      ,CORP_CNTC.POST_CODE  AS CORP_POST_CD
      ,CORP_CNTC.PVNC_CODE  AS CORP_PROVNC_CD
      ,CS_PVNC.PVNC_DESC  AS CORP_PROVNC_NAME
      ,NULL  AS CORP_AMPHUR_CD 
      ,NULL AS CORP_AMPHUR_NAME
      ,NULL AS CORP_TUMBOL_CD 
      ,NULL AS CORP_TUMBOL_NAME 
      ,CORP_CNTC.OFFC_TELP_NUMB AS CORP_OFFC_NO 
      ,CORP_CNTC.MOBL_TELP_NUMB AS CORP_MOBILE_NO 
      ,CORP_CNTC.EMAL_ADDR AS CORP_EMAIL_ADDR
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  
FROM  ${DB_ODS}.DIM_CCB_CS_CORP_CNTC  CORP_CNTC  
LEFT JOIN ${DB_COMMON}.CORP_D_MAST_CORP_GROUP  CORP_GROUP
ON   CORP_GROUP.CORP_GRP_CD = CORP_CNTC.GRUP_CODE
-- AND  CORP_GROUP.BUSINESS_DATE   = CORP_CNTC.FILE_DATE
-- AND  CORP_GROUP.BUSINESS_DATE  = '${DATE_DATE}'::DATE

LEFT JOIN ( SELECT *
	    FROM   ${DB_ODS}.DIM_CCB_CS_CORP_PSTN  
	    WHERE  FILE_DATE = (SELECT MAX(FILE_DATE) FROM   ${DB_ODS}.DIM_CCB_CS_CORP_PSTN ) 
          )PSTN
ON CORP_CNTC.PSTN_CODE = PSTN.PSTN_CODE

LEFT JOIN  ( SELECT * ,PVNC_CODE::INT AS PVNC_CD
             FROM  ${DB_ODS}.DIM_CCB_CS_PVNC  
             WHERE  FILE_DATE = ( SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_CS_PVNC )          
            ) AS CS_PVNC
ON  CORP_CNTC.CNTY_CODE = CS_PVNC.CNTY_CODE 
AND CORP_CNTC.PVNC_CODE = CS_PVNC.PVNC_CD

LEFT JOIN  ( SELECT * ,CNTY_CODE::INT AS CNTY_CD
             FROM  ${DB_ODS}.DIM_CCB_CS_CNTY
             WHERE  FILE_DATE = ( SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_CS_CNTY )          
            ) AS CS_CNTY
ON  CORP_CNTC.CNTY_CODE = CS_CNTY.CNTY_CODE 
WHERE CORP_CNTC.FILE_DATE = '${DATE_DATE}'::DATE;