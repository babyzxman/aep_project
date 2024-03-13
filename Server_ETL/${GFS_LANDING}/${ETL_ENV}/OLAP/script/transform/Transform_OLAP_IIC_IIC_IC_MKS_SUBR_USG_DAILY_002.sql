/*#######################################################################
#  Project              :  DTAC - AEP
#  Script               :  Transform_OLAP_IIC_IIC_MKS_SUBR_USG_DAILY_002.sql
#  Team                 :  BI
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPVTC.IC_MKS_SUBR_USG_DAILY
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Kanokwan R.            2023-06-02         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
--------------
-- TRUE CDR --
--------------
TRUNCATE TABLE ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG;

INSERT INTO ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG
SELECT CALL_ST_TM_KEY_DAY AS DAY_ID
      ,T_MSISDN AS MSISDN
      ,'X' AS AOU30D_FLG
      ,B_MSISDN AS CONTACT_MSISDN
      ,'xxxx' AS SUBR_TYPE_NM
      ,CASE WHEN OPTR IN ('DTAC','DTN') THEN 'DTAC'
            WHEN OPTR IN ('AIS','AWN','DPC') THEN 'AIS'
            ELSE 'OTH' END AS CONTACT_OPTR_NM
      ,COALESCE(PROVINCE_TH,'')||'-'||COALESCE(DISTRICT_TH,'')||'-'||COALESCE(SUB_DISTRICT_TH,'') AS T_LOCN
      ,SUM(ZEROIFNULL(VC_OUT_SEC)) AS VC_OUTG_DURN_SEC
      ,SUM(ZEROIFNULL(VC_OUT_CALLS)) AS VC_OUTG_NCALL
      ,SUM(ZEROIFNULL(VC_IN_SEC)) AS VC_INCM_DURN_SEC
      ,SUM(ZEROIFNULL(VC_IN_CALLS)) AS VC_INCM_NCALL
FROM  ${DB_ODS}.DWO_TRU_AGG_MKS_SUBS_DAY
WHERE FILE_DATE_P = '${DATE_DATE}'
AND   LENGTH(T_MSISDN) = 11
AND   LENGTH(B_MSISDN) = 11
AND   OPTR IN ('DTAC','DTN','AIS','AWN','DPC')
AND   ZEROIFNULL(VC_OUT_SEC) + ZEROIFNULL(VC_OUT_CALLS) + ZEROIFNULL(VC_IN_SEC) + ZEROIFNULL(VC_IN_CALLS) > 0
GROUP BY 1,2,3,4,5,6
;

