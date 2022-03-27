/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_CUSTOMER_PARTY_ADDR_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CUSTOMER_PARTY_ADDR_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_CUSTOMER_PARTY_ADDR_HIST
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
#  1.0        Kanokwan R.        2020-09-21       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* --------------------------
   --- Process Main Bill
-----------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MAIN_BILL ON COMMIT PRESERVE ROWS AS 
SELECT CS_CUST.CUST_NUMB AS PARTY_ID
      ,CS_CUST.CUST_NUMB AS ACCT_ID 
      ,CS_CSAD.ADR1 AS ADDR_LINE1
      ,CS_CSAD.ADR2 AS ADDR_LINE2
      ,'-99' AS ADDR_LINE3
      ,CS_CSAD.ADDR_POST_CODE||'-'||CS_CSAD.PSCD_SEQN_NUMB AS AMPR_CD
      ,CS_PSCD.AMPR_DESC AS AMPR_NM
      ,CS_PSCD.PVNC_CODE AS PVNC_CD
      ,CS_PVNC.PVNC_DESC AS PVNC_NM
      ,CS_PSCD.POST_CODE AS PSTL_CD
      ,CS_CSAD.PSCD_SEQN_NUMB AS PSTL_CD_SQNC
      ,CS_CSAD.CNTY_CODE AS CNTRY_CD
      ,CS_CNTY.CNTY_DESC AS CNTRY_NM
      ,MAST_REGN.REGN_CODE AS REGN_CD --wait to table MAST_REGION AS REGN_CD
      ,MAST_REGN.REGN_DESC AS REGN_NM --wait to table MAST_REGION AS REGN_NM
      ,CS_CUST.PY_TELP_NUMB AS MBL_NMBR
      ,'Main' AS ACCT_CTGRY
      ,CASE WHEN CS_CSAD.ADDR_TYPE = '01' THEN 'Legal Address' ELSE '' END  AS ADDR_TYP
      ,CASE WHEN CUS_ADDR.ACCT_ID IS NULL THEN CS_CUST.CRTD_DTTM 
            ELSE CS_CSAD.LAST_CHNG_DTTM 
       END AS RCRD_STRT_DT
	  ,CS_CSAD.FILE_NAME AS FILE_NAME
	  ,CS_CSAD.FILE_DATE AS FILE_DATE
	   
FROM ${DB_ODS}.DWO_CCB_CS_CSAD CS_CSAD

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
ON CS_CUST.CUST_NUMB = CS_CSAD.CUST_NUMB

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_CS_PSCD  
            WHERE FILE_DATE = ( SELECT MAX(FILE_DATE) FROM DTPVTO.DIM_CCB_CS_PSCD )          
            ) AS CS_PSCD  
ON CS_CSAD.ADDR_POST_CODE = CS_PSCD.POST_CODE
AND CS_CSAD.PSCD_SEQN_NUMB = CS_PSCD.PSCD_SEQN_NUMB
AND CS_CSAD.CNTY_CODE = CS_PSCD.CNTY_CODE

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_CS_PVNC  
            WHERE FILE_DATE = ( SELECT MAX(FILE_DATE) FROM DTPVTO.DIM_CCB_CS_PVNC )          
            ) AS CS_PVNC
ON  CS_PSCD.CNTY_CODE = CS_PVNC.CNTY_CODE
AND CS_PSCD.PVNC_CODE = CS_PVNC.PVNC_CODE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_CNTY CS_CNTY
ON CS_CSAD.CNTY_CODE = CS_CNTY.CNTY_CODE
AND CS_CNTY.FILE_DATE = '${DATE_DATE}'::DATE 

LEFT JOIN ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST CUS_ADDR
ON CUS_ADDR.ACCT_ID = CS_CSAD.CUST_NUMB

LEFT JOIN ${DB_BASE}.DEF_MAP_REGN MAP_REGN
ON  CS_PSCD.PVNC_CODE = MAP_REGN.PVNC_CODE

LEFT JOIN ${DB_BASE}.DEF_MAST_REGN MAST_REGN
ON  MAP_REGN.REGN_CODE = MAST_REGN.REGN_CODE

--LEFT JOIN  MAST_REGION
--ON CS_PSCD.PVNC_CODE = MAST_REGION.PVNC_CODE

WHERE CS_CSAD.ADDR_TYPE = '01'
AND CS_CSAD.FILE_DATE = '${DATE_DATE}'::DATE ;

/* ----------------------------------
   --- Process Main
-------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_MAIN_BILL_T1 ON COMMIT PRESERVE ROWS AS 
SELECT MAIN_BILL.*

FROM TEMP_MAIN_BILL MAIN_BILL

LEFT JOIN ( SELECT * 
            FROM ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST
            WHERE ACCT_CTGRY = 'Main' AND RCRD_END_DT = '9999-12-31 23:59:59' ) AS PREV
ON  MAIN_BILL.ACCT_ID  = PREV.ACCT_ID
AND ( PREV.ADDR_LINE1||PREV.ADDR_LINE2 <> MAIN_BILL.ADDR_LINE1||MAIN_BILL.ADDR_LINE2 OR PREV.MBL_NMBR <> MAIN_BILL.MBL_NMBR ) ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CUSTOMER_PARTY_ADDR_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
PARTY_ID
,ACCT_ID 
,ADDR_LINE1
,ADDR_LINE2
,ADDR_LINE3
,AMPR_CD
,AMPR_NM
,PVNC_CD
,PVNC_NM
,PSTL_CD
,PSTL_CD_SQNC
,CNTRY_CD
,CNTRY_NM
,REGN_CD
,REGN_NM
,MBL_NMBR
,ACCT_CTGRY
,ADDR_TYP
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)
SELECT DISTINCT 
	PARTY_ID
      ,ACCT_ID 
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,PSTL_CD_SQNC
      ,CNTRY_CD
      ,CNTRY_NM
      ,REGN_CD
      ,REGN_NM
      ,MBL_NMBR
      ,ACCT_CTGRY
      ,ADDR_TYP
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
	  
FROM TEMP_MAIN_BILL_T1 ;
