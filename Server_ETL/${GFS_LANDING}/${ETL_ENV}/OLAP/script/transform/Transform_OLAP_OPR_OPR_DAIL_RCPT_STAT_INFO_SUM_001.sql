/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_DAIL_RCPT_STAT_INFO_SUM
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table DAIL_RCPT_STAT_INFO_SUM
#  --------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTA_OPR.DAIL_RCPT_STAT_INFO      1276129796
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.DAIL_RCPT_STAT_INFO_SUM
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB      ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR  ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan.N          03-11-2020      Initial Version
#  2.0       Weerasak.M          15-03-2023      Add PMT_BANK_CD and PMT_BANK_NM
########################################################################
***********************************************************************/

/*
--------------------------------------------
  REPORT SUMMARY
--------------------------------------------
*/

INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}  -- ${TGTVWDB}.DAIL_RCPT_STAT_INFO_SUM
(
      RCPT_DATE  -- Add by Q93894 Abacus Backdate report
      ,CRTD_DATE
      ,ISSUE_CO_PARTY_ID
      ,COMP_CODE
      ,VAT_RATE
      ,PMT_BRNCH_CD
      ,PMT_BRNCH_NM
      ,PMT_LOCN_TYPE
      ,PMT_LOCN_CD
      ,PMT_LOCN_NM
      ,PMT_BANK_CD
      ,PMT_BANK_NM
      ,PMT_TRNS_TYPE_CD
      ,PMT_TRNS_TYPE_NM
      ,TOP_UP_RATE
      ,DCMNT_TYPE_CD
      ,DCMNT_TYPE_DESC
      ,PMT_METH_TYPE_CD
      ,PMT_METH_TYPE_DESC
      ,PMT_CHNL_CD
      ,PMT_CHNL_NM
      ,RCPT_STTS
      ,SRC_FLAG	--- Add column Q108082   
      ,PMT_RCPT_HOST_NUM
      ,PMT_TXN_AMT
      ,PMT_VAT_AMT
      ,PMT_WHTAX_AMT
      ,PMT_TXN_AMT_INVAT
      ,BUSINESS_DATE
)
SELECT
  DAIL_RCPT_STAT_INFO.RCPT_DATE, -- Add by Q93894 Abacus Backdate report
  CAST(DAIL_RCPT_STAT_INFO.CRTD_DATE AS DATE) CRTD_DATE,
  DAIL_RCPT_STAT_INFO.ISSUE_CO_PARTY_ID,
  DAIL_RCPT_STAT_INFO.COMP_CODE,
  DAIL_RCPT_STAT_INFO.VAT_RATE,
  DAIL_RCPT_STAT_INFO.PMT_BRNCH_CD,
  DAIL_RCPT_STAT_INFO.PMT_BRNCH_NM,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_TYPE,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_CD,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_NM,
  DAIL_RCPT_STAT_INFO.PMT_BANK_CD,
  DAIL_RCPT_STAT_INFO.PMT_BANK_NM,
  DAIL_RCPT_STAT_INFO.PMT_TRNS_TYPE_CD,
  DAIL_RCPT_STAT_INFO.PMT_TRNS_TYPE_NM,
  DAIL_RCPT_STAT_INFO.TOP_UP_RATE,
  DAIL_RCPT_STAT_INFO.DCMNT_TYPE_CD,
  DAIL_RCPT_STAT_INFO.DCMNT_TYPE_DESC,
  DAIL_RCPT_STAT_INFO.PMT_METH_TYPE_CD,
  DAIL_RCPT_STAT_INFO.PMT_METH_TYPE_DESC,
  DAIL_RCPT_STAT_INFO.PMT_CHNL_CD,
  DAIL_RCPT_STAT_INFO.PMT_CHNL_NM,
  DAIL_RCPT_STAT_INFO.RCPT_STTS,
  DAIL_RCPT_STAT_INFO.SRC_FLAG ,	--- Add column Q108082   
  COUNT(DAIL_RCPT_STAT_INFO.PMT_RCPT_HOST_NUM) PMT_RCPT_HOST_NUM,
  SUM(DAIL_RCPT_STAT_INFO.PMT_TXN_AMT) PMT_TXN_AMT,
  SUM(DAIL_RCPT_STAT_INFO.PMT_VAT_AMT) PMT_VAT_AMT,
  SUM(DAIL_RCPT_STAT_INFO.PMT_WHTAX_AMT) PMT_WHTAX_AMT,
  SUM(DAIL_RCPT_STAT_INFO.PMT_TXN_AMT_INVAT) PMT_TXN_AMT_INVAT,
  '${DATE_DATE}'       AS BUSINESS_DATE

FROM ${DB_OPR}.DAIL_RCPT_STAT_INFO DAIL_RCPT_STAT_INFO
WHERE DAIL_RCPT_STAT_INFO.PRE_PST_NOW_PMT_CD = 0
  AND CRTD_DATE = DATE '${DATE_DATE}'

GROUP BY 
  DAIL_RCPT_STAT_INFO.RCPT_DATE, -- Add by Q93894 Abacus Backdate report
  CAST(DAIL_RCPT_STAT_INFO.CRTD_DATE AS DATE) ,
  DAIL_RCPT_STAT_INFO.ISSUE_CO_PARTY_ID,
  DAIL_RCPT_STAT_INFO.COMP_CODE,
  DAIL_RCPT_STAT_INFO.VAT_RATE,
  DAIL_RCPT_STAT_INFO.PMT_BRNCH_CD,
  DAIL_RCPT_STAT_INFO.PMT_BRNCH_NM,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_TYPE,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_CD,
  DAIL_RCPT_STAT_INFO.PMT_LOCN_NM,
  DAIL_RCPT_STAT_INFO.PMT_BANK_CD,
  DAIL_RCPT_STAT_INFO.PMT_BANK_NM,
  DAIL_RCPT_STAT_INFO.PMT_TRNS_TYPE_CD,
  DAIL_RCPT_STAT_INFO.PMT_TRNS_TYPE_NM,
  DAIL_RCPT_STAT_INFO.TOP_UP_RATE,
  DAIL_RCPT_STAT_INFO.DCMNT_TYPE_CD,
  DAIL_RCPT_STAT_INFO.DCMNT_TYPE_DESC,
  DAIL_RCPT_STAT_INFO.PMT_METH_TYPE_CD,
  DAIL_RCPT_STAT_INFO.PMT_METH_TYPE_DESC,
  DAIL_RCPT_STAT_INFO.PMT_CHNL_CD,
  DAIL_RCPT_STAT_INFO.PMT_CHNL_NM,
  DAIL_RCPT_STAT_INFO.RCPT_STTS,
  DAIL_RCPT_STAT_INFO.SRC_FLAG	;
