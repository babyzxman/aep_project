/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_DEAL
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table DEAL
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL
#  SOURCE TABLE : DTPVTO.DIM_CCB_CS_PVNC
#  SOURCE TABLE : DTPVTO.DIM_CCB_CS_PSCD
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.DEAL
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
#  1.0       Ploykwan.N          30-03-2021      Initial Version
#
########################################################################
***********************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
DEAL_MAST, 
DEAL_NAME , 
ADDR_1 , 
ADDR_2 , 
OLD_POST_CODE , 
CNTY_CODE , 
POST_CODE , 
PSCD_SEQN_NUMB , 
POST_CODE_XTND , 
TAX_ID , 
CNTC_NAME , 
CNTC_TELP_NUMB , 
CNTC_FAX_NUMB , 
CNTC_EMAL , 
AMPR_DESC , 
PVNC_CODE , 
PVNC_DESC , 
ACTV_FLAG ,
BUSINESS_DATE
)
SELECT DEAL.deal_mast AS DEAL_MAST,
        DEAL.DEAL_NAME,
        DEAL.ADDR_1 AS ADDR_1,
        DEAL.ADDR_2 AS ADDR_2,
        DEAL.old_post_code AS OLD_POST_CODE,
        DEAL.cnty_code AS CNTY_CODE,
        DEAL.post_code AS POST_CODE,
        DEAL.pscd_seqn_numb AS PSCD_SEQN_NUMB,
        DEAL.post_code_xtnd AS POST_CODE_XTND,
        DEAL.TAX_ID AS TAX_ID,
        DEAL.CNTC_NAME AS CNTC_NAME,
        DEAL.CNTC_TELP_NUMB AS CNTC_TELP_NUMB,
        DEAL.CNTC_FAX_NUMB AS CNTC_FAX_NUMB,
        DEAL.cntc_emal AS CNTC_EMAL,
        PSCD.ampr_desc AS AMPR_DESC,
        PSCD.pvnc_code AS PVNC_CODE,
        PVNC.pvnc_desc AS PVNC_DESC,
        CASE WHEN (PSCD.actv_flag IS NULL) THEN '1'::VARCHAR(1) ELSE PSCD.actv_flag END AS ACTV_FLAG,
        CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM ((dtpvto.dim_ccb_rd_deal DEAL LEFT  JOIN dtpvto.dim_ccb_cs_pscd PSCD ON (((DEAL.cnty_code = PSCD.cnty_code) AND (DEAL.post_code = PSCD.post_code) AND (DEAL.pscd_seqn_numb = PSCD.pscd_seqn_numb)))) LEFT  JOIN dtpvto.dim_ccb_cs_pvnc PVNC ON (((PSCD.cnty_code = PVNC.cnty_code) AND (PSCD.pvnc_code = PVNC.pvnc_code))))
 WHERE ((DEAL.file_date = ( SELECT max(dim_ccb_rd_deal.file_date) AS MAX
 FROM dtpvto.dim_ccb_rd_deal)) AND (PSCD.file_date = ( SELECT max(dim_ccb_cs_pscd.file_date) AS MAX
 FROM dtpvto.dim_ccb_cs_pscd)) AND (PVNC.file_date = ( SELECT max(dim_ccb_cs_pvnc.file_date) AS MAX
 FROM dtpvto.dim_ccb_cs_pvnc)));

