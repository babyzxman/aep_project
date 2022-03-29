/*------------------------------------------------------------------------------
-- Script Name    : Export_OMR_UPSELL_PACK_PP_D.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Kosin Y
-- Created Date   : 2018-10-04
-- Change Log :
-- 2018-10-04 : Kosin Y        : Initiated
-- 2020-05-26 : Sunisa N.      : SRxxxxxx : Pack X get Y - add step for Pack X get Y
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
-- 2020-08-10 : Kosin Y.       : Q111282 : Add Condition OFFER_CHNL ='OMR_BRANDAPP' for CMP (In-Basket)
-- 2021-05-21 : Sunisa N.      : Flexy Project : Modify condition for support DIY package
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
    'Prepaid Domestic ARPU avg. 3M.'         ,
    'Transaction Date'                       ,
    'BI Business Date'
;

--Data
SELECT CAST('' AS VARCHAR(10)) AS 'RTR/HOL Code'
	,CAST('' AS VARCHAR(10)) AS 'Sale Code'
	,COALESCE(TO_CHAR(A.USER_NAME),'') AS 'Agent Name'
	,COALESCE(TO_CHAR(A.CREATE_BY),'') AS 'OMR User Code'
	,COALESCE(TO_CHAR(A.LOCN_CODE),'') AS 'User Location Code'
	,COALESCE(TRIM(CAST('OM' AS VARCHAR(255))),'') AS 'Group Channel'
	,COALESCE(TRIM(CAST('OM' AS VARCHAR(255))),'') AS 'Channel'
	,COALESCE(TO_CHAR(A.USER_CHNL_DESC),'') AS 'Sub Channel'
	-- Subscriber information
	,CAST('' AS VARCHAR(10)) AS 'Shelf Type'
	,CAST('' AS VARCHAR(10)) AS 'Apply Status'
	,COALESCE(TO_CHAR(A.ACCT_TYPE_NM),'') AS 'Telephone Type'
	,COALESCE(TO_CHAR(A.ACCT_ID),'') AS 'Account Number'
	,COALESCE(TO_CHAR(DTPVTB.SECUREACCESS('AlphaNumeric',SSP.MSISDN)),'') AS 'Mobile Number'
	,COALESCE(TO_CHAR(SSP.SWON_DT,'YYYY-MM-DD'),'') AS 'Switch On Date'
	,COALESCE(CAST(CASE WHEN SSP.SBSCRPN_STAT_CD = 'O' THEN TO_DATE(SSP.SWOF_DT::VARCHAR(30), 'YYYY-MM-DD')||'' END  AS VARCHAR(10)),'') AS 'Switch off date'
	,COALESCE(TO_CHAR(SSP.SBSCRPN_STAT_CD),'') AS 'Current subscriber Status'
	,COALESCE(TO_CHAR(SSP.COMP_CD),'') AS 'Company Code'
	-- Current Package -- 
	,CAST('' AS VARCHAR(10)) AS 'Current Package Group Code'
	,CAST('' AS VARCHAR(10)) AS 'Current Package Group Name'
	,COALESCE(TRIM(CAST(SSP.CURR_PKG_CD  AS VARCHAR(255))),'') AS 'Current Package Code'
	,COALESCE(TRIM(CAST(SSP.CURR_PKG_NM  AS VARCHAR(255))),'') AS 'Current Package Name'
 	,COALESCE(TO_CHAR(CURR_MP.FEE_RATE::DECIMAL(18,2)),'') AS 'Current Package Fee'
	-- Upsell Package --
	,COALESCE(TO_CHAR(A.PKG_GRP_CD),'') AS 'Upsell Package Group Code'
	,COALESCE(TO_CHAR(A.PKG_CD),'') AS 'Upsell Package Code'
	,COALESCE(TO_CHAR(A.PKG_NM),'') AS 'Upsell Package Name'
	,COALESCE(TO_CHAR(A.OFFER_CLASS_NM),'') AS 'Upsell Package Type'
	,COALESCE(TO_CHAR(A.CYCL_TYPE),'-') AS 'Upsell Package type One time/Recurring'
	,COALESCE(TO_CHAR(A.PDTP_NM),'') AS 'Upsell Package Category'
	,COALESCE(TO_CHAR(A.FEE_RATE::DECIMAL(18,2)),'') AS 'Upsell Package Fee'
	,COALESCE(TO_CHAR(A.PKG_START_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Effective Date Time'
	,COALESCE(TO_CHAR(A.PKG_END_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package End Date Time'
 	,COALESCE(TO_CHAR(A.CREATE_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Apply Date Time'
 	,COALESCE(TO_CHAR(A.PKG_END_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Expire Date'
	,COALESCE(TO_CHAR(A.LAST_CHNGD_BY),'') AS 'Upsell Package Expire by'
	
 	,COALESCE(TO_CHAR(SNP.AVG3M_DOM_REVN_AMT::DECIMAL(10,2)),'') AS 'Prepaid Domestic ARPU avg. 3M.'
	,COALESCE(TO_CHAR(A.CREATE_DT,'YYYY-MM-DD'),'') AS 'Transaction Date'
    ,COALESCE(TO_CHAR(Current_Timestamp,'YYYY-MM-DD HH:MI:SS'),'') AS 'BI Business Date'
FROM
/*-------- OMR Transaction --------*/
	(
			SELECT
				A.ACCT_ID                       
				,A.SBSCRPN_ID                    
				,A.ACCT_TYPE_NM 
				,A.CREATE_DT
				,A.CREATE_BY
				,A.PKG_ID
				,A.PKG_CD
				,A.PKG_NM
				,A.PKG_GRP_CD
				,A.PKG_GRP_NM 
				,A.PKG_START_DT
				,A.PKG_END_DT
				,A.LAST_CHNGD_BY
				,A.EXPR_FLAG
				,EMP.USER_NAME
				,EMP.LOCN_CODE
				,UCHNL.USER_CHNL_DESC
				,MP.FEE_RATE AS FEE_RATE
				,CAST('' AS VARCHAR(20)) AS CYCL_TYPE 
				,MP.OFFER_CLASS_NM
				,MP.PDTP_NM
			FROM ${TODSDB}.DIM_PKG_MAIN AS A 
			INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
				ON A.CREATE_BY = EMP.USER_CODE 
			INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
				ON EMP.USER_CHNL = UCHNL.USER_CHNL
			INNER JOIN ${TGTVDB}.MAPP_PACK AS MP
				ON A.PKG_ID = MP.OFFER_ID 
			
			WHERE 1=1
			AND A.PKG_START_DT::DATE = DATE '${BUSINESSDATE}' - 1
			AND A.ACCT_TYPE_NM = 'Prepaid'
			AND Abs(CAST(A.PKG_START_DT AS DATE) -  CAST(A.CREATE_DT AS DATE)) <= 31
			AND  UCHNL.CHNL_TYPE = '03'

			
			UNION ALL

			SELECT
				 A.ACCT_ID                       
				,A.SBSCRPN_ID                    
				,A.ACCT_TYPE_NM 
				,A.CREATE_DT
				,A.CREATE_BY
				,A.PKG_ID
				,A.PKG_CD
				,A.PKG_NM
				,A.PKG_GRP_CD
				,A.PKG_GRP_NM 
				,A.PKG_START_DT
				,A.PKG_END_DT
				,A.LAST_CHNGD_BY
				,A.EXPR_FLAG
				,EMP.USER_NAME
				,EMP.LOCN_CODE
				,UCHNL.USER_CHNL_DESC
				--,MP.FEE_RATE AS FEE_RATE
                                ,CASE WHEN A.PKG_SNRO_ID >0 THEN DIM.PKG_FEE_INCL_VAT ELSE MP.FEE_RATE END AS FEE_RATE
				,DIM.CYCL_TYPE 
				,MP.OFFER_CLASS_NM
				,MP.PDTP_NM
			FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS A 
			INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
				ON A.CREATE_BY = EMP.USER_CODE 
			INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
				ON EMP.USER_CHNL = UCHNL.USER_CHNL
			INNER JOIN ${TGTVDB}.MAPP_PACK AS MP
				ON A.PKG_ID = MP.OFFER_ID
			--INNER JOIN ${OLPDB}.DIM_PROD AS DIM
                        INNER JOIN ${OLPDB}.DIM_PROD_DIY AS DIM
				ON MP.PROD_ID = DIM.PROD_ID 
                               AND A.PKG_SNRO_ID = DIM.PKG_SNRO_ID
			LEFT JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
			    ON A.PKG_CD = XGY.PKG_CD_X
			
			WHERE 1=1
			AND A.PKG_START_DT::DATE = DATE'${BUSINESSDATE}' - 1
			AND A.ACCT_TYPE_NM = 'Prepaid'
			AND A.PKG_CLASS_CD IN ('20')
			AND Abs(CAST(A.PKG_START_DT AS DATE) -  CAST(A.CREATE_DT AS DATE)) <= 31
			AND UCHNL.CHNL_TYPE = '03'
			AND MP.FEE_RATE > 0 
			AND XGY.PKG_CD_X IS NULL /*Exclude Pack X for X Get Y Package*/
			
	) AS A 
/*-------- profile --------*/
	LEFT JOIN  (
				SELECT 
					SSP.DAY_ID
					,SSP.SBSCRPN_ID
					-- ,AM.ACCS_METH_VAL AS MSISDN
					,AM.MSISDN
					,SSP.SWON_DT
					,SSP.SBSCRPN_STAT_CD 
					,DSP.SWOF_DT
					,DSP.SBSCRPN_LAST_SSPND_CD
					,DSP.SBSCRPN_LAST_SSPND_DT
					,SSP.CURR_PKG_ID
					,SSP.CURR_PKG_CD                   
					,SSP.CURR_PKG_NM    
					-- ,DCT.CO_TYPE_SRC_CD AS COMP_CD
					,SSP.COMP_CD    
				FROM
					(
									SELECT DISTINCT
											A.SBSCRPN_ID
											,CAST(A.CREATE_DT AS DATE) AS CREATE_DT
									FROM ${TODSDB}.DIM_PKG_MAIN AS A 
									INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
										ON A.CREATE_BY = EMP.USER_CODE 
									INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
										ON EMP.USER_CHNL = UCHNL.USER_CHNL 
									WHERE 1=1
									AND A.PKG_START_DT::DATE = DATE '${BUSINESSDATE}'  - 1
									AND A.ACCT_TYPE_NM = 'Prepaid'
									AND Abs(CAST(A.PKG_START_DT AS DATE) -  CAST(A.CREATE_DT AS DATE)) <= 31
									AND  UCHNL.CHNL_TYPE = '03' 

									UNION 
									
									SELECT DISTINCT
											A.SBSCRPN_ID
											,CAST(A.CREATE_DT AS DATE) AS CREATE_DT
									FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS A 
									INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
										ON A.CREATE_BY = EMP.USER_CODE 
									INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
										ON EMP.USER_CHNL = UCHNL.USER_CHNL
									INNER JOIN ${TGTVDB}.MAPP_PACK AS MP
										ON A.PKG_ID = MP.OFFER_ID 
									WHERE 1=1
									AND A.PKG_START_DT::DATE = DATE '${BUSINESSDATE}'  - 1
									AND A.ACCT_TYPE_NM = 'Prepaid'
									AND A.PKG_CLASS_CD IN ('20','30')
									AND Abs(CAST(A.PKG_START_DT AS DATE) -  CAST(A.CREATE_DT AS DATE)) <= 31
									AND  UCHNL.CHNL_TYPE = '03'
									AND MP.FEE_RATE > 0 

					) AS A
					INNER JOIN ${TODSDB}.SNP_SBSCRPN_PRP AS SSP
						ON A.SBSCRPN_ID = SSP.SBSCRPN_ID
						AND A.CREATE_DT = SSP.DAY_ID
						AND SSP.DAY_ID::DATE BETWEEN DATE '${BUSINESSDATE}'  - 32 AND DATE '${BUSINESSDATE}'  - 1
					-- INNER JOIN ${DB_TRG}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS S
					-- 	ON SSP.SBSCRPN_ID = S.SBSCRPN_ID
					LEFT JOIN ${TODSDB}.DIM_SBSCRPN_PRP AS DSP
						ON SSP.SBSCRPN_ID = DSP.SBSCRPN_ID
--					LEFT JOIN ${TXVDB}.ACCS_METH_SBSCRPN_HIST AS AMSH
--						ON A.SBSCRPN_ID = AMSH.SBSCRPN_ID
--						AND A.CREATE_DT BETWEEN AMSH.REC_START_DT AND AMSH.REC_END_DT 
--					LEFT JOIN ${TXVDB}.ACCS_METH AS AM
                    LEFT JOIN ${TXVDB}.SBSCRPN_LOGIC AS AM
--				  		ON AMSH.ACCS_METH_ID  = AM.ACCS_METH_ID
                        ON SSP.SBSCRPN_ID  = AM.CURR_SBSCRPN_ID
--						AND AM.ACCS_METH_TYPE_CD = 0 --'TEL'
					-- LEFT JOIN ${TXVDB}.ACCT AS ACCT
					-- 	ON SSP.ACCT_ID = ACCT.ACCT_ID
					-- LEFT JOIN ${TGTVDB}.DIM_CO_TYPE  AS DCT
					-- 	ON ACCT.ISSU_ORG_PARTY_ID = DCT.CO_TYPE_CD
	) AS SSP
		ON A.SBSCRPN_ID  = SSP.SBSCRPN_ID 
		AND  CAST(A.CREATE_DT AS DATE) = SSP.DAY_ID
        
	LEFT JOIN ${TGTVDB}.MAPP_PACK AS CURR_MP
    		ON SSP.CURR_PKG_ID = CURR_MP.OFFER_ID
 
/*-------- upsell inside the basket --------*/
 LEFT JOIN (
	SELECT DISTINCT
		A.CURR_SBSCRPN_ID AS SBSCRPN_ID
		,A.UPSLL_PACK_STRT_DTTM
		,B.PACK_CD AS PKG_CD 
	FROM ${TGTVDB}.DAIL_CMPGN_TRNS AS A
	INNER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS B
	    ON A.CMPGN_OFFER_CD = B.CMPGN_OFFER_CD
	INNER JOIN ${TGTVDB}.CMP_CMPGN_CONTACT AS CCC
	    ON CCC.CONTACT_ID = A.CONTACT_ID 
	    AND CCC.SUBR_ID = A.SUBR_ID
	    AND CCC.CONTACT_DTTM = A.CONTACT_DTTM 
	    AND CCC.CONTACT_DTTM::DATE BETWEEN (DATE'${BUSINESSDATE}' -4) AND DATE'${BUSINESSDATE}' -1
	INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
	    ON EMP.USER_CODE = A.USERCODE
	INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
	    ON EMP.USER_CHNL = UCHNL.USER_CHNL
	
	WHERE 1=1
	AND Upper(A.CMPGN_TYPE) = 'INBOUND'
	--AND Upper(A.OFFER_CHNL) IN ('CRM','UMB','OMR','OMR_BRANDAPP')
	AND UCHNL.CHNL_TYPE = '03'
	AND Upper(A.ACCT_TYPE_NM) = 'PREPAID' 
	AND Upper(A.RESP_STTS) = 'ACCEPT'
	AND A.UPSLL_PACK_STRT_DTTM::DATE = DATE '${BUSINESSDATE}' - 1
	AND COALESCE(CCC.INTRC_POINT, 'NA') <> 'Recommend_P2P'
) AS CMP
	ON A.SBSCRPN_ID = CMP.SBSCRPN_ID 
	AND A.PKG_START_DT BETWEEN CMP.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND CMP.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND 
	AND A.PKG_CD = CMP.PKG_CD
	
LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
	ON A.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT JOIN ${OLPDB}.SNP_MNTH_SUBR_PROFL AS SNP
	ON SL.SUBR_ID = SNP.SUBR_ID
	AND SNP.ACCT_TYPE_CD = '0'
	AND SNP.SUBR_PROFL_TYPE = 'EOM'
	-- AND SNP.DT = Add_Months(TO_DATE(('${BUSINESSDATE}'::DATE - 1)::VARCHAR(30) , 'YYYY-MM')||'-01' , 0)  -1
	AND SNP.DT::DATE = DATE_TRUNC('MONTH', DATE '${BUSINESSDATE}' - 1) - 1

WHERE CMP.SBSCRPN_ID  IS NULL ;

-- SRxxxxxx : Pack X Get Y
SELECT CAST('' AS VARCHAR(10)) AS 'RTR/HOL Code'
	,CAST('' AS VARCHAR(10)) AS 'Sale Code'
	,COALESCE(TO_CHAR(A.USER_NAME),'') AS 'Agent Name'
	,COALESCE(TO_CHAR(A.CREATE_BY),'') AS 'OMR User Code'
	,COALESCE(TO_CHAR(A.LOCN_CODE),'') AS 'User Location Code'
	,COALESCE(TRIM(CAST('OM' AS VARCHAR(255))),'') AS 'Group Channel'
	,COALESCE(TRIM(CAST('OM' AS VARCHAR(255))),'') AS 'Channel'
	,COALESCE(TO_CHAR(A.USER_CHNL_DESC),'') AS 'Sub Channel'
	-- Subscriber information
	,CAST('' AS VARCHAR(10)) AS 'Shelf Type'
	,CAST('' AS VARCHAR(10)) AS 'Apply Status'
	,COALESCE(TO_CHAR(A.ACCT_TYPE_NM),'') AS 'Telephone Type'
	,COALESCE(TO_CHAR(A.ACCT_ID),'') AS 'Account Number'
,COALESCE(TO_CHAR(DTPVTB.SECUREACCESS('AlphaNumeric',SSP.MSISDN)),'') AS 'Mobile Number'
	,COALESCE(TO_CHAR(SSP.SWON_DT,'YYYY-MM-DD'),'') AS 'Switch On Date'
	,COALESCE(CAST(CASE WHEN SSP.SBSCRPN_STAT_CD = 'O' THEN TO_DATE(SSP.SWOF_DT::VARCHAR(30), 'YYYY-MM-DD')||'' END  AS VARCHAR(10)),'') AS 'Switch off date'
	,COALESCE(TO_CHAR(SSP.SBSCRPN_STAT_CD),'') AS 'Current subscriber Status'
	,COALESCE(TO_CHAR(SSP.COMP_CD),'') AS 'Company Code'
	-- Current Package -- 
	,CAST('' AS VARCHAR(10)) AS 'Current Package Group Code'
	,CAST('' AS VARCHAR(10)) AS 'Current Package Group Name'
	,COALESCE(TRIM(CAST(SSP.CURR_PKG_CD  AS VARCHAR(255))),'') AS 'Current Package Code'
	,COALESCE(TRIM(CAST(SSP.CURR_PKG_NM  AS VARCHAR(255))),'') AS 'Current Package Name'
 	,COALESCE(TO_CHAR(CURR_MP.FEE_RATE::DECIMAL(18,2)),'') AS 'Current Package Fee'
	-- Upsell Package --
	,COALESCE(TO_CHAR(A.PKG_GRP_CD),'') AS 'Upsell Package Group Code'
	,COALESCE(TO_CHAR(A.PKG_CD),'') AS 'Upsell Package Code'
	,COALESCE(TO_CHAR(A.PKG_NM),'') AS 'Upsell Package Name'
	,COALESCE(TO_CHAR(A.OFFER_CLASS_NM),'') AS 'Upsell Package Type'
	,COALESCE(TO_CHAR(A.CYCL_TYPE),'-') AS 'Upsell Package type One time/Recurring'
	,COALESCE(TO_CHAR(A.PDTP_NM),'') AS 'Upsell Package Category'
	,COALESCE(TO_CHAR(A.FEE_RATE::DECIMAL(18,2)),'') AS 'Upsell Package Fee'
	,COALESCE(TO_CHAR(A.PKG_START_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Effective Date Time'
	,COALESCE(TO_CHAR(A.PKG_END_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package End Date Time'
 	,COALESCE(TO_CHAR(A.CREATE_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Apply Date Time'
 	,COALESCE(TO_CHAR(A.PKG_END_DT,'YYYY-MM-DD HH:MI:SS'),'') AS 'Upsell Package Expire Date'
	,COALESCE(TO_CHAR(A.LAST_CHNGD_BY),'') AS 'Upsell Package Expire by'
	
 	,COALESCE(TO_CHAR(SNP.AVG3M_DOM_REVN_AMT::DECIMAL(10,2)),'') AS 'Prepaid Domestic ARPU avg. 3M.'
	,COALESCE(TO_CHAR(A.CREATE_DT,'YYYY-MM-DD'),'') AS 'Transaction Date'
    ,COALESCE(TO_CHAR(Current_Timestamp,'YYYY-MM-DD HH:MI:SS'),'') AS 'BI Business Date'
FROM
/*-------- OMR Transaction --------*/
	(
		SELECT *
		FROM (
			SELECT
				 X.ACCT_ID                       
				,X.SBSCRPN_ID                    
				,X.ACCT_TYPE_NM 
				,X.CREATE_DT
				,X.CREATE_BY
				,X.PKG_ID
				,X.PKG_CD
				,X.PKG_NM
				,X.PKG_GRP_CD
				,X.PKG_GRP_NM 
				,X.PKG_START_DT
				,X.PKG_END_DT
				,X.LAST_CHNGD_BY
				,X.EXPR_FLAG
				,EMP.USER_NAME
				,EMP.LOCN_CODE
				,UCHNL.USER_CHNL_DESC
				--,FEE.FEE_RATE  
                                ,CASE WHEN X.PKG_SNRO_ID >0 THEN DIM.PKG_FEE_INCL_VAT ELSE FEE.FEE_RATE END AS FEE_RATE
				,DIM.CYCL_TYPE 
				,MP.OFFER_CLASS_NM
				,MP.PDTP_NM
				,ROW_NUMBER() OVER (PARTITION BY X.SBSCRPN_ID,X.PKG_ID,X.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) AS ROW_NUMB
			FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS Y
			INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
			    ON Y.PKG_CD = XGY.PKG_CD_Y
		        INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS X
			    ON Y.SBSCRPN_ID = X.SBSCRPN_ID
			   AND XGY.PKG_CD_X = X.PKG_CD
			   AND X.PKG_START_DT BETWEEN CAST(Y.PKG_START_DT AS DATE) - XGY.PRD_DAY_X  AND Y.PKG_START_DT
			INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
				ON X.CREATE_BY = EMP.USER_CODE 
			INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
				ON EMP.USER_CHNL = UCHNL.USER_CHNL
			INNER JOIN ${TGTVDB}.MAPP_PACK AS MP
				ON X.PKG_ID = MP.OFFER_ID
			--INNER JOIN ${OLPDB}.DIM_PROD AS DIM
                        INNER JOIN ${OLPDB}.DIM_PROD_DIY AS DIM
                                ON MP.PROD_ID = DIM.PROD_ID
                               AND X.PKG_SNRO_ID = DIM.PKG_SNRO_ID
			INNER JOIN ${TGTVDB}.MAPP_PACK AS FEE
				ON Y.PKG_ID = FEE.OFFER_ID
			WHERE 1=1
			AND Y.PKG_START_DT::DATE = DATE'${BUSINESSDATE}' - 1
			AND Y.ACCT_TYPE_NM = 'Prepaid'
			AND Y.PKG_CLASS_CD IN ('20')
			AND ABS(CAST(Y.PKG_START_DT AS DATE) -  CAST(Y.CREATE_DT AS DATE)) <= 31
			AND UCHNL.CHNL_TYPE = '03'
			AND FEE.FEE_RATE > 0
			AND Y.CREATE_BY = 'ONLINECBS'
		    -- QUALIFY ROW_NUMBER() OVER (PARTITION BY X.SBSCRPN_ID,X.PKG_ID,X.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) = 1
		) T
		WHERE T.ROW_NUMB=1			
			
	) AS A 
/*-------- profile --------*/
	LEFT JOIN  (
				SELECT 
					 SSP.DAY_ID
					,SSP.SBSCRPN_ID
					-- ,AM.ACCS_METH_VAL AS MSISDN
					,AM.MSISDN
					,SSP.SWON_DT
					,SSP.SBSCRPN_STAT_CD 
					,DSP.SWOF_DT
					,DSP.SBSCRPN_LAST_SSPND_CD
					,DSP.SBSCRPN_LAST_SSPND_DT
					,SSP.CURR_PKG_ID
					,SSP.CURR_PKG_CD                   
					,SSP.CURR_PKG_NM    
					-- ,DCT.CO_TYPE_SRC_CD AS COMP_CD
					,SSP.COMP_CD    
				FROM
					(
								SELECT *
								FROM (						
									
									SELECT DISTINCT
											X.SBSCRPN_ID
											,CAST(X.CREATE_DT AS DATE) AS CREATE_DT
											,ROW_NUMBER() OVER (PARTITION BY X.SBSCRPN_ID,X.PKG_ID,X.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) AS ROW_NUMB
			                        FROM ${TODSDB}.DIM_PKG_SPLMNTRY AS Y
			                        INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
			                            ON Y.PKG_CD = XGY.PKG_CD_Y
		                            INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY AS X
			                            ON Y.SBSCRPN_ID = X.SBSCRPN_ID
			                           AND XGY.PKG_CD_X = X.PKG_CD
			                           AND X.PKG_START_DT BETWEEN CAST(Y.PKG_START_DT AS DATE) - XGY.PRD_DAY_X AND Y.PKG_START_DT
			                        INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
			                        	ON X.CREATE_BY = EMP.USER_CODE 
			                        INNER  JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
			                        	ON EMP.USER_CHNL = UCHNL.USER_CHNL
			                        INNER JOIN ${TGTVDB}.MAPP_PACK AS FEE
			                        	ON Y.PKG_ID = FEE.OFFER_ID
			                        WHERE 1=1
			                        AND Y.PKG_START_DT::DATE = DATE'${BUSINESSDATE}' - 1
			                        AND Y.ACCT_TYPE_NM = 'Prepaid'
			                        AND Y.PKG_CLASS_CD IN ('20','30')
			                        AND ABS(CAST(Y.PKG_START_DT AS DATE) -  CAST(Y.CREATE_DT AS DATE)) <= 31
			                        AND UCHNL.CHNL_TYPE = '03'
			                        AND FEE.FEE_RATE > 0
			                        AND Y.CREATE_BY = 'ONLINECBS'
		                            --QUALIFY ROW_NUMBER() OVER (PARTITION BY X.SBSCRPN_ID,X.PKG_ID,X.PKG_START_DT ORDER BY ABS((X.PKG_START_DT - Y.PKG_START_DT ) DAY(4) TO SECOND ) ASC) = 1
								) T
								WHERE T.ROW_NUMB=1							
					) AS A
					INNER JOIN ${TODSDB}.SNP_SBSCRPN_PRP AS SSP
						ON A.SBSCRPN_ID = SSP.SBSCRPN_ID
						AND A.CREATE_DT = SSP.DAY_ID
						AND SSP.DAY_ID::DATE BETWEEN DATE '${BUSINESSDATE}'  - 30 AND DATE '${BUSINESSDATE}'  - 1
					-- INNER JOIN ${DB_TRG}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS S
					-- 	ON SSP.SBSCRPN_ID = S.SBSCRPN_ID
					LEFT JOIN ${TODSDB}.DIM_SBSCRPN_PRP AS DSP
						ON SSP.SBSCRPN_ID = DSP.SBSCRPN_ID
--					LEFT JOIN ${TXVDB}.ACCS_METH_SBSCRPN_HIST AS AMSH
--						ON A.SBSCRPN_ID = AMSH.SBSCRPN_ID
--						AND A.CREATE_DT BETWEEN AMSH.REC_START_DT AND AMSH.REC_END_DT 
--					LEFT JOIN ${TXVDB}.ACCS_METH AS AM
                    LEFT JOIN ${TXVDB}.SBSCRPN_LOGIC AS AM
--				  		ON AMSH.ACCS_METH_ID  = AM.ACCS_METH_ID
                        ON SSP.SBSCRPN_ID  = AM.CURR_SBSCRPN_ID
--						AND AM.ACCS_METH_TYPE_CD = 0 --'TEL'
					-- LEFT JOIN ${TXVDB}.ACCT AS ACCT
					-- 	ON SSP.ACCT_ID = ACCT.ACCT_ID
					-- LEFT JOIN ${TGTVDB}.DIM_CO_TYPE  AS DCT
					-- 	ON ACCT.ISSU_ORG_PARTY_ID = DCT.CO_TYPE_CD
	) AS SSP
		ON A.SBSCRPN_ID  = SSP.SBSCRPN_ID 
		AND  CAST(A.CREATE_DT AS DATE) = SSP.DAY_ID
        
	LEFT JOIN ${TGTVDB}.MAPP_PACK AS CURR_MP
    		ON SSP.CURR_PKG_ID = CURR_MP.OFFER_ID
 
/*-------- upsell inside the basket --------*/
 LEFT JOIN (
	SELECT DISTINCT
		 A.CURR_SBSCRPN_ID AS SBSCRPN_ID
		,A.UPSLL_PACK_STRT_DTTM
		,B.PACK_CD AS PKG_CD 
	FROM ${TGTVDB}.DAIL_CMPGN_TRNS AS A
	INNER JOIN ${TGTVDB}.CMP_CMPGN_OFFER AS B
	    ON A.CMPGN_OFFER_CD = B.CMPGN_OFFER_CD
	INNER JOIN ${DB_BASE}.DEF_MAST_X_GET_Y AS XGY
	    ON B.PACK_CD = XGY.PKG_CD_X
	INNER JOIN ${TGTVDB}.CMP_CMPGN_CONTACT AS CCC
	    ON  CCC.CONTACT_ID = A.CONTACT_ID 
	    AND CCC.SUBR_ID = A.SUBR_ID
	    AND CCC.CONTACT_DTTM = A.CONTACT_DTTM 
	    AND CCC.CONTACT_DTTM::DATE BETWEEN (DATE'${BUSINESSDATE}' -4) - XGY.PRD_DAY_X AND DATE'${BUSINESSDATE}' -1
	INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER AS EMP
	    ON EMP.USER_CODE = A.USERCODE
	INNER JOIN ${TGTVDB}.ODS_CCB_SC_USER_CHNL AS UCHNL
	    ON EMP.USER_CHNL = UCHNL.USER_CHNL
	WHERE 1=1
	AND UPPER(A.CMPGN_TYPE) = 'INBOUND'
	--AND UPPER(A.OFFER_CHNL) IN ('CRM','UMB','OMR','OMR_BRANDAPP')
	AND UCHNL.CHNL_TYPE = '03'
	AND UPPER(A.ACCT_TYPE_NM) = 'PREPAID' 
	AND UPPER(A.RESP_STTS) = 'ACCEPT'
	AND A.UPSLL_PACK_STRT_DTTM::DATE BETWEEN (DATE'${BUSINESSDATE}' - 1) - XGY.PRD_DAY_X AND DATE '${BUSINESSDATE}'  - 1
	AND COALESCE(CCC.INTRC_POINT, 'NA') <> 'Recommend_P2P'
) AS CMP
	ON  A.SBSCRPN_ID = CMP.SBSCRPN_ID 
	AND A.PKG_START_DT BETWEEN CMP.UPSLL_PACK_STRT_DTTM - INTERVAL '5' SECOND  AND CMP.UPSLL_PACK_STRT_DTTM + INTERVAL '5' SECOND 
	AND A.PKG_CD  = CMP.PKG_CD
	
LEFT JOIN ${OLPDB}.SBSCRPN_LOGIC AS SL
	ON A.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT JOIN ${OLPDB}.SNP_MNTH_SUBR_PROFL AS SNP
	ON SL.SUBR_ID = SNP.SUBR_ID
	AND SNP.ACCT_TYPE_CD = '0'
	AND SNP.SUBR_PROFL_TYPE = 'EOM'
	-- AND SNP.DT = ADD_MONTHS(TO_DATE((BUSINESSDATE::DATE -1)::VARCHAR(30) , 'YYYY-MM')||'-01' , 0)  -1
	AND SNP.DT::DATE = DATE_TRUNC('MONTH', DATE '${BUSINESSDATE}' - 1) - 1

WHERE CMP.SBSCRPN_ID  IS NULL ;
