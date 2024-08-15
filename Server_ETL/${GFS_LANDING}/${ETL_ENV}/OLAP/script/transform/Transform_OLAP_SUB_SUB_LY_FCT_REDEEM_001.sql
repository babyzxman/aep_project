/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_LY_FCT_REDEEM_001.sql
#  Project         :  FO-Analytics Datamart Consolidate
#  Process name    :  SUB_LY_FCT_REDEEM
#  Team            :  
#  Developer       :  Win W.
#  SA              :  
#  Description     :  Daily Summary Key :: BUSINESS_DATE
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTA.LY_FCT_REDEEM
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
#  1.0		Win W.           04-07-2024	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Daily summary => SUB_LY_FCT_REDEEM
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (

SELECT
  DUCR.REDEMP_DT AS REDEMP_DT,
  TO_CHAR(DUCR.REDEMP_DT,'DD/MM/YYYY')||' '||DUCR.REDEMP_TM  AS  REDEMP_TS,
  IUMC.CMPGN_CAT AS CMPGN_CAT,
  IUMC.PRNTR_DESC AS PRNTR_DESC, 
  IUMC.SUB_CAT_DESC AS SUB_CAT_DESC,
  IUMC.USSD_CMD AS USSD_CMD,
  IUMC.CMPGN_NM AS CMPGN_NM,
  SMSP.MSISDN AS MSISDN, 
  DUCR.PROD_RSLT_VAL AS PROD_RSLT_VAL, 
  DUCR.STAT AS STAT,
  DUCR.CHNL_CD AS CHNL_CD,
  IUMC.CMPGN_ID AS CMPGN_ID,
  COALESCE(DATM.ACCT_TYPE_NM, 'N/A')   AS ACCT_TYPE_NM,
  SMSP.DTAC_RWRD_SEGMENT,
  DUCR.SUBR_ID,
  DUCR.NTRN_SUCC,
  TO_CHAR(DUCR.REDEMP_DT,'YYYYMMDD')|| translate(DUCR.REDEMP_TM,':'||chr(10)||chr(11)||chr(13), '')
  ||'_'||DUCR.SBSCRPN_ID||'_'||DUCR.USSD_CMD||'_'||SMSP.MSISDN||'_'||DUCR.PROD_RSLT_VAL||'_'||ATMPT_NO AS TXN_ID ,
  '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG}.DAIL_USSD_COUPON_REDEMP   AS DUCR
LEFT JOIN ${DB_AGG}.SNP_MNTH_SUBR_PROFL  AS SMSP
 ON SMSP.SUBR_ID = DUCR.SUBR_ID
 AND SMSP.SUBR_PROFL_TYPE = 'EOM'
 AND SMSP.MNTH_ID = TO_CHAR(DUCR.REDEMP_DT - INTERVAL  '1' MONTH,'YYYYMM') 
LEFT JOIN ${DB_AGG}.DIM_ACCT_TYPE        AS DATM 
   ON DATM.ACCT_TYPE_CD = SMSP.ACCT_TYPE_CD
LEFT JOIN ${DB_AGG}.IM_USSD_MAST_CAMPAIGN  AS IUMC
   ON  DUCR.CMPGN_ID = IUMC.CMPGN_ID 
   and DUCR.CNDTN_ID = IUMC.CNDTN_ID 
   and DUCR.USSD_CMD = IUMC.USSD_CMD
WHERE DUCR.REDEMP_DT BETWEEN '${DATE_DATE}'::DATE -7 AND '${DATE_DATE}'::DATE -1
)