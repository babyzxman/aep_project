/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SBSCRBR_PMT_INFO_UPD51_SUM
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SBSCRBR_PMT_INFO_UPD51_SUM
#
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTA_OPR.SBSCRBR_PMT_INFO_UPD51       208,710,498
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SBSCRBR_PMT_INFO_UPD51_SUM   13,898,482
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB      ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR  ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       16-11-2020      Initial Version
#
########################################################################
***********************************************************************/

-- DELETE FROM ${TGTVWDB}.SBSCRBR_PMT_INFO_UPD51_SUM 
-- WHERE CRTD_DATE = DATE '${BUSINESSDATE}';

/*--------------------------------------------
  SUMMARY
--------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      RCPT_DATE  -- Add by Q93894 Abacus Backdate report
      ,CRTD_DATE 				
      ,COMP_CODE 				
      ,TAX_RATE 					
      ,BRNCH_CD 					
      ,BRNCH_NM 					
      ,LOCN_TYPE_CD 			
      ,LOCN_CD						
      ,LOCN_NM						
      ,CUST_STAT_CD 			
      ,CLAIMABLE_FLAG 		
      ,DOCM_TYPE_CODE 		
      ,DOCM_TYPE_DESC 		
      ,PAY_TRAN_TYPE_CD 	
      ,PAY_TRAN_TYPE_DESC
      ,PAY_METH_CD 			
      ,PAY_METH_DESC 		
      ,CHNL_SRC_KEY 			
      ,CHNL_NM 					
      ,CRTD_BY_PARTY_NAME
      ,RCPT_STTS 				
      ,RCPT_STTS_CD 			
      ,INV_TRAN_TYPE 		
      ,RCPT_AMNT 				
      ,RCPT_VAT 					
      ,RCPT_WHTX
      ,BUSINESS_DATE
)
SELECT 
    SBSCRBR_PMT_INFO_UPD.RCPT_DATE,  -- Add by Q93894 Abacus Backdate report
    SBSCRBR_PMT_INFO_UPD.CRTD_DATE,
    SBSCRBR_PMT_INFO_UPD.COMP_CODE,
    SBSCRBR_PMT_INFO_UPD.TAX_RATE,
    SBSCRBR_PMT_INFO_UPD.BRNCH_CD,
    SBSCRBR_PMT_INFO_UPD.BRNCH_NM,
    SBSCRBR_PMT_INFO_UPD.LOCN_TYPE_CD,
    SBSCRBR_PMT_INFO_UPD.LOCN_CD, 
    SBSCRBR_PMT_INFO_UPD.LOCN_NM, 
    SBSCRBR_PMT_INFO_UPD.CUST_STAT_CD, 
    SBSCRBR_PMT_INFO_UPD.CLAIMABLE_FLAG,
    SBSCRBR_PMT_INFO_UPD.DOCM_TYPE_CODE,
    SBSCRBR_PMT_INFO_UPD.DOCM_TYPE_DESC,
    SBSCRBR_PMT_INFO_UPD.PAY_TRAN_TYPE_CD,
    SBSCRBR_PMT_INFO_UPD.PAY_TRAN_TYPE_DESC,
    SBSCRBR_PMT_INFO_UPD.PAY_METH_CD,
    SBSCRBR_PMT_INFO_UPD.PAY_METH_DESC,
    SBSCRBR_PMT_INFO_UPD.CHNL_SRC_KEY, -- PAYMENT_CHANNEL_CD
    SBSCRBR_PMT_INFO_UPD.CHNL_NM, -- PAYMENT_CHANNEL_DESC
    SBSCRBR_PMT_INFO_UPD.CRTD_BY_PARTY_NAME,
    SBSCRBR_PMT_INFO_UPD.RCPT_STTS,
    SBSCRBR_PMT_INFO_UPD.RCPT_STTS_CD,
    SBSCRBR_PMT_INFO_UPD. INV_TRAN_TYPE,
    SUM( SBSCRBR_PMT_INFO_UPD.RCPT_AMNT ) RCPT_AMNT, 
    SUM( SBSCRBR_PMT_INFO_UPD.RCPT_VAT ) RCPT_VAT,
    SUM( SBSCRBR_PMT_INFO_UPD.RCPT_WHTX ) RCPT_WHTX,
    '${DATE_DATE}'   AS BUSINESS_DATE
FROM ${DB_OPR}.SBSCRBR_PMT_INFO_UPD51  SBSCRBR_PMT_INFO_UPD
WHERE CAST(CRTD_DATE AS DATE) = DATE '${DATE_DATE}' --20200901
    
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23;

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
/*--------------------------------------------------------------------------
  END PROCESS RECONCILE DATA FROM SOURCE AND TARGET
--------------------------------------------------------------------------*/
