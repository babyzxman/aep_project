/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SNP_NRML_PMT
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SNP_NRML_PMT
#  VARIABLE        : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE    : DTPVTB.DWR_CBS_AR_INVOICE     351310435
#  --------------------------------------------------------------------
#  TARGET TABLE    : DTPVTA_OPR.SNP_NRML_PMT
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB      ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR  ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan N.         13-11-2020      Initial Version
########################################################################
***********************************************************************/

/**********************************
 CREATE TEMP TABLE VOL_SNP_NRML_PMT
**********************************/

CREATE LOCAL TEMPORARY TABLE VOL_SNP_NRML_PMT ON COMMIT PRESERVE ROWS AS
(
SELECT
  CAST(TO_CHAR(AR_INVOICE.INVOICE_DATE ,'YYYYMM') AS INTEGER)  AS MNTH_ID  
 ,AR_INVOICE.COMP_CD  AS CO_TYPE_CD
 ,AR_INVOICE.TRANS_TYPE AS INV_TXN_GRP 
 ,'29' PROD_ID
 ,SUM(AR_INVOICE.INVOICE_AMT/10000.0000) AS INV_AMT
FROM ${DB_BASE}.DWR_CBS_AR_INVOICE AR_INVOICE 
WHERE TO_CHAR(AR_INVOICE.INVOICE_DATE ,'YYYYMM') = ${MONTH_ID} --TO_CHAR(DATE '${DATE_DATE}','YYYYMM')
GROUP BY 1,2,3,4
);

/**********************************
 		INSERT TO TARGET TABLE
**********************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  MNTH_ID 			
  ,CO_TYPE_CD 		
  ,INV_TXN_GRP 	
  ,PROD_ID 			
  ,INV_AMT
  ,BUSINESS_DATE	
)
SELECT
  MNTH_ID  
 ,CO_TYPE_CD
 ,INV_TXN_GRP 
 ,PROD_ID
 ,INV_AMT
 ,'${DATE_DATE}'  AS BUSINESS_DATE
FROM VOL_SNP_NRML_PMT ;

