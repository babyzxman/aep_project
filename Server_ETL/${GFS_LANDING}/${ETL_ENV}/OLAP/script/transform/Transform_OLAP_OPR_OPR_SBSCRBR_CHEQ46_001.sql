/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SBSCRBR_CHEQ46
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SBSCRBR_CHEQ46
#
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_REQUEST             
#  SOURCE TABLE : DTPVTA_OPR.SBSCRBR_CHEQ                   
#  SOURCE TABLE : DTPVTA.DIM_CO_TYPE                        
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_TS_AUTHFIELD           
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_PAYMENT_METHOD      
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_T_BME_ORGANIZATION     
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SBSCRBR_CHEQ46                 
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       01-10-2020      Initial Version
#
########################################################################
***********************************************************************/


/*************************************************
-------	CREATE TEMP TABLE VOL_SBSCRBR_CHEQ
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRBR_CHEQ  ON COMMIT PRESERVE ROWS AS 
SELECT BANK_CODE
      ,BANK_NAME
      ,BRNC_CODE
      ,BRNC_NAME
      ,LOCN_CODE
      ,LOCN_NAME
      ,COMP_CODE
      ,CUST_NUMB
      ,SUBR_NUMB
      ,CHEQ_DATE
      ,CHEQ_NUMB
      ,CHEQ_AMNT
      ,RCPT_ALLC_AMNT
      ,RCPT_ALLC_WHTX
      ,CHEQ_STTS
      ,CHEQ_RETN_DATE
      ,RSN_TYPE_CD
      ,RSN_TYPE_DESC
      ,RCPT_NUMB
      ,SLED_NUMB
      ,PAY_GRP_CODE
      ,TRNS_TYPE_CODE_CHEQ_MSTR
      ,TRNS_TYPE_DESC_CHEQ_MSTR
      ,BLPD_CODE
      ,BLPD_DESC
      ,CUST_INFO
      ,PMT_DTM
      ,RCPT_DATE
      ,PMT_REF_NUM
      ,CHANNEL_ID
      ,PAID_FLAG
      ,PAYMENT_ID
      ,PMT_CLASS_CD
      ,PMT_METH_TYPE_CD
      ,STATUS
      ,REASON_CODE
      ,PMT_RCPT_HOST_NUM
      ,CRTD_BY_PARTY_ID
      ,LOCN_CODE_PARTY_ID
      ,PMT_CHNL_NM
      ,DEPT_ID
      ,RETURN_BANK_CODE
      ,RETURN_BANK_NAME
      ,RETURN_DEPT_ID
      ,RETURN_DEPT_NAME
	  ,ROW_NUMBER() OVER (PARTITION BY CHEQ_NUMB
	   ORDER BY RCPT_NUMB, RCPT_ALLC_AMNT DESC ) AS RCPT_SEQ
FROM ${DB_OPR}.SBSCRBR_CHEQ
WHERE CAST(RCPT_DATE AS DATE) = DATE '${DATE_DATE}' ;



/*************************************************
-------	CREATE TEMP TABLE VOL_AR_LOG_REQUEST
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_AR_LOG_REQUEST  ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT 
	REQUEST_ID
	,TRANS_TYPE
	,STATUS 
	,CASE WHEN COMP_CD = '10' THEN '01' 
		  WHEN COMP_CD = '20' THEN '02'
		  ELSE NULL
	 END COMP_CODE
	,CASE WHEN  (INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1)) > 0
		  THEN  SUBSTR(EXT_PROPERTY, INSTR(EXT_PROPERTY,CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1) + 14,
		  INSTR(EXT_PROPERTY, ',', INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),
		  1, 1), 1) - INSTR(EXT_PROPERTY, CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1) - 15)
          ELSE NULL
	 END RECEIPT_NO
	,CASE WHEN REQUEST_ID IS NULL THEN 'N' 
		  WHEN TRANS_TYPE IN ( 'PBP', 'PMR' ) AND STATUS = 'F' THEN 'C'
		  WHEN TRANS_TYPE IN ( 'VPO', 'VOO' ) AND STATUS = 'F' THEN 'C'
		  ELSE 'N'
	END RCPT_STTS
FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST ;



/*************************************************
-------	CREATE TEMP TABLE VOL_BLL_T_BME_ORG
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_BLL_T_BME_ORG  ON COMMIT PRESERVE ROWS AS 
SELECT DISTINCT 
    BME_ORG.COMP_CD AS CO_PARTY_ID
--	,BME_ORG.PARTY_ID
    ,ORGID
    ,FIELDVALUE AS BRNC_CD
    ,CASE WHEN FIELDVALUE = '000A' THEN 'Bangkok'
          WHEN FIELDVALUE = '000B' THEN 'South'
          WHEN FIELDVALUE = '000C' THEN 'North'
          WHEN FIELDVALUE = '000D' THEN 'East'
          WHEN FIELDVALUE = '000E' THEN 'North East'
     END BRNC_NM
    ,ORGNAME LOCN_CD
    ,ORGDESC LOCN_NM
    ,CO_TYPE_SRC_CD COMP_CD
    ,CASE WHEN CO_TYPE_SRC_CD = '10' THEN '01'
          WHEN CO_TYPE_SRC_CD = '20' THEN '02'
          ELSE NULL
     END COMP_CODE
FROM ${DB_BASE}.DWR_CBS_BLL_T_BME_ORGANIZATION BME_ORG
LEFT JOIN ${DB_BASE}.DWR_CBS_BLL_TS_AUTHFIELD AUTHF 
	ON AUTHF.TABLEKEY = BME_ORG.ORGID
	AND AUTHF.COMP_CD = BME_ORG.COMP_CD
	AND FIELDNAME = 'GL_REGION_CODE'
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE 
ON BME_ORG.COMP_CD = CO_TYPE.CO_TYPE_CD;




/*************************************************
-------	CREATE TEMP TABLE VOL_DIC_PAYMENT_METHOD
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_DIC_PAYMENT_METHOD  ON COMMIT PRESERVE ROWS AS 
SELECT	
--	TRIM(IM_AR_DIC_PAYMENT_METH.PMT_METH_TYPE_CD)  AS PMT_METH_TYPE_CD
	IM_AR_DIC_PAYMENT_METH.PAYMENT_METHOD_ID PMT_METH_TYPE_NM
	,IM_AR_DIC_PAYMENT_METH.DESCRIPTION AS  PMT_METH_TYPE_DESC
	,PAYMENT_METHOD_TYPE  AS  PMT_METH_TYPE_CLASS_CD
	,CO_TYPE_SRC_CD  COMP_CD 
	,COMP_CD COMP_CODE
FROM ${DB_BASE}.DWR_CBS_AR_DIC_PAYMENT_METHOD   IM_AR_DIC_PAYMENT_METH 
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
	ON  IM_AR_DIC_PAYMENT_METH.COMP_CD = CO_TYPE.CO_TYPE_CD ; 




/*************************************************
-------	CREATE TEMP TABLE VOL_SBSCRBR_CHEQ46
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRBR_CHEQ46  ON COMMIT PRESERVE ROWS AS
SELECT   CHEQ.*
		,LOG_REQ.RCPT_STTS		
		,LOCN.BRNC_CD AS LOCN_BRNC_CODE
		,LOCN.BRNC_NM AS LOCN_BRNC_NAME
		,PMT.PMT_METH_TYPE_DESC AS PAYMENT_METH_TYPE_NM	
		,CASE WHEN RCPT_SEQ = 1 THEN CHEQ_AMNT ELSE 0 END CHEQ_AMNT_D
		,NULL AS LOCN_TYPE_CD
FROM VOL_SBSCRBR_CHEQ CHEQ
  
LEFT JOIN VOL_AR_LOG_REQUEST LOG_REQ 
    ON  CHEQ.RCPT_NUMB = LOG_REQ.RECEIPT_NO
	AND CHEQ.COMP_CODE = LOG_REQ.COMP_CODE 
	
LEFT JOIN VOL_BLL_T_BME_ORG LOCN
    ON	 CHEQ.DEPT_ID  = LOCN.LOCN_CD
	AND  CHEQ.COMP_CODE  = LOCN.COMP_CODE
LEFT JOIN VOL_DIC_PAYMENT_METHOD PMT
ON CHEQ.PMT_METH_TYPE_CD = PMT.PMT_METH_TYPE_NM 
	AND CHEQ.COMP_CODE = PMT.COMP_CODE
--		WHERE RCPT_DATE = DATE '${DATE_DATE}'
;


-- DELETE FROM ${DB_OPR}.SBSCRBR_CHEQ46  
-- WHERE RCPT_DATE = DATE '${DATE_DATE}';

/*************************************************
-------	INSERT TO TARGET TABLE
*************************************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       BANK_CODE
      ,BANK_NAME
      ,BRNC_CODE
      ,BRNC_NAME
      ,LOCN_CODE
      ,LOCN_NAME
      ,COMP_CODE
      ,CUST_NUMB
      ,SUBR_NUMB
      ,CHEQ_DATE
      ,CHEQ_NUMB
      ,CHEQ_AMNT
      ,RCPT_ALLC_AMNT
      ,RCPT_ALLC_WHTX
      ,CHEQ_STTS
      ,CHEQ_RETN_DATE
      ,RSN_TYPE_CD
      ,RSN_TYPE_DESC
      ,RCPT_NUMB
      ,SLED_NUMB
      ,PAY_GRP_CODE
      ,TRNS_TYPE_CODE_CHEQ_MSTR
      ,TRNS_TYPE_DESC_CHEQ_MSTR
      ,BLPD_CODE
      ,BLPD_DESC
      ,CUST_INFO
      ,PMT_DTM
      ,RCPT_DATE
      ,PMT_REF_NUM
      ,CHANNEL_ID
      ,PAID_FLAG
      ,PAYMENT_ID
      ,PMT_CLASS_CD
      ,PMT_METH_TYPE_CD
      ,STATUS
      ,REASON_CODE
      ,PMT_RCPT_HOST_NUM
      ,CRTD_BY_PARTY_ID
      ,LOCN_CODE_PARTY_ID
      ,PMT_CHNL_NM
      ,DEPT_ID
      ,RETURN_BANK_CODE
      ,RETURN_BANK_NAME
      ,RETURN_DEPT_ID
      ,RETURN_DEPT_NAME
      ,RCPT_STTS
      ,LOCN_BRNC_CODE
      ,LOCN_BRNC_NAME
      ,PAYMENT_METH_TYPE_NM
      ,RCPT_SEQ
      ,CHEQ_AMNT_D
      ,LOCN_TYPE_CD
      ,BUSINESS_DATE
)
SELECT 
       BANK_CODE
      ,BANK_NAME
      ,BRNC_CODE
      ,BRNC_NAME
      ,LOCN_CODE
      ,LOCN_NAME
      ,COMP_CODE
      ,CUST_NUMB
      ,SUBR_NUMB
      ,CHEQ_DATE
      ,CHEQ_NUMB
      ,CHEQ_AMNT
      ,RCPT_ALLC_AMNT
      ,RCPT_ALLC_WHTX
      ,CHEQ_STTS
      ,CHEQ_RETN_DATE
      ,RSN_TYPE_CD
      ,RSN_TYPE_DESC
      ,RCPT_NUMB
      ,SLED_NUMB
      ,PAY_GRP_CODE
      ,TRNS_TYPE_CODE_CHEQ_MSTR
      ,TRNS_TYPE_DESC_CHEQ_MSTR
      ,BLPD_CODE
      ,BLPD_DESC
      ,CUST_INFO
      ,PMT_DTM
      ,RCPT_DATE
      ,PMT_REF_NUM
      ,CHANNEL_ID
      ,PAID_FLAG
      ,PAYMENT_ID
      ,PMT_CLASS_CD
      ,PMT_METH_TYPE_CD
      ,STATUS
      ,REASON_CODE
      ,PMT_RCPT_HOST_NUM
      ,CRTD_BY_PARTY_ID
      ,LOCN_CODE_PARTY_ID
      ,PMT_CHNL_NM
      ,DEPT_ID
      ,RETURN_BANK_CODE
      ,RETURN_BANK_NAME
      ,RETURN_DEPT_ID
      ,RETURN_DEPT_NAME
      ,RCPT_STTS
      ,LOCN_BRNC_CODE
      ,LOCN_BRNC_NAME
      ,PAYMENT_METH_TYPE_NM
      ,CAST(RCPT_SEQ AS INT) RCPT_SEQ
      ,CHEQ_AMNT_D
      ,CAST(LOCN_TYPE_CD AS INT) LOCN_TYPE_CD
      ,'${DATE_DATE}' BUSINESS_DATE 
FROM VOL_SBSCRBR_CHEQ46 ;
