/*------------------------------------------------------------------------------
-- Script Name    : Export_MONTHLY_PP2PO_OUTBASKET.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Sunisa N.
-- Created Date   : 2018-04-27
-- Change Log :
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header
SELECT
    'OMR User Code'                      ,
    'OMR User Name'                      ,
    'Group Channel'                      ,
    'Channel'                            ,
    'Sub Channel'                        ,
    'User Location Code'                 ,
    'Account Number (POST)'              ,
    'Mobile Number'                      ,
    'Switch On Date'                     ,
    'Switch On Code'                     ,
    'Switch Off Date'                    ,
    'Current subscriber Status'          ,
    'Company Code'                       ,
    'PP2PO Package Group Code'           ,
    'PP2PO Package Code'                 ,
    'PP2PO Package Name'                 ,
    'PP2PO Package Effective Date Time'  ,
    'PP2PO Package Expire Date Time'     ,
    'PP2PO Package Expire by'            ,
    'PP2PO Package Expire Status'        ,
    'PP2PO Package Fee'                  ,
    'Prepaid Domestic Revenue avg. 3 M.' ,
    'Incremental revenue'                ,
    'Transaction Date'                   ,
    'BI Business Date'
;
--Data
SELECT
         COALESCE(TO_CHAR(PP2PO.USER_CD),'') 
        ,COALESCE(TO_CHAR(SCUR.USER_NAME),'')
        ,COALESCE(TO_CHAR(PP2PO.INTRCT_CHNL),'') 
        ,COALESCE(TO_CHAR(PP2PO.INTRCT_SUB_CHNL),'') 
        ,COALESCE(TO_CHAR(PP2PO.INTRCT_SUB_CHNL_CAT),'')
        ,COALESCE(TO_CHAR(PP2PO.LOCN_CD),'') 
        ,COALESCE(TO_CHAR(PP2PO.PO_ACCT_ID),'') 
        ,COALESCE(TRIM(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',PP2PO.MSISDN) AS VARCHAR(255))),'') 
        ,COALESCE(TRIM(TO_CHAR(CPOP.SWON_DT,'YYYY-MM-DD HH24:MI:SS')),'')
        ,COALESCE(TO_CHAR(CPOP.SWON_RSN_CD),'')
        ,COALESCE(TRIM(TO_CHAR(CPOP.SWOF_DT,'YYYY-MM-DD HH24:MI:SS')),'')
        ,COALESCE(TO_CHAR(CPOP.SBSCRPN_STAT_CD),'') 
        ,COALESCE(TO_CHAR(CPOP.COMP_CD),'')
        ,COALESCE(TO_CHAR(PP2PO.PKGP_CD),'') 
        ,COALESCE(TO_CHAR(PP2PO.PKG_CD),'') 
        ,COALESCE(TO_CHAR(OFFR.PKG_NM),'') 
        ,COALESCE(TRIM(TO_CHAR(PP2PO.PKG_STRT_DT ,'YYYY-MM-DD HH24:MI:SS')),'')
        ,COALESCE(TRIM(TO_CHAR(SPKD.PACK_END_DTTM ,'YYYY-MM-DD HH24:MI:SS')),'')
	,COALESCE(TO_CHAR(SPKD.LAST_CHNG_BY),'') 
	,COALESCE(TO_CHAR(SPKD.EXPR_FLAG),'') 
        ,COALESCE(TO_CHAR(PP2PO.PKG_FEE::DECIMAL(10,2)),'')
        ,COALESCE(TO_CHAR(PP2PO.DOM_AVG3_REVN_AMNT::DECIMAL(10,2)),'') 
        ,COALESCE(TO_CHAR(PP2PO.INC_REVN_AMT::DECIMAL(10,2)),'') 
        ,COALESCE(TO_CHAR(PP2PO.PP2PO_DT),'')
        ,TO_CHAR(CURRENT_TIMESTAMP,'YYYY-MM-DD HH24:MI:SS')

FROM ${TGTVDB}.DAIL_PP2PO_TRNS  AS  PP2PO
INNER JOIN ${TODSDB}.MNTH_SNP_SBSCRPN_POP  AS CPOP
ON  PP2PO.SBSCRPN_ID =CPOP.SBSCRPN_ID
LEFT OUTER JOIN ${TGTVDB}.ODS_CCB_SC_USER  AS SCUR
ON  PP2PO.USER_CD =  SCUR.USER_CODE
LEFT OUTER JOIN 
(
  SELECT SPKD.CUST_NUMB
        ,SPKD.SUBR_NUMB
        ,SPKD.PACK_CODE
        ,SPKD.PKGP_CODE
        ,SPKD.PACK_STRT_DTTM
        ,SPKD.PACK_END_DTTM
        ,SPKD.LAST_CHNG_BY
        ,CASE WHEN SPKD.EXPR_FLAG = 1 THEN 'Y' WHEN SPKD.EXPR_FLAG = 0 THEN 'N' END AS EXPR_FLAG
  FROM ${TGTVDB}.ODS_CCB_CS_SPKD_PCN SPKD
  INNER JOIN ${TGTVDB}.DAIL_PP2PO_TRNS  AS  PP2PO
  ON SPKD.CUST_NUMB = PP2PO.PO_ACCT_ID
  AND SPKD.SUBR_NUMB= PP2PO.MSISDN
  AND SPKD.PACK_CODE =  PP2PO.PKG_CD
  AND CAST(SPKD.PACK_STRT_DTTM AS DATE)  = CAST(PP2PO.PKG_STRT_DT AS DATE) 
  WHERE  SPKD.PACK_TYPE = '10'
  AND PP2PO.INTRCT_SUB_CHNL IN ( 'Agent' , 'Other')
  AND PP2PO.IN_BASKET_FLG = 'N'
  AND PP2PO.PP2PO_DT BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
) SPKD
ON  PP2PO.PO_ACCT_ID = SPKD.CUST_NUMB 
AND PP2PO.MSISDN = SPKD.SUBR_NUMB 
AND PP2PO.PKG_CD = SPKD.PACK_CODE
AND CAST(PP2PO.PKG_STRT_DT AS DATE) = CAST(SPKD.PACK_STRT_DTTM AS DATE)
LEFT OUTER JOIN ${OLPDB}.DIM_OFFER  AS OFFR
ON  PP2PO.PKG_CD = OFFR.PKG_CD
AND SUBSTR(OFFR.OFFER_ID,1,2)= '02' 
WHERE PP2PO.INTRCT_SUB_CHNL IN ( 'Agent' , 'Other')
AND PP2PO.IN_BASKET_FLG = 'N'
AND PP2PO.PP2PO_DT  BETWEEN DATE'${START_OF_MONTH}' AND DATE'${END_OF_MONTH}'
AND CPOP.MNTH_ID = ${G_MNTH};
