/*#######################################################################
#  Script          :  Transform_OLAP_SUB_DIM_HYBK_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DIM_HYBK_PROF.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan C.
#  Description     :  Daily Summary
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_HYBK_PROF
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
#  1.0        Kanokwan R.        25-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_DIM_HYBK_PROF
----------------------------------------------------------------*/

DROP TABLE if EXISTS TEMP_DIM_HYBK_PROF_01;
CREATE LOCAL TEMPORARY TABLE TEMP_DIM_HYBK_PROF_01 ON COMMIT PRESERVE ROWS AS 
SELECT CS_PMPT.CUST_NUMB   AS CUST_NUMB 
      ,CS_PMPT.SBSCRPN_ID  AS SBSCRPN_ID
      ,CS_PMPT.SUBR_NUMB   AS MSISDN
      ,CS_PMPT.CRTD_DTTM   AS CRTD_DTTM
      ,CS_PMPT.STRT_DTTM ::DATE AS REGS_DATE
      ,COALESCE(CS_PMPT.END_DTTM,CAST('9999-12-31' AS DATE)) AS EXPR_DATE
      ,USER_CHNL           AS CHNL_ID
      ,CASE WHEN CS_PMPT.CRTD_BY IN ('ESERVICE' , 'IVR1020' , 'USSD280' , 'IVR1678' , 'IVROB1020') THEN CS_PMPT.CRTD_BY 
	   ELSE 'CCB' END  AS CHNL_NM
      ,CS_SUB.EMAL_ADDR    AS EMAIL_ADDR
      ,ROW_NUMBER() OVER(PARTITION BY CS_PMPT.SBSCRPN_ID ORDER BY CS_PMPT.END_DTTM DESC) AS R_NUM

      
FROM  ${DB_BASE}.DWR_CCB_CS_PMPT_RWRD CS_PMPT
JOIN  ${DB_BASE}.DWR_CCB_CS_SUBR_PCN CS_SUB
ON    CS_SUB.SBSCRPN_ID = CS_PMPT.SBSCRPN_ID 
-- AND   CS_SUB.LAST_CHNG_DTTM >= '2009-12-03'

LEFT JOIN ${DB_BASE}.DWR_CCB_SC_USER SC_USER_NM
ON     CS_PMPT.CRTD_BY = SC_USER_NM.USER_CODE
;

DROP TABLE if EXISTS TEMP_DIM_HYBK_PROF_02;
CREATE LOCAL TEMPORARY TABLE TEMP_DIM_HYBK_PROF_02 ON COMMIT PRESERVE ROWS AS 
SELECT CS_PMPT.SBSCRPN_ID
      ,CS_PMPT.MSISDN
      ,CS_CUST.DATE_OF_BRTH AS BIRTH_DATE
      ,CS_PMPT.REGS_DATE
      ,CS_PMPT.EXPR_DATE
      ,CS_PMPT.CHNL_ID 
      ,CS_PMPT.CHNL_NM
      ,NULL AS PT_LOCTR_ID ---- waiting column
      ,PARTY_ADDR.ADDR_LINE1 AS ADDR
      ,PARTY_ADDR.PVNC_CD ::integer AS PROVNC_ID
      ,PARTY_ADDR.PVNC_NM  AS PROVNC_NM
      ,PARTY_ADDR.PSTL_CD  AS PSTL_ID 
      ,PARTY_ADDR.PSTL_CD  AS PSTL_CD
      ,PARTY_ADDR.CNTRY_CD ::integer AS CNTRY_ID
      ,PARTY_ADDR.CNTRY_NM AS CNTRY_NM
      ,CS_PMPT.EMAIL_ADDR
      ,NULL AS OTHR_TELP_NUMB ---- waiting column
      ,CS_CUST.COMP_CODE   AS COMP_CD
      ,NULL AS EDW_CHNL_ID  ---- waiting column
      ,NULL AS EDW_CNTRY_ID ---- waiting column
FROM  TEMP_DIM_HYBK_PROF_01 CS_PMPT
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
ON   CS_CUST.CUST_NUMB = CS_PMPT.CUST_NUMB

LEFT JOIN ${DB_BASE}.DWR_CUSTOMER_PARTY_ADDR_HIST PARTY_ADDR
ON   PARTY_ADDR.ACCT_ID = CS_PMPT.CUST_NUMB
AND  CS_PMPT.CRTD_DTTM BETWEEN  RCRD_STRT_DT AND RCRD_END_DT

WHERE CS_PMPT.R_NUM = 1
; 

/* -------------------------------------------------------------
 --Insert/Update => DIM_HYBK_PROF
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SBSCRPN_ID
,MSISDN
,BIRTH_DATE
,REGS_DATE
,EXPR_DATE
,CHNL_ID
,CHNL_NM
,PT_LOCTR_ID
,ADDR
,PROVNC_ID
,PROVNC_NM
,PSTL_ID
,PSTL_CD
,CNTRY_ID
,CNTRY_NM
,EMAIL_ADDR
,OTHR_TELP_NUMB
,COMP_CD
,EDW_CHNL_ID
,EDW_CNTRY_ID
,EDW_PROVNC_ID
,EDW_PSTL_ID
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE
)
SELECT SBSCRPN_ID
      ,MSISDN
      ,BIRTH_DATE
      ,REGS_DATE
      ,EXPR_DATE
      ,CHNL_ID
      ,CHNL_NM
      ,Cast(PT_LOCTR_ID as int ) as PT_LOCTR_ID
      ,ADDR
      ,PROVNC_ID
      ,PROVNC_NM
      ,PSTL_ID
      ,CASE WHEN PSTL_CD = '.' THEN NULL ELSE Cast(PSTL_CD as int ) END AS PSTL_CD
     -- ,Cast(PSTL_CD as int ) as PSTL_CD
      ,CNTRY_ID
      ,CNTRY_NM
      ,EMAIL_ADDR
      ,OTHR_TELP_NUMB
      ,COMP_CD
      ,NULL AS EDW_CHNL_ID
      ,NULL AS EDW_CNTRY_ID
      ,NULL AS EDW_PROVNC_ID
      ,NULL AS EDW_PSTL_ID	  
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
	  
FROM TEMP_DIM_HYBK_PROF_02 ;
