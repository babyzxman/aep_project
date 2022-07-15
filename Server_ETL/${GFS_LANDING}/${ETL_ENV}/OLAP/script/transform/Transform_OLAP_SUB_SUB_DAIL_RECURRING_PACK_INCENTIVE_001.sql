/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_DAIL_RECURRING_PACK_INCENTIVE_001.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :
#  Target Table    :  DTPVTA.DAIL_RECURRING_PACK_INCENTIVE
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
#  1.0       Wasin P.         	14-02-2022         Initial Version
#  1.1       NARUEBEJ H.        28-03-2022         Sepalate 2 files: Call_Center and Branded
########################################################################*/


CREATE LOCAL TEMP TABLE TEMP_DWR_CCB_CS_SPKD_PCN
ON COMMIT PRESERVE ROWS AS
(
        SELECT
    PCN.SEQN,
    PCN.CUST_NUMB,
        PCN.SUBR_NUMB,
        PCN.SBSCRPN_ID,
    PCN.PACK_CODE ,
        PCN.CRTD_DTTM ,
        PCN.PACK_STRT_DTTM ,
        PCN.PACK_END_DTTM ,
        SC_USER.USER_NAME,
        SC_USER.USER_CODE,
        SC_USER.LOCN_CODE,
        SC_USER.USER_CHNL
FROM ${DB_BASE}.DWR_CCB_CS_SPKD_PCN AS PCN
JOIN ${DB_ODS}.DEF_MAST_RECURRING_PACK_INCENTIVE AS CONF
  ON CONF.PACKAGE_CODE = PCN.PACK_CODE
 AND PCN.CRTD_DTTM::DATE BETWEEN CONF.INCENTIVE_START_DATE AND COALESCE(CONF.INCENTIVE_END_DATE,'9999-12-31 23:59:59')
LEFT JOIN ${DB_BASE}.DWR_CCB_SC_USER AS SC_USER
  ON PCN.CRTD_BY = SC_USER.USER_CODE
WHERE PCN.PACK_STRT_DTTM::DATE = '${DATE_DATE}'::DATE
         -- OR PCN.CRTD_DTTM::DATE = '${DATE_DATE}'::DATE
  AND PACK_STRT_DTTM <= COALESCE(PACK_END_DTTM,'9999-12-31 23:59:59')
  AND CONF.FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DEF_MAST_RECURRING_PACK_INCENTIVE)
  AND SC_USER.USER_CHNL IN ('0001','0002','0003','0017')
);


-- Count check record
SELECT COUNT(*) FROM TEMP_DWR_CCB_CS_SPKD_PCN;


INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}(
 SEQN
,SBSCRPN_CHNL_DESC
,AGNT_NM
,USER_CD
,USER_LOCN_CD
,USER_LOCN_NM
,USER_CHNL
,SBSCRPN_CHNL
,ACCT_ID
,MSISDN
,SBSCRPN_ID
,ACCT_TYPE_CD
,ACCT_TYPE_NM
,SBSCRPN_STTS
,SWOF_DT
,PACK_CD
,PACK_NM
,PAKC_FEE
,PACK_APLY_DT
,PACK_STRT_DT
,PACK_EXPR_DT
,PACK_STTS
,BUSINESS_DATE
)
SELECT
        SPKD.SEQN,
        SC_USER_CHNL.USER_CHNL_DESC AS SBSCRPN_CHNL_DESC,
        SPKD.USER_NAME AS AGNT_NM,
        SPKD.USER_CODE AS USER_CD,
        SPKD.LOCN_CODE AS USER_LOCN_CD,
        LCN.LOCN_NAME AS USER_LOCN_NM,
        SPKD.USER_CHNL,
        CASE  WHEN SC_USER_CHNL.USER_CHNL_DESC ILIKE ( '%Call Center%' )
                        or SC_USER_CHNL.USER_CHNL_DESC ILIKE ( '%dtac Center%' )
                        or SC_USER_CHNL.USER_CHNL_DESC ILIKE ( '%dtac Hall%')
                        or SC_USER_CHNL.USER_CHNL_DESC ILIKE ( '%Service Hall%')
                        or UPPER(SPKD.USER_CODE) IN ('SIRINARB' , 'CMPROEND', 'SUMITRAA', 'JITTIMAM') /* Promo-End */ THEN 'OMR'
                        ELSE 'Others' END AS SBSCRPN_CHNL,
        SPKD.CUST_NUMB AS ACCT_ID,
        SPKD.SUBR_NUMB AS MSISDN,
        SPKD.SBSCRPN_ID,
        SSP.ACCT_TYPE_CD,
        CASE WHEN SSP.ACCT_TYPE_CD = 0 THEN 'Prepaid'
                   WHEN SSP.ACCT_TYPE_CD = 1 THEN 'Postpaid' END ACCT_TYPE_NM,
        SSP.SBSCRPN_STAT_NM AS SBSCRPN_STTS,
        SSP.SWTCH_OFF_DT AS SWOF_DT,
        SPKD.PACK_CODE AS PACK_CD,
        mpp.PACK_NM,
        mpp.FEE_RATE AS PAKC_FEE,
        SPKD.CRTD_DTTM AS PACK_APLY_DT,
        SPKD.PACK_STRT_DTTM AS PACK_STRT_DT,
        SPKD.PACK_END_DTTM AS PACK_EXPR_DT,
        CASE WHEN SSP.SBSCRPN_STAT_NM = 'Switch Off' AND SSP.SWTCH_OFF_DT::DATE = SPKD.PACK_STRT_DTTM::DATE
                THEN 'Inactive'
             WHEN SPKD.PACK_END_DTTM::DATE = SPKD.PACK_STRT_DTTM::DATE
                THEN 'Inactive'
             WHEN '${DATE_DATE}'::DATE <= COALESCE(SPKD.PACK_END_DTTM, SSP.SWTCH_OFF_DT,'9999-12-31 23:59:59')::DATE
                THEN 'Active'
                ELSE 'Inactive' end AS PACK_STTS,
      '${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_DWR_CCB_CS_SPKD_PCN AS SPKD
JOIN ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS SSP
        ON SSP.SBSCRPN_ID = SPKD.SBSCRPN_ID
        AND SSP.DAY_ID     = '${DATE_DATE}'::DATE
LEFT JOIN (SELECT USER_CHNL, USER_CHNL_DESC FROM ${DB_ODS}.DIM_CCB_SC_USER_CHNL
        WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_SC_USER_CHNL)) AS SC_USER_CHNL
        ON SPKD.USER_CHNL = SC_USER_CHNL.USER_CHNL
LEFT JOIN ${DB_BASE}.DWR_CCB_PY_LOCN AS LCN
        ON    LCN.LOCN_CODE  = SPKD.LOCN_CODE
LEFT JOIN ${DB_AGG}.MAPP_PACK AS MPP
        ON    MPP.PACK_CD    =  SPKD.PACK_CODE
        AND   MPP.EXPR_DATE >= '${DATE_DATE}'::DATE
 WHERE SSP.ACCT_CLASS_CD = 'I' -- ONLY Individul 2022-03-08
        -- GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21
;


