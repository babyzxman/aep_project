/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_A_USSD_COUPON_REDEMP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_A_USSD_COUPON_REDEMP.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  Subscription Profile Account Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_A_USSD_COUPON_REDEMP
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
#  1.0        Kanokwan R.        29-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


/* -----------------------
 --  TEMPORARY TABLE 1
--------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_SUB_A_USSD_COUPON_REDEMP_T1 ON COMMIT PRESERVE ROWS AS 
SELECT CAST(COUP.UMB_REQ_DTTM AS DATE) AS REDEMP_DT
      ,CAST(SUBSTR(CAST(COUP.UMB_REQ_DTTM AS VARCHAR(19)),12,8) AS TIME(0)) AS REDEMP_TM
      ,COUP.CUST_NUM AS ACCT_ID
      ,SUB.CURR_SBSCRPN_ID AS SBSCRPN_ID
      ,SUB.SUBR_ID AS SUBR_ID
      ,COUP.CMPGN_ID AS CMPGN_ID
      ,COUP.CNDTN_ID AS CNDTN_ID
      ,COUP.USSD_CMD AS USSD_CMD
      ,COUP.CHNL_CD AS CHNL_CD
      ,COUP.SUBR_NUM AS MSISDN
      ,COUP.TEL_TYPE AS TEL_TYPE
      ,COUP.CUST_TYPE AS CUST_TYPE
      ,COUP.ATMPT_CNT_PER_DAY AS ATMPT_NO
      ,COUP.PROD_TYPE AS PROD_TYPE
      ,CASE COUP.PRIVELEGE_TYPE  
           WHEN 'PD' THEN 'Coupon Code'
           WHEN 'VA' THEN 'VAS Package Code'
           WHEN 'VO' THEN 'Voice Package Code'
           WHEN 'CP' THEN 'CPA Service ID'
           WHEN 'CA' THEN 'CPA Content Download Service ID'
           WHEN 'AD' THEN 'Airtime Discount Package Code'
           ELSE COUP.PRIVELEGE_TYPE 
       END AS PROD_RSLT_TYPE
      ,COUP.PROD_RSLT_VAL AS PROD_RSLT_VAL
      ,CASE WHEN COUP.ERR_CD='0' THEN 'Success' ELSE 'Fail' END  AS STAT
      ,COUP.ERR_CD AS ERR_CD
      ,COUP.ERR_DESC AS ERR_DESC
      ,COUP.CRTRA AS CRTRA
      ,COUP.AOU_DAY AS AOU_DAY
      ,COUP.LAST_INV_AMT AS LAST_INV_AMT
      ,COALESCE(DCT.CO_TYPE_CD :: integer,ACCT.ISSU_ORG_PARTY_ID) AS CO_TYPE_CD 
      ,TRIM(COUP.CMPGN_TYPE)  AS CMPGN_TYPE
      ,COUP.IMEI_NUM AS IMEI_NUM
      ,COUP.SALE_CD AS SALE_CD
      ,COUP.SALE_GRP AS SALE_GRP
      ,COUP.DEVICE_BRAND AS DEVICE_BRAND
      ,COUP.DEVICE_MODEL AS DEVICE_MODEL
      ,CASE WHEN MC.CRITERIA_VALUE IS NOT NULL THEN 'Y' ELSE 'N' END AS DTAC_RWRD_FLAG
      ,COUNT(*) AS NTRN
      ,SUM(CASE WHEN COUP.ERR_CD='0' THEN 1 ELSE 0 END) AS NTRN_SUCC

FROM ${DB_ODS}.DWO_ESRVC_COUPONWS_COUPAPPM COUP

LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC SUB
ON COUP.SUBR_NUM = SUB.MSISDN
AND  COUP.LOG_DTTM BETWEEN SUB.SBSCRPN_START_DT AND SUB.SBSCRPN_END_DT

LEFT JOIN ${DB_AGG}.DIM_CO_TYPE DCT
ON ( CASE COUP.COMP_CODE WHEN 'dtac' THEN '10' WHEN 'dtn' THEN '20' ELSE COUP.COMP_CODE END ) = DCT.CO_TYPE_SRC_CD

LEFT JOIN ${DB_TRG}.ACCT ACCT
ON COUP.CUST_NUM = ACCT.ACCT_ID

LEFT JOIN ${DB_BASE}.DEF_MAST_CRITERIA MC
ON UPPER(COUP.CHNL_CD) = UPPER(MC.CRITERIA_VALUE)
AND MC.CRITERIA_GROUP = 'dtacReward Redemption Channel'

WHERE COUP.FILE_DATE = '${DATE_DATE}'::DATE
AND COUP.LOG_DTTM::DATE = '${DATE_DATE}'::DATE
AND COUP.FUNC_ID = '1'

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30 ;

/* -------------------------------------------------------------
 --TRUNCATE => SUB_A_USSD_COUPON_REDEMP
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => SUB_A_USSD_COUPON_REDEMP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
REDEMP_DT
,REDEMP_TM
,ACCT_ID
,SBSCRPN_ID
,SUBR_ID
,CMPGN_ID
,CNDTN_ID
,USSD_CMD
,CHNL_CD
,MSISDN
,TEL_TYPE
,CUST_TYPE
,ATMPT_NO
,PROD_TYPE
,PROD_RSLT_TYPE
,PROD_RSLT_VAL
,STAT
,ERR_CD
,ERR_DESC
,CRTRA
,AOU_DAY
,LAST_INV_AMT
,NTRN
,NTRN_SUCC
,CO_TYPE_CD
,CMPGN_TYPE
,IMEI_NUM
,SALE_CD
,SALE_GRP
,DEVICE_BRAND
,DEVICE_MODEL
,DTAC_RWRD_FLAG
,BLUE_MEMBER_FLAG
,BUSINESS_DATE
)
SELECT REDEMP_DT
      ,REDEMP_TM
      ,ACCT_ID
      ,SBSCRPN_ID
      ,SUBR_ID
      ,CMPGN_ID
      ,CNDTN_ID
      ,USSD_CMD
      ,CHNL_CD
      ,MSISDN
      ,TEL_TYPE
      ,CUST_TYPE
      ,ATMPT_NO
      ,PROD_TYPE
      ,PROD_RSLT_TYPE
      ,PROD_RSLT_VAL
      ,STAT
      ,ERR_CD
      ,ERR_DESC
      ,CRTRA
      ,AOU_DAY
      ,LAST_INV_AMT
      ,NTRN
      ,NTRN_SUCC
      ,CO_TYPE_CD
      ,CMPGN_TYPE
      ,IMEI_NUM
      ,SALE_CD
      ,SALE_GRP
      ,DEVICE_BRAND
      ,DEVICE_MODEL
      ,DTAC_RWRD_FLAG
      ,CASE WHEN DTAC_RWRD_FLAG = 'Y' AND NTRN_SUCC > 0 THEN 1 ELSE 0 END AS BLUE_MEMBER_FLAG
      ,'${DATE_DATE}'::date AS BUSINESS_DATE 
	  
FROM TEMP_SUB_A_USSD_COUPON_REDEMP_T1 ;
