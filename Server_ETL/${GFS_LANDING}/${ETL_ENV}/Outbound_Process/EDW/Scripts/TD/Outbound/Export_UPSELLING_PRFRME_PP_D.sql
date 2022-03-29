/*------------------------------------------------------------------------------
-- Script Name    : Export_UPSELLING_PRFRME_PP_D.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Kosin Y
-- Created Date   : 2018-10-04
-- Change Log :
-- 2018-10-04 : Kosin Y        : Initiated
-- 2019-05-27 : Khachornpop W.    : Q108551 Copper : Modify semantic & outbound - SR325667
-- 2019-08-16 : Anon Y.           : Tuning Condition LEFT JOIN PDUVREDW.CMP_CMPGN_CONTACT,PDUVRCMN.SNP_SBSCRPN_PRP
-- 2020-05-26 : Sunisa N.         : SRxxxxxx : Pack X get Y - add step for Pack X get Y
-- 2020-06-11 : Kosin Y.		  : Add -30 days in where condition Period of (Contact Date - 4) -30
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
-- 2021-01-13 : Chompoonut C. Migration MAST_X_GET_Y to  DEF_MAST_X_GET_Y
------------------------------------------------------------------------------*/

--Header
SELECT
    'RTR/HOL Code'                           ,
    'Sale Code'                              ,
    'Agent Name'                             ,
    'OMR User Code'                          ,
    'User Location Code'                     ,
    'Group Channel'                          ,
    'Channel'                                ,
    'Sub Channel'                            ,
    'Shelf Type'                             ,
    'Apply Status'                           ,
    'Telephone Type'                         ,
    'Account Number'                         ,
    'Mobile Number'                          ,
    'Switch On Date'                         ,
    'Switch off date'                        ,
    'Current subscriber Status'              ,
    'Company Code'                           ,
    'Current Package Group Code'             ,
    'Current Package Group Name'             ,
    'Current Package Code'                   ,
    'Current Package Name'                   ,
    'Current Package Fee'                    ,
    'Upsell Package Group Code'              ,
    'Upsell Package Code'                    ,
    'Upsell Package Name'                    ,
    'Upsell Package Type'                    ,
    'Upsell Package type One time/Recurring' ,
    'Upsell Package Category'                ,
    'Upsell Package Fee'                     ,
    'Upsell Package Effective Date Time'     ,
    'Upsell Package End Date Time'           ,
    'Upsell Package Apply Date Time'         ,
    'Upsell Package Expire Date'             ,
    'Upsell Package Expire by'               ,
    'Domestic ARPU avg. 3M'                  ,
    'Transaction Date'                       ,
    'BI Business Date'                       ,
    'Sales Type'
;


--Data
SELECT COALESCE(TO_CHAR(A.RTR_CD),'') AS 'RTR/HOL Code'
    ,COALESCE(TO_CHAR(A.SALEAGENTCODE),'') AS 'Sale Code'
    ,COALESCE(TO_CHAR(EMP.USER_NAME),'') AS 'Agent Name'
    ,COALESCE(TO_CHAR(A.USERCODE),'') AS 'OMR User Code'
    ,COALESCE(TO_CHAR(EMP.LOCN_CODE),'') AS 'User Location Code'
    ,COALESCE(TO_CHAR(A.OFFER_CHNL),'') AS 'Group Channel'
    ,COALESCE(TO_CHAR(CCC.INTRCT_CHNL),'') AS 'Channel'
    ,COALESCE(TRIM(CAST((CASE WHEN A.USERCODE = 'ESVDBCMP' THEN 'ESV_DASHBOARD'
                            WHEN A.USERCODE = 'ESVCMP' THEN 'ESV_PACKAGE'
                            WHEN A.USERCODE = 'DTCMP' THEN 'DTACWEB_HOME'
                            WHEN A.USERCODE = 'DTSHCMP' THEN 'DTACWEB_SHELF'
                            WHEN A.USERCODE = 'DTLDPCMP' THEN 'DTACWEB_LDP'
                            ELSE UCHNL.USER_CHNL_DESC END) AS VARCHAR(255))),'') AS 'Sub Channel'
    ,COALESCE(TRIM(CAST(CCC.INTRC_POINT  AS VARCHAR(255))),'') AS 'Shelf Type'
    ,COALESCE(TRIM(CAST(CASE WHEN A.RESP_STTS = 'Accept' THEN 'Take' ELSE 'Not Take' END  AS VARCHAR(255))),'') AS 'Apply Status'
    ,COALESCE(TO_CHAR(A.ACCT_TYPE_NM),'') AS 'Telephone Type'
    ,COALESCE(TO_CHAR(A.ACCT_ID),'') AS 'Account Number'
    ,COALESCE(TO_CHAR(DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN)),'') AS 'Mobile Number'
    ,COALESCE(TO_CHAR(PP.SWON_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Switch On Date'
    ,COALESCE(TRIM(CAST((CASE WHEN PP.SBSCRPN_STAT_CD = 'O' THEN PP.SWOF_DT END) AS VARCHAR(19))),'') AS 'Switch off date'
    ,COALESCE(TO_CHAR(PP.SBSCRPN_STAT_CD),'') AS 'Current subscriber Status'
    ,COALESCE(TO_CHAR(PP.COMP_CD),'') AS 'Company Code'
    ,COALESCE(TO_CHAR(A.PACK_GRP_CD),'') AS 'Current Package Group Code'
    ,COALESCE(TO_CHAR(A.PACK_GRP_NM),'') AS 'Current Package Group Name'
    ,COALESCE(TO_CHAR(CURR_PKG.PACK_CD),'') AS 'Current Package Code'
    ,COALESCE(TO_CHAR(CURR_PKG.PACK_NM),'') AS 'Current Package Name'
    ,COALESCE(TO_CHAR(CURR_PKG.FEE_RATE::DECIMAL(10,2)),'') AS 'Current Package Fee'
    ,COALESCE(TRIM(CAST(NullIf(CCO.PACK_GRP_CD,'NULL') AS VARCHAR(255))),'') AS 'Upsell Package Group Code'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PACK_CD),'') AS 'Upsell Package Code'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PACK_NM),'') AS 'Upsell Package Name'
    ,COALESCE(TO_CHAR(UPSLL_PKG.OFFER_CLASS_NM),'') AS 'Upsell Package Type'
    ,COALESCE(TO_CHAR(UPSLL_PRD.CYCL_TYPE),'-') AS 'Upsell Package type One time/Recurring'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PDTP_NM),'') AS 'Upsell Package Category'
    ,COALESCE(TO_CHAR(UPSLL_PKG.FEE_RATE::DECIMAL(10,2)),'') AS 'Upsell Package Fee'
    ,COALESCE(TO_CHAR(A.UPSLL_PACK_STRT_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Effective Date Time'
    ,COALESCE(TO_CHAR(A.UPSLL_PACK_END_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package End Date Time'
    ,COALESCE(TO_CHAR(A.RESP_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Apply Date Time'
    ,COALESCE(TO_CHAR(COALESCE(PKG_M.PKG_END_DT,PKG_A.PKG_END_DT),'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Expire Date'
    ,COALESCE(TRIM(CAST(COALESCE(PKG_M.LAST_CHNGD_BY,PKG_A.LAST_CHNGD_BY) AS VARCHAR(255))),'') AS 'Upsell Package Expire by'
    ,COALESCE(TO_CHAR(A.DOM_AVG3_REVN_AMNT::DECIMAL(10,2)),'') AS 'Domestic ARPU avg. 3M'
    ,COALESCE(TO_CHAR(A.RESP_DTTM,'YYYY-MM-DD'),'') AS 'Transaction Date'
    ,COALESCE(TO_CHAR(Current_Timestamp(0),'YYYY-MM-DD HH:MI:SS'),'') AS 'BI Business Date'
    ,CAST(CASE WHEN UPPER(CCC.INTRC_POINT)  LIKE ('%DOWNSELL') THEN 'Downsell' WHEN UPPER(CCC.INTRC_POINT)  LIKE ('DOWNSELL') THEN 'Downsell'
        WHEN UPPER(CCC.INTRC_POINT) LIKE 'DOWNSELL%' THEN 'Downsell-Retention'
        ELSE 'Upsell'
        END AS VARCHAR(50))
    FROM ${TGTVDB}.DAIL_CMPGN_TRNS AS A
    --LEFT OUTER JOIN ${TGTVDB}.CMP_CMPGN_CONTACT AS CCC
	LEFT OUTER JOIN (SELECT CCC.* FROM  ${TGTVDB}.CMP_CMPGN_CONTACT AS CCC
    WHERE CCC.CONTACT_DTTM::DATE BETWEEN (DATE'${BUSINESSDATE}' -4)-30 AND DATE'${BUSINESSDATE}' -1
    AND CCC.CONTACT_ID IN  ( SELECT CONTACT_ID FROM  ${TGTVDB}.DAIL_CMPGN_TRNS A
    WHERE TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') = DATE'${BUSINESSDATE}' -1
		AND Upper(A.CMPGN_TYPE) = 'INBOUND'
		AND Upper(A.ACCT_TYPE_NM) = 'PREPAID'
		AND Upper(A.FULFIL_STAT_CD) = 'SUCCESS'
		AND A.RESP_STTS IN ('Accept' , 'Reject') ) ) AS CCC			
    ON CCC.CONTACT_ID = A.CONTACT_ID
	AND CCC.SUBR_ID = A.SUBR_ID
	AND CCC.CONTACT_DTTM = A.CONTACT_DTTM
	AND CCC.CONTACT_DTTM::DATE BETWEEN (DATE'${BUSINESSDATE}' -4)-30 AND DATE'${BUSINESSDATE}' -1
    --LEFT OUTER JOIN ${TODSDB}.SNP_SBSCRPN_PRP AS PP
    LEFT OUTER JOIN (    
    SELECT DISTINCT PP.* FROM ${TODSDB}.SNP_SBSCRPN_PRP AS PP  JOIN ${TGTVDB}.DAIL_CMPGN_TRNS A
    ON  PP.ACCT_ID = A.ACCT_ID
    AND PP.MSISDN = A.MSISDN
    AND PP.DAY_ID = CAST(A.RESP_DTTM AS DATE)
    AND PP.DAY_ID BETWEEN (DATE'${BUSINESSDATE}' -4) AND DATE'${BUSINESSDATE}' -1
    AND TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') = DATE'${BUSINESSDATE}' -1
		AND Upper(A.CMPGN_TYPE) = 'INBOUND'
		AND Upper(A.ACCT_TYPE_NM) = 'PREPAID'
		AND Upper(A.FULFIL_STAT_CD) = 'SUCCESS'
		AND A.RESP_STTS IN ('Accept' , 'Reject')
         ) AS PP			
    ON PP.ACCT_ID = A.ACCT_ID
    AND PP.MSISDN = A.MSISDN
    AND PP.DAY_ID = CAST(A.RESP_DTTM AS DATE)
    AND PP.DAY_ID BETWEEN (DATE'${BUSINESSDATE}' -4) AND DATE'${BUSINESSDATE}' -1

    LEFT OUTER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
    ON EMP.USER_CODE = A.USERCODE

    LEFT OUTER JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
    ON EMP.USER_CHNL = UCHNL.USER_CHNL

    LEFT OUTER JOIN ${TGTVDB}.MAPP_PACK AS CURR_PKG
    ON CURR_PKG.OFFER_ID = A.CURR_OFFER_ID

    LEFT OUTER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS CCO
    ON CCO.CMPGN_OFFER_CD = A.CMPGN_OFFER_CD

    LEFT OUTER JOIN (SELECT * FROM (
                    SELECT *
                        ,Row_Number() Over(PARTITION BY PACK_CD ORDER BY REC_START_DT DESC) As Row_Numb
                     FROM ${TGTVDB}.MAPP_PACK
                    --  QUALIFY Row_Number() Over(PARTITION BY PACK_CD ORDER BY REC_START_DT DESC) = 1
                    ) T 
                    WHERE T.Row_Numb=1
                     ) AS UPSLL_PKG
    ON CCO.PACK_CD = UPSLL_PKG.PACK_CD

    LEFT OUTER JOIN (SELECT * FROM (
                    SELECT *
                        ,Row_Number() Over(PARTITION BY PKG_CD ORDER BY PROD_ID DESC) AS Row_Numb
                    FROM ${OLPDB}.DIM_PROD
                    -- QUALIFY Row_Number() Over(PARTITION BY PKG_CD ORDER BY PROD_ID DESC) = 1
                    ) T 
                    WHERE T.Row_Numb=1
                    ) AS UPSLL_PRD
    ON CCO.PACK_CD = UPSLL_PRD.PKG_CD

    LEFT OUTER JOIN ${TODSDB}.DIM_PKG_MAIN AS PKG_M
    ON PKG_M.SBSCRPN_ID = A.CURR_SBSCRPN_ID
    AND PKG_M.PKG_CD = CCO.PACK_CD
    AND PKG_M.PKG_START_DT BETWEEN A.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND A.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND

    LEFT OUTER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS PKG_A
    ON PKG_A.SBSCRPN_ID = A.CURR_SBSCRPN_ID
    AND PKG_A.PKG_CD = CCO.PACK_CD
    AND PKG_A.PKG_START_DT BETWEEN A.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND A.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND
	-- LEFT JOIN ${TGTVDB}.MAST_X_GET_Y AS XGY
    LEFT JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
    ON  CCO.PACK_CD = XGY.PKG_CD_X

    WHERE TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') = DATE'${BUSINESSDATE}' -1
    AND UPPER(A.CMPGN_TYPE) = 'INBOUND'
    AND UPPER(A.ACCT_TYPE_NM) = 'PREPAID'
    AND UPPER(A.FULFIL_STAT_CD) = 'SUCCESS'
    AND UCHNL.CHNL_TYPE = '03'
    AND A.RESP_STTS IN ('Accept' , 'Reject')
    AND COALESCE(CCC.INTRC_POINT, 'NA') <> 'Recommend_P2P'
    AND XGY.PKG_CD_X IS NULL /*Exclude Pack X for X Get Y Package*/
    ;

-- SRxxxxxx : Pack X Get Y
SELECT COALESCE(TO_CHAR(A.RTR_CD),'') AS 'RTR/HOL Code'
    ,COALESCE(TO_CHAR(A.SALEAGENTCODE),'') AS 'Sale Code'
    ,COALESCE(TO_CHAR(EMP.USER_NAME),'') AS 'Agent Name'
    ,COALESCE(TO_CHAR(A.USERCODE),'') AS 'OMR User Code'
    ,COALESCE(TO_CHAR(EMP.LOCN_CODE),'') AS 'User Location Code'
    ,COALESCE(TO_CHAR(A.OFFER_CHNL),'') AS 'Group Channel'
    ,COALESCE(TO_CHAR(CCC.INTRCT_CHNL),'') AS 'Channel'
    ,COALESCE(TRIM(CAST((CASE WHEN A.USERCODE = 'ESVDBCMP' THEN 'ESV_DASHBOARD'
                            WHEN A.USERCODE = 'ESVCMP' THEN 'ESV_PACKAGE'
                            WHEN A.USERCODE = 'DTCMP' THEN 'DTACWEB_HOME'
                            WHEN A.USERCODE = 'DTSHCMP' THEN 'DTACWEB_SHELF'
                            WHEN A.USERCODE = 'DTLDPCMP' THEN 'DTACWEB_LDP'
                            ELSE UCHNL.USER_CHNL_DESC END) AS VARCHAR(255))),'') AS 'Sub Channel'
    ,COALESCE(TRIM(CAST(CCC.INTRC_POINT  AS VARCHAR(255))),'') AS 'Shelf Type'
    ,COALESCE(TRIM(CAST(CASE WHEN A.RESP_STTS = 'Accept' THEN 'Take' ELSE 'Not Take' END  AS VARCHAR(255))),'') AS 'Apply Status'
    ,COALESCE(TO_CHAR(A.ACCT_TYPE_NM),'') AS 'Telephone Type'
    ,COALESCE(TO_CHAR(A.ACCT_ID),'') AS 'Account Number'
    ,COALESCE(TO_CHAR(DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN)),'') AS 'Mobile Number'
    ,COALESCE(TO_CHAR(PP.SWON_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Switch On Date'
    ,COALESCE(TRIM(CAST((CASE WHEN PP.SBSCRPN_STAT_CD = 'O' THEN PP.SWOF_DT END) AS VARCHAR(19))),'') AS 'Switch off date'
    ,COALESCE(TO_CHAR(PP.SBSCRPN_STAT_CD),'') AS 'Current subscriber Status'
    ,COALESCE(TO_CHAR(PP.COMP_CD),'') AS 'Company Code'
    ,COALESCE(TO_CHAR(A.PACK_GRP_CD),'') AS 'Current Package Group Code'
    ,COALESCE(TO_CHAR(A.PACK_GRP_NM),'') AS 'Current Package Group Name'
    ,COALESCE(TO_CHAR(CURR_PKG.PACK_CD),'') AS 'Current Package Code'
    ,COALESCE(TO_CHAR(CURR_PKG.PACK_NM),'') AS 'Current Package Name'
    ,COALESCE(TO_CHAR(CURR_PKG.FEE_RATE::DECIMAL(10,2)),'') AS 'Current Package Fee'
    ,COALESCE(TRIM(CAST(NullIf(CCO.PACK_GRP_CD,'NULL') AS VARCHAR(255))),'') AS 'Upsell Package Group Code'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PACK_CD),'') AS 'Upsell Package Code'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PACK_NM),'') AS 'Upsell Package Name'
    ,COALESCE(TO_CHAR(UPSLL_PKG.OFFER_CLASS_NM),'') AS 'Upsell Package Type'
    ,COALESCE(TO_CHAR(UPSLL_PRD.CYCL_TYPE),'-') AS 'Upsell Package type One time/Recurring'
    ,COALESCE(TO_CHAR(UPSLL_PKG.PDTP_NM),'') AS 'Upsell Package Category'
    ,COALESCE(TO_CHAR(A.FEE_RATE::DECIMAL(10,2)),'') AS 'Upsell Package Fee'
    ,COALESCE(TO_CHAR(A.UPSLL_PACK_STRT_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Effective Date Time'
    ,COALESCE(TO_CHAR(A.UPSLL_PACK_END_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package End Date Time'
    ,COALESCE(TO_CHAR(A.RESP_DTTM,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Apply Date Time'
    ,COALESCE(TO_CHAR(A.PKG_END_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Expire Date'
    ,COALESCE(TO_CHAR(A.LAST_CHNGD_BY),'') AS 'Upsell Package Expire by'
    ,COALESCE(TO_CHAR(A.DOM_AVG3_REVN_AMNT::DECIMAL(10,2)),'') AS 'Domestic ARPU avg. 3M'
    ,COALESCE(TO_CHAR(A.RESP_DTTM,'YYYY-MM-DD'),'') AS 'Transaction Date'
    ,COALESCE(TO_CHAR(Current_Timestamp(0),'YYYY-MM-DD HH:MI:SS'),'') AS 'BI Business Date'
    ,CAST(CASE WHEN UPPER(CCC.INTRC_POINT)  LIKE ('%DOWNSELL') THEN 'Downsell' WHEN UPPER(CCC.INTRC_POINT)  LIKE ('DOWNSELL') THEN 'Downsell'
               WHEN UPPER(CCC.INTRC_POINT) LIKE 'DOWNSELL%' THEN 'Downsell-Retention'
               ELSE 'Upsell'
               END AS VARCHAR(50))
    FROM --${TGTVDB}.DAIL_CMPGN_TRNS AS A
	(SELECT * FROM (
	SELECT 
	X.SBSCRPN_ID,
	X.PKG_CD,    
	X.PKG_END_DT  ,
    X.LAST_CHNGD_BY,
    X.EXPR_FLAG,
	FEE.FEE_RATE, 
	A.*,
    ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) AS ROW_NUMB
	FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS Y
	-- INNER JOIN ${TGTVDB}.MAST_X_GET_Y AS XGY
    INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
	ON  Y.PKG_CD = XGY.PKG_CD_Y
	INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS X
	ON  Y.SBSCRPN_ID = X.SBSCRPN_ID
    AND XGY.PKG_CD_X = X.PKG_CD
	AND X.PKG_START_DT BETWEEN CAST(Y.PKG_START_DT AS DATE) - XGY.PRD_DAY_X AND Y.PKG_START_DT
    INNER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS CCO
    ON  X.PKG_CD = CCO.PACK_CD
	INNER JOIN ${TGTVDB}.DAIL_CMPGN_TRNS AS A
    ON  X.SBSCRPN_ID = A.CURR_SBSCRPN_ID
    AND CCO.CMPGN_OFFER_CD = A.CMPGN_OFFER_CD
    AND X.PKG_START_DT BETWEEN A.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND A.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND
    INNER JOIN ${TGTVDB}.MAPP_PACK AS FEE
    ON  Y.PKG_ID = FEE.OFFER_ID
	WHERE Y.PKG_START_DT = DATE'${BUSINESSDATE}' -1
    AND TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') BETWEEN (DATE'${BUSINESSDATE}' -1) - XGY.PRD_DAY_X AND  DATE'${BUSINESSDATE}' -1
    AND UPPER(A.CMPGN_TYPE) = 'INBOUND'
    AND UPPER(A.ACCT_TYPE_NM) = 'PREPAID'
    AND UPPER(A.FULFIL_STAT_CD) = 'SUCCESS'
    AND A.RESP_STTS IN ('Accept' , 'Reject')
	AND Y.CREATE_BY = 'ONLINECBS'
	-- QUALIFY ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) = 1
    ) T 
    WHERE T.ROW_NUMB =1
    ) A
	LEFT OUTER JOIN 
	(
	   SELECT DISTINCT
	     CCC.CONTACT_ID,
	     CCC.CONTACT_DT,
         CCC.CONTACT_DTTM,
	     CCC.SUBR_ID,
	     CCC.INTRC_POINT,
	     CCC.INTRCT_CHNL
	   FROM  ${TGTVDB}.CMP_CMPGN_CONTACT AS CCC
	   INNER JOIN 
	   ( SELECT * FROM (
	     SELECT DISTINCT A.CONTACT_ID 
            ,ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) AS ROW_NUMB
	     FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS Y
	     --INNER JOIN ${TGTVDB}.MAST_X_GET_Y AS XGY
         INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
	     ON  Y.PKG_CD = XGY.PKG_CD_Y
	     INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS X
	     ON  Y.SBSCRPN_ID = X.SBSCRPN_ID
         AND XGY.PKG_CD_X = X.PKG_CD
	     AND X.PKG_START_DT BETWEEN CAST(Y.PKG_START_DT AS DATE) - XGY.PRD_DAY_X AND Y.PKG_START_DT
         INNER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS CCO
         ON  X.PKG_CD = CCO.PACK_CD
	     INNER JOIN ${TGTVDB}.DAIL_CMPGN_TRNS AS A
         ON  X.SBSCRPN_ID = A.CURR_SBSCRPN_ID
         AND CCO.CMPGN_OFFER_CD = A.CMPGN_OFFER_CD
         AND X.PKG_START_DT BETWEEN A.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND A.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND
	     WHERE Y.PKG_START_DT = DATE'${BUSINESSDATE}' -1
         AND TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') BETWEEN (DATE'${BUSINESSDATE}'-1) - XGY.PRD_DAY_X AND  DATE'${BUSINESSDATE}' -1
         AND UPPER(A.CMPGN_TYPE) = 'INBOUND'
         AND UPPER(A.ACCT_TYPE_NM) = 'PREPAID'
         AND UPPER(A.FULFIL_STAT_CD) = 'SUCCESS'
         AND A.RESP_STTS IN ('Accept' , 'Reject')
	     AND Y.CREATE_BY = 'ONLINECBS'
		--  QUALIFY ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) = 1
        ) T 
        WHERE T.ROW_NUMB=1
	
	   ) PKG_X
       ON  CCC.CONTACT_ID  =  PKG_X.CONTACT_ID
       WHERE CCC.CONTACT_DT BETWEEN (DATE'${BUSINESSDATE}' -4)-30 AND DATE'${BUSINESSDATE}' -1
	) AS CCC
     ON CCC.CONTACT_ID = A.CONTACT_ID
	AND CCC.SUBR_ID = A.SUBR_ID
	AND CCC.CONTACT_DTTM = A.CONTACT_DTTM
    --LEFT OUTER JOIN ${TODSDB}.SNP_SBSCRPN_PRP AS PP
    LEFT OUTER JOIN 
	(    
      SELECT 
	       PP.DAY_ID
	      ,PP.SBSCRPN_ID 
	      ,PP.SBSCRPN_STAT_CD
	      ,PP.SWON_DT 
		  ,PP.SWOF_DT
          ,PP.COMP_CD
	  FROM ${TODSDB}.SNP_SBSCRPN_PRP AS PP  
	  INNER JOIN 
	   ( SELECT * FROM (
                      
	     SELECT X.SBSCRPN_ID, A.RESP_DTTM 
            ,ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) As ROW_NUMB
	     FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS Y
	    --  INNER JOIN ${TGTVDB}.MAST_X_GET_Y AS XGY
        INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
	     ON  Y.PKG_CD = XGY.PKG_CD_Y
	     INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS X
	     ON  Y.SBSCRPN_ID = X.SBSCRPN_ID
         AND XGY.PKG_CD_X = X.PKG_CD
	     AND X.PKG_START_DT BETWEEN CAST(Y.PKG_START_DT AS DATE) - XGY.PRD_DAY_X AND Y.PKG_START_DT
         INNER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS CCO
         ON  X.PKG_CD = CCO.PACK_CD
	     INNER JOIN ${TGTVDB}.DAIL_CMPGN_TRNS AS A
         ON  X.SBSCRPN_ID = A.CURR_SBSCRPN_ID
         AND CCO.CMPGN_OFFER_CD = A.CMPGN_OFFER_CD
         AND X.PKG_START_DT BETWEEN A.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND A.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND
	     WHERE Y.PKG_START_DT = DATE'${BUSINESSDATE}' -1
         AND TO_DATE(A.RESP_DTTM::VARCHAR(30), 'YYYY-MM-DD') BETWEEN (DATE'${BUSINESSDATE}' - 1) - XGY.PRD_DAY_X AND  DATE'${BUSINESSDATE}' -1
         AND UPPER(A.CMPGN_TYPE) = 'INBOUND'
         AND UPPER(A.ACCT_TYPE_NM) = 'PREPAID'
         AND UPPER(A.FULFIL_STAT_CD) = 'SUCCESS'
         AND A.RESP_STTS IN ('Accept' , 'Reject')
	     AND Y.CREATE_BY = 'ONLINECBS'
		--  QUALIFY ROW_NUMBER() OVER (PARTITION BY Y.SBSCRPN_ID,Y.PKG_ID,Y.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) = 1
        ) T 
        WHERE T.ROW_NUMB=1
	   ) PKG_X 
	  ON  PKG_X.SBSCRPN_ID = PP.SBSCRPN_ID 
      AND CAST(PKG_X.RESP_DTTM AS DATE) = PP.DAY_ID 
      AND PP.DAY_ID BETWEEN (DATE'${BUSINESSDATE}' -4)-30 AND DATE'${BUSINESSDATE}'  -1
    ) AS PP
    ON A.SBSCRPN_ID = PP.SBSCRPN_ID 
    AND CAST(A.RESP_DTTM AS DATE) = PP.DAY_ID 

    LEFT OUTER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
    ON A.USERCODE = EMP.USER_CODE 
	
    LEFT OUTER JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
    ON EMP.USER_CHNL = UCHNL.USER_CHNL

    LEFT OUTER JOIN ${TGTVDB}.MAPP_PACK AS CURR_PKG
    ON A.CURR_OFFER_ID = CURR_PKG.OFFER_ID

    LEFT OUTER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS CCO
    ON A.CMPGN_OFFER_CD = CCO.CMPGN_OFFER_CD

    LEFT OUTER JOIN (SELECT * FROM (
                    SELECT *
                        ,ROW_NUMBER() Over(PARTITION BY PACK_CD ORDER BY REC_START_DT DESC) As ROW_NUMB
                     FROM ${TGTVDB}.MAPP_PACK
                    --  QUALIFY ROW_NUMBER() Over(PARTITION BY PACK_CD ORDER BY REC_START_DT DESC) = 1
                     ) T 
                    WHERE T.ROW_NUMB=1
                     ) AS UPSLL_PKG
    ON CCO.PACK_CD = UPSLL_PKG.PACK_CD

    LEFT OUTER JOIN (SELECT * FROM (
                    SELECT *
                        ,ROW_NUMBER() Over(PARTITION BY PKG_CD ORDER BY PROD_ID DESC) AS ROW_NUMB
                    FROM ${OLPDB}.DIM_PROD
                    -- QUALIFY ROW_NUMBER() Over(PARTITION BY PKG_CD ORDER BY PROD_ID DESC) = 1
                    ) T 
                    WHERE T.ROW_NUMB=1
                    ) AS UPSLL_PRD
    ON CCO.PACK_CD = UPSLL_PRD.PKG_CD
	
    WHERE UCHNL.CHNL_TYPE = '03'
      AND COALESCE(CCC.INTRC_POINT, 'NA') <> 'Recommend_P2P'
;
