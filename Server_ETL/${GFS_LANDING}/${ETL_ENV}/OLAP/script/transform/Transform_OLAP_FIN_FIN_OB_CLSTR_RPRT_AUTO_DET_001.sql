/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_OB_CLSTR_RPRT_AUTO_DET_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_OB_CLSTR_RPRT_AUTO_DET
#  Team          :  BI
#  Developer     :  Kosin Yodped
#  SA            :  Gun Thep-injai
#  Description   :  For Load data into table OB_CLSTR_RPRT_AUTO_DET for Cluster Project
#                   (Report Revenue, Refill, GrossAdd, Churn for Management)
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for load table OB_CLSTR_RPRT_AUTO_DET
#  Target Table  :  DTPVTA.OB_CLSTR_RPRT_AUTO_DET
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.        2020-10-15         Initial Version
#  1.1       Kanokwan R.      2021-11-04         Modify condition of postpaid van [Move Postpaid VAN to Direct Sale] - column CHNL
#  2.0       Nattawut K.      2024-10-24         TPM240500005 TMN Proserm Improvement
#  ---------------------------------------------------------------------
######################################################################## */ 

-----------------------------------------------------------------------------------
-- Step 1 : Delete data from Target Table
-----------------------------------------------------------------------------------
TRUNCATE TABLE ${DB_AGG}.OB_CLSTR_RPRT_AUTO_DET  ;


-----------------------------------------------------------------------------------
-- Step 1.1 : Create Temp Table Master Channel for Perpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_PP ON COMMIT PRESERVE ROWS AS 
(
	SELECT CAST('a) Retail Sales' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('b) Direct Sales' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('c) FOFO' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('d) dtac Hall' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('e) COCO' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('f) dtac Express' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('g) Whole Sales' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('h) Modern Trade' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('i) Key Account' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('j) Others' AS VARCHAR(20)) AS CHNL
)
SEGMENTED BY hash(CHNL) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 1.2 : Create Temp Table Master Channel for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_PO ON COMMIT PRESERVE ROWS AS 
(
	SELECT CAST('a) FOFO' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('b) dtac Hall' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('c) COCO' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('d) dtac Express' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('e) Blue Shop' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('f) Postpaid VAN' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('g) Key Account' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('h) Modern Trade' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('i) SME' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('j) Corp' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('k) Corp M2M' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('l) Call center' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('m) Digital' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('n) SelfService' AS VARCHAR(20)) AS CHNL

	UNION ALL

	SELECT CAST('o) Others' AS VARCHAR(20)) AS CHNL
)
SEGMENTED BY hash(CHNL) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 1.3 : Create Temp Table Master Refill
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_RFLL ON COMMIT PRESERVE ROWS AS 
(
	SELECT CAST('a) Retail Sales' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('b) Direct Sales' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('c) Branded' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('d) Whole Sales' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('e) Modern Trade' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('f) Key Account' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('g) Financial Service' AS VARCHAR(20)) AS SUB_CHNL

	UNION ALL

	SELECT CAST('h) Others' AS VARCHAR(20)) AS SUB_CHNL
)
SEGMENTED BY hash(SUB_CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_DIM_DEF_CLSTR_MAST ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		*
	FROM  ${DB_ODS}.DIM_DEF_CLSTR_MAST 
	WHERE FILE_DATE = DATE'${DATE_DATE}'
)
SEGMENTED BY hash(PROVINCE_CD, AMPHUR_CD, TUMBON_CD) ALL NODES;

-----------------------------------------------------------------------------------
-- Step 1.4 : Create Temp Table Master Channel Custer for Perpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_CLSTR_PP ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		PROVINCE_CD
		,AMPHUR_CD
		,TUMBON_CD
		,CHNL 
	FROM(
		SELECT  CLSTR.PROVINCE_CD
			   ,CLSTR.AMPHUR_CD
			   ,CLSTR.TUMBON_CD
			   ,MAST_CHNL.CHNL
			   ,ROW_NUMBER() OVER(PARTITION BY  MAST_CHNL.CHNL,CLSTR.PROVINCE_CD ORDER BY AMPHUR_CD) AS RN
		FROM VOL_MAST_CHNL_PP AS MAST_CHNL
		CROSS JOIN VOL_DIM_DEF_CLSTR_MAST AS CLSTR
		
		GROUP BY 1,2,3,4 ) AS TT
	WHERE TT.RN=1
)
SEGMENTED BY hash(CHNL) ALL NODES;


	

-----------------------------------------------------------------------------------
-- Step 1.5 : Create Temp Table Master Channel Custer for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_CLSTR_PO ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		PROVINCE_CD
		,AMPHUR_CD
		,TUMBON_CD
		,CHNL 
	FROM (
		SELECT  CLSTR.PROVINCE_CD
			   ,CLSTR.AMPHUR_CD
			   ,CLSTR.TUMBON_CD
			   ,MAST_CHNL.CHNL
			   ,ROW_NUMBER() OVER(PARTITION BY  MAST_CHNL.CHNL,CLSTR.PROVINCE_CD ORDER BY AMPHUR_CD) AS RN
		FROM VOL_MAST_CHNL_PO AS MAST_CHNL
		CROSS JOIN VOL_DIM_DEF_CLSTR_MAST AS CLSTR
		GROUP BY 1,2,3,4
	) AS TT
	WHERE TT.RN=1
)
SEGMENTED BY hash(CHNL) ALL NODES;




-----------------------------------------------------------------------------------
-- Step 1.5 : Create Temp Table Master Channel Custer for Refill
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAST_CHNL_CLSTR_RFLL ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		PROVINCE_CD
		,AMPHUR_CD
		,TUMBON_CD
		,SUB_CHNL 
	FROM (
		SELECT  CLSTR.PROVINCE_CD
			   ,CLSTR.AMPHUR_CD
			   ,CLSTR.TUMBON_CD
			   ,MAST_CHNL.SUB_CHNL
			   ,ROW_NUMBER() OVER(PARTITION BY  MAST_CHNL.SUB_CHNL,CLSTR.PROVINCE_CD ORDER BY AMPHUR_CD) AS RN
		FROM VOL_MAST_CHNL_RFLL AS MAST_CHNL
		CROSS JOIN VOL_DIM_DEF_CLSTR_MAST AS CLSTR
		GROUP BY 1,2,3,4
	) AS TT
	WHERE TT.RN=1
)
SEGMENTED BY hash(SUB_CHNL) ALL NODES;




-----------------------------------------------------------------------------------
-- Step 1.6 : Create Temp Table Master Region Item for Perpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_CLSTR_MAST_PP  ON COMMIT PRESERVE ROWS AS 
(
	SELECT ZONE_EN, CLSTR_CD, PROVINCE_CD, AMPHUR_CD, TUMBON_CD ,CLSTR_NM, PROVINCE_EN, AMPHUR_EN
	FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
	WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
	AND ACCT_TYPE_CD = 0
)
SEGMENTED BY hash(PROVINCE_CD, AMPHUR_CD, TUMBON_CD) ALL NODES;



-----------------------------------------------------------------------------------
-- Step 1.7 : Create Temp Table Master Region Item for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_CLSTR_MAST_PO  ON COMMIT PRESERVE ROWS AS 
(
	SELECT ZONE_EN, CLSTR_CD, PROVINCE_CD, AMPHUR_CD, TUMBON_CD ,CLSTR_NM AS CLSTR_NM, PROVINCE_EN, AMPHUR_EN
	FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
	WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
	AND ACCT_TYPE_CD = 1
)
SEGMENTED BY hash(PROVINCE_CD, AMPHUR_CD, TUMBON_CD) ALL NODES;



-----------------------------------------------------------------------------------
-- Step 1.8 : Create Temp Table Master Zone Item for Prepaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_ZONE_PP  ON COMMIT PRESERVE ROWS AS 
(
	SELECT ZONE_EN AS MAP_ZONE_EN,
	--------------Revise prepaid zone name and sorting----------------------------	   
		   CASE WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-EAST'  THEN 2
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-WEST'  THEN 3
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'CW'        THEN 4
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'E'         THEN 5
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'N'         THEN 6
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-1'      THEN 7
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-2'      THEN 8
				WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'S'         THEN 9
				ELSE 99
		   END AS ZONE_ITEM
	FROM (SELECT DISTINCT ZONE_EN FROM VOL_CLSTR_MAST_PP) CLSTR_MAST
)
SEGMENTED BY hash(MAP_ZONE_EN) ALL NODES;



-----------------------------------------------------------------------------------
-- Step 1.9 : Create Temp Table Master Zone Item for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_ZONE_PO  ON COMMIT PRESERVE ROWS AS 
(
SELECT ZONE_EN AS MAP_ZONE_EN,
	   CASE WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-EAST'  THEN 2
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-WEST'  THEN 3
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'CW'        THEN 4
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'E'         THEN 5
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'N'         THEN 6
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-1'      THEN 7
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-2'      THEN 8
            WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'S'         THEN 9
            ELSE 99
       END AS ZONE_ITEM
FROM (SELECT DISTINCT ZONE_EN FROM VOL_CLSTR_MAST_PO) CLSTR_MAST
)
SEGMENTED BY hash(MAP_ZONE_EN) ALL NODES;



-----------------------------------------------------------------------------------
-- Step 2.0 : Create Temp Table Gross Add and Churn By Channel for Perpaid
-----------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PP_CUR ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		  NET_ADD.PROVNC_CD
		 ,NET_ADD.AMPHUR_CD
		 ,NET_ADD.TMBN_CD
		 ,CASE WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO' THEN 'c) FOFO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall'  THEN 'd) dtac Hall'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'e) COCO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'f) dtac Express'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'g) Whole Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'i) Key Account'
			   ELSE 'j) Others'
		  END AS CHNL
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) AS GROSSADD
		 
		 --prepaid Gross add include po2pp
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PO2PP),0) AS GROSSADD_INCL_PO2PP
	 
		 ,IFNULL(SUM(NET_ADD.INACT_SUB_PRE),0) + IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PP2PO),0) - IFNULL(SUM(NET_ADD.REACT_PRE),0)
		   + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) - IFNULL(SUM(NET_ADD.INACT_OUT_PRE),0) AS CHURN
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
		 ,IFNULL(SUM(NET_ADD.PORT_IN),0)AS PORT_IN
		 ,IFNULL(SUM(NET_ADD.PO2PP),0)AS PO2PP
	 FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD
	 LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
	 WHERE  DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
	 AND   NET_ADD.ACCT_TYPE_CD = 0
	 GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PP_PREV ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		  NET_ADD.PROVNC_CD
		 ,NET_ADD.AMPHUR_CD
		 ,NET_ADD.TMBN_CD
		 ,CASE WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO' THEN 'c) FOFO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall'  THEN 'd) dtac Hall'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'e) COCO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'f) dtac Express'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'g) Whole Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'i) Key Account'
			   ELSE 'j) Others'
		  END AS CHNL
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) AS GROSSADD
		 
		 --prepaid Gross add include po2pp
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PO2PP),0) AS GROSSADD_INCL_PO2PP
	 
		 ,IFNULL(SUM(NET_ADD.INACT_SUB_PRE),0) + IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PP2PO),0) - IFNULL(SUM(NET_ADD.REACT_PRE),0) 
		   + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) - IFNULL(SUM(NET_ADD.INACT_OUT_PRE),0) AS CHURN
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
		 ,IFNULL(SUM(NET_ADD.PORT_IN),0) AS PORT_IN
		 ,IFNULL(SUM(NET_ADD.PO2PP),0)AS PO2PP
	 FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD 
	 LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
	 WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-2)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
	 AND   NET_ADD.ACCT_TYPE_CD = 0
	 GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PP_PREV2 ON COMMIT PRESERVE ROWS AS 
(
	 SELECT
		  NET_ADD.PROVNC_CD
		 ,NET_ADD.AMPHUR_CD
		 ,NET_ADD.TMBN_CD
		 ,CASE WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO' THEN 'c) FOFO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall'  THEN 'd) dtac Hall'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'e) COCO'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'f) dtac Express'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'g) Whole Sales'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
			   WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'i) Key Account'
			   ELSE 'j) Others'
		  END AS CHNL
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) AS GROSSADD
		 
		  --prepaid Gross add include po2pp
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PO2PP),0) AS GROSSADD_INCL_PO2PP
	 
		 ,IFNULL(SUM(NET_ADD.INACT_SUB_PRE),0) + IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PP2PO),0) - IFNULL(SUM(NET_ADD.REACT_PRE),0) 
		   + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) - IFNULL(SUM(NET_ADD.INACT_OUT_PRE),0) AS CHURN
		 ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
		 ,IFNULL(SUM(NET_ADD.PORT_IN),0) AS PORT_IN
		 ,IFNULL(SUM(NET_ADD.PO2PP),0)AS PO2PP
	 FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD
	 LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
	 WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-3)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
	 AND   NET_ADD.ACCT_TYPE_CD = 0
	 GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PP ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		 COALESCE(CUR.PROVNC_CD,PREV.PROVNC_CD,PREV2.PROVNC_CD) AS PROVNC_CD
		,COALESCE(CUR.AMPHUR_CD,PREV.AMPHUR_CD,PREV2.AMPHUR_CD) AS AMPHUR_CD
		,COALESCE(CUR.TMBN_CD,PREV.TMBN_CD,PREV2.TMBN_CD) AS TMBN_CD
		,COALESCE(CUR.CHNL,PREV.CHNL,PREV2.CHNL) AS CHNL
		,MAX(CUR.GROSSADD) AS CUR_GROSSADD_PP
		,MAX(PREV.GROSSADD) AS PREV_GROSSADD_PP
		,MAX(PREV2.GROSSADD) AS PREV2_GROSSADD_PP
		
		--prepaid Gross add include po2pp
		,MAX(CUR.GROSSADD_INCL_PO2PP) AS CUR_GA_INCL_PO2PP_PP
		,MAX(PREV.GROSSADD_INCL_PO2PP) AS PREV_GA_INCL_PO2PP_PP
		,MAX(PREV2.GROSSADD_INCL_PO2PP) AS PREV2_GA_INCL_PO2PP_PP
		,MAX(CUR.PO2PP) AS CUR_PO2PP_PP
		,MAX(PREV.PO2PP) AS PREV_PO2PP_PP
		,MAX(PREV2.PO2PP) AS PREV2_PO2PP_PP
		
		,MAX(CUR.CHURN) AS CUR_CHURN_PP
		,MAX(PREV.CHURN) AS PREV_CHURN_PP
		,MAX(PREV2.CHURN) AS PREV2_CHURN_PP
		,MAX(CUR.ACTVN) AS CUR_ACTVN_PP
		,MAX(PREV.ACTVN) AS PREV_ACTVN_PP
		,MAX(PREV2.ACTVN) AS PREV2_ACTVN_PP
		,MAX(CUR.PORT_IN) AS CUR_PORT_IN_PP
		,MAX(PREV.PORT_IN) AS PREV_PORT_IN_PP
		,MAX(PREV2.PORT_IN) AS PREV2_PORT_IN_PP
	FROM VOL_NET_ADD_CHNL_PP_CUR AS  CUR
	FULL OUTER JOIN VOL_NET_ADD_CHNL_PP_PREV AS PREV
		ON CUR.PROVNC_CD = PREV.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV.AMPHUR_CD
		AND CUR.TMBN_CD  = PREV.TMBN_CD
		AND CUR.CHNL   = PREV.CHNL  
	FULL OUTER JOIN VOL_NET_ADD_CHNL_PP_PREV2 AS PREV2
		ON  CUR.PROVNC_CD = PREV2.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV2.AMPHUR_CD
		AND CUR.TMBN_CD  = PREV2.TMBN_CD
		AND CUR.CHNL   = PREV2.CHNL
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.0.1 : Create Temp Table Gross Add and Churn By Channel for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PO_CUR ON COMMIT PRESERVE ROWS AS 
(
	SELECT NET_ADD.PROVNC_CD
          ,NET_ADD.AMPHUR_CD
          ,NET_ADD.TMBN_CD
          ,CASE WHEN NET_ADD.CHNL = 'Call center' THEN 'l) Call center' 
                WHEN NET_ADD.CHNL = 'OnlineMedia' 
                  OR NET_ADD.CHNL = 'OnlineStore' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'Online' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'SelfService' THEN 'n) SelfService'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express' 
				WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
                WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME' 
                WHEN SGMT_CD = 3000 THEN 'i) SME'
                 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
                WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
                ELSE 'o) Others' 
           END AS CHNL
          ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PP2PO),0) AS GROSSADD
          ,IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PO2PP),0) + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) AS CHURN
          ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
          ,IFNULL(SUM(NET_ADD.PORT_IN),0) AS PORT_IN
          ,IFNULL(SUM(NET_ADD.PP2PO),0) AS PP2PO
    FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD
    LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
    WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
    AND NET_ADD.ACCT_TYPE_CD = 1
    GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PO_PREV ON COMMIT PRESERVE ROWS AS 
(
	SELECT NET_ADD.PROVNC_CD
          ,NET_ADD.AMPHUR_CD
          ,NET_ADD.TMBN_CD
          ,CASE WHEN NET_ADD.CHNL = 'Call center' THEN 'l) Call center' 
                WHEN NET_ADD.CHNL = 'OnlineMedia' 
                  OR NET_ADD.CHNL = 'OnlineStore' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'Online' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'SelfService' THEN 'n) SelfService'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
                WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME' 
                WHEN SGMT_CD = 3000 THEN 'i) SME'
                WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
                WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
                ELSE 'o) Others' 
           END AS CHNL
          ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PP2PO),0) AS GROSSADD
          ,IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PO2PP),0) + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) AS CHURN
          ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
          ,IFNULL(SUM(NET_ADD.PORT_IN),0) AS PORT_IN
          ,IFNULL(SUM(NET_ADD.PP2PO),0) AS PP2PO
    FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD
    LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
    ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
    WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-2)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
    AND NET_ADD.ACCT_TYPE_CD = 1
    GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PO_PREV2 ON COMMIT PRESERVE ROWS AS 
(
	SELECT NET_ADD.PROVNC_CD
          ,NET_ADD.AMPHUR_CD
          ,NET_ADD.TMBN_CD
          ,CASE WHEN NET_ADD.CHNL = 'Call center' THEN 'l) Call center' 
                WHEN NET_ADD.CHNL = 'OnlineMedia' 
                  OR NET_ADD.CHNL = 'OnlineStore' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'Online' THEN 'm) Digital'
                WHEN NET_ADD.CHNL = 'SelfService' THEN 'n) SelfService'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
                WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME' 
                WHEN SGMT_CD = 3000 THEN 'i) SME'
                WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
                WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
                ELSE 'o) Others' 
           END AS CHNL
          ,IFNULL(SUM(NET_ADD.ACTVN),0) + IFNULL(SUM(NET_ADD.PORT_IN),0) + IFNULL(SUM(NET_ADD.PP2PO),0) AS GROSSADD
          ,IFNULL(SUM(NET_ADD.PORT_OUT ),0) + IFNULL(SUM(NET_ADD.PO2PP),0) + IFNULL(SUM(NET_ADD.CLSE_CHURN),0) + IFNULL(SUM(NET_ADD.FRC_CHURN),0) AS CHURN
          ,IFNULL(SUM(NET_ADD.ACTVN),0) AS ACTVN
          ,IFNULL(SUM(NET_ADD.PORT_IN),0) AS PORT_IN
          ,IFNULL(SUM(NET_ADD.PP2PO),0) AS PP2PO
    FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD  AS NET_ADD
    LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
    ON NET_ADD.RTR_ID = PRTNR_INFO.PRTNR_ID
    WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-3)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
    AND NET_ADD.ACCT_TYPE_CD = 1
    GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_CHNL_PO ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		 COALESCE(CUR.PROVNC_CD,PREV.PROVNC_CD,PREV2.PROVNC_CD) AS PROVNC_CD
		,COALESCE(CUR.AMPHUR_CD,PREV.AMPHUR_CD,PREV2.AMPHUR_CD) AS AMPHUR_CD
		,COALESCE(CUR.TMBN_CD,PREV.TMBN_CD,PREV2.TMBN_CD) AS TMBN_CD
		,COALESCE(CUR.CHNL,PREV.CHNL,PREV2.CHNL) AS CHNL
		,MAX(CUR.GROSSADD) AS CUR_GROSSADD_PO
		,MAX(PREV.GROSSADD) AS PREV_GROSSADD_PO
		,MAX(PREV2.GROSSADD) AS PREV2_GROSSADD_PO
		,MAX(CUR.CHURN) AS CUR_CHURN_PO
		,MAX(PREV.CHURN) AS PREV_CHURN_PO
		,MAX(PREV2.CHURN) AS PREV2_CHURN_PO
		,MAX(CUR.ACTVN) AS CUR_ACTVN_PO
		,MAX(PREV.ACTVN) AS PREV_ACTVN_PO
		,MAX(PREV2.ACTVN) AS PREV2_ACTVN_PO
		,MAX(CUR.PORT_IN) AS CUR_PORT_IN_PO
		,MAX(PREV.PORT_IN) AS PREV_PORT_IN_PO
		,MAX(PREV2.PORT_IN) AS PREV2_PORT_IN_PO
		,MAX(CUR.PP2PO) AS CUR_PP2PO_PO
		,MAX(PREV.PP2PO) AS PREV_PP2PO_PO
		,MAX(PREV2.PP2PO) AS PREV2_PP2PO_PO
	FROM VOL_NET_ADD_CHNL_PO_CUR AS CUR
	FULL OUTER JOIN VOL_NET_ADD_CHNL_PO_PREV AS PREV
	   ON CUR.PROVNC_CD = PREV.PROVNC_CD
	   AND CUR.AMPHUR_CD = PREV.AMPHUR_CD
	   AND CUR.TMBN_CD = PREV.TMBN_CD
	   AND CUR.CHNL = PREV.CHNL
	FULL OUTER JOIN VOL_NET_ADD_CHNL_PO_PREV2 AS PREV2
	   ON CUR.PROVNC_CD = PREV2.PROVNC_CD
	   AND CUR.AMPHUR_CD = PREV2.AMPHUR_CD
	   AND CUR.TMBN_CD = PREV2.TMBN_CD
	   AND CUR.CHNL = PREV2.CHNL
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.1 : Insert all channel for Perpaid
-----------------------------------------------------------------------------------
INSERT INTO VOL_NET_ADD_CHNL_PP
(
	 PROVNC_CD
	,AMPHUR_CD
	,TMBN_CD
	,CHNL
)
SELECT 
	PROVINCE_CD
	,AMPHUR_CD
	,TUMBON_CD
	,CHNL
FROM VOL_MAST_CHNL_CLSTR_PP CLSTR;


-----------------------------------------------------------------------------------
-- Step 2.1.1 : Insert all channel for Postpaid
-----------------------------------------------------------------------------------
INSERT INTO VOL_NET_ADD_CHNL_PO
(
     PROVNC_CD
    ,AMPHUR_CD
    ,TMBN_CD
    ,CHNL
)
SELECT 
	PROVINCE_CD
	,AMPHUR_CD
	,TUMBON_CD
	,CHNL
FROM VOL_MAST_CHNL_CLSTR_PO AS CLSTR;


-----------------------------------------------------------------------------------
-- Step 2.2 : Create Temp Table Summary Gross Add and Churn for Perpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_PP ON COMMIT PRESERVE ROWS AS 
(
	SELECT
		 PROVNC_CD
		,AMPHUR_CD
		,TMBN_CD
		,SUM(CUR_GROSSADD_PP) AS CUR_GROSSADD_PP
		,SUM(PREV_GROSSADD_PP) AS PREV_GROSSADD_PP
		,SUM(PREV2_GROSSADD_PP) AS PREV2_GROSSADD_PP
		
		--prepaid Gross add include po2pp
		,SUM(CUR_GA_INCL_PO2PP_PP) AS CUR_GA_INCL_PO2PP_PP
		,SUM(PREV_GA_INCL_PO2PP_PP) AS PREV_GA_INCL_PO2PP_PP
		,SUM(PREV2_GA_INCL_PO2PP_PP) AS PREV2_GA_INCL_PO2PP_PP
		,SUM(CUR_PO2PP_PP) AS CUR_PO2PP_PP
		,SUM(PREV_PO2PP_PP) AS PREV_PO2PP_PP
		,SUM(PREV2_PO2PP_PP) AS PREV2_PO2PP_PP
	
		,SUM(CUR_CHURN_PP) AS CUR_CHURN_PP
		,SUM(PREV_CHURN_PP) AS PREV_CHURN_PP
		,SUM(PREV2_CHURN_PP) AS PREV2_CHURN_PP
	FROM VOL_NET_ADD_CHNL_PP
	GROUP BY 1,2,3
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.3 : Create Temp Table Summary Gross Add and Churn for Postpaid
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_NET_ADD_PO ON COMMIT PRESERVE ROWS AS 
(
	SELECT
		 PROVNC_CD
		,AMPHUR_CD
		,TMBN_CD
		,SUM(CUR_GROSSADD_PO) AS CUR_GROSSADD_PO
		,SUM(PREV_GROSSADD_PO) AS PREV_GROSSADD_PO
		,SUM(PREV2_GROSSADD_PO) AS PREV2_GROSSADD_PO
		,SUM(CUR_CHURN_PO) AS CUR_CHURN_PO
		,SUM(PREV_CHURN_PO) AS PREV_CHURN_PO
		,SUM(PREV2_CHURN_PO) AS PREV2_CHURN_PO
	FROM VOL_NET_ADD_CHNL_PO
	GROUP BY 1,2,3
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.4 : Create Temp Table Postpaid Pack Fee Value By Channel
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_PACK_FEE_CHNL_CUR ON COMMIT PRESERVE ROWS AS 
(
	SELECT  PROVNC_CD
		   ,AMPHUR_CD
		   ,TMBN_CD
		   ,CASE WHEN DPF.CHNL = 'Call center' THEN 'l) Call center'
				 WHEN DPF.CHNL = 'OnlineMedia' 
				   OR DPF.CHNL = 'OnlineStore' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'Online' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'SelfService' THEN 'n) SelfService'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
				 WHEN SGMT_CD = 3000 THEN 'i) SME'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
				 ELSE 'o) Others' 
		   END AS CHNL
		  ,COUNT(1) AS GROSSADD
		  ,SUM(ZEROIFNULL(CPF.PACK_FEE)) + SUM(ZEROIFNULL(DSCT_AMNT)) AS PACKFEE
		  ,SUM(DPF.ACTVN) AS ACTVN
		  ,SUM(DPF.PORT_IN) AS PORT_IN
		  ,SUM(DPF.PP2PO) AS PP2PO
		  ,SUM(CASE WHEN DPF.ACTVN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS ACTVN_PACKFEE
		  ,SUM(CASE WHEN DPF.PORT_IN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS PORT_IN_PACKFEE
		  ,SUM(CASE WHEN DPF.PP2PO = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS PP2PO_PACKFEE
	FROM ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS DPF
	LEFT JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS CPF
		ON DPF.PKGP_CD = CPF.PKGP_CD
		AND DPF.DAY_ID BETWEEN CPF.REC_START_DT AND CPF.REC_END_DT
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON DPF.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE DPF.DAY_ID = DATE'${DATE_DATE}'
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_PACK_FEE_CHNL_PREV ON COMMIT PRESERVE ROWS AS 
(
	SELECT  PROVNC_CD
		   ,AMPHUR_CD
		   ,TMBN_CD
		   ,CASE WHEN DPF.CHNL = 'Call center' THEN 'l) Call center' 
				 WHEN DPF.CHNL = 'OnlineMedia' 
				   OR DPF.CHNL = 'OnlineStore' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'Online' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'SelfService' THEN 'n) SelfService'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME' 
				 WHEN SGMT_CD = 3000 THEN 'i) SME'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
				 ELSE 'o) Others' 
			END AS CHNL
		   ,COUNT(1) GROSSADD
		   ,SUM(ZEROIFNULL(CPF.PACK_FEE)) + SUM(ZEROIFNULL(DSCT_AMNT)) AS PACKFEE
		   ,SUM(DPF.ACTVN) AS ACTVN
		   ,SUM(DPF.PORT_IN) AS PORT_IN
		   ,SUM(DPF.PP2PO) AS PP2PO
		   ,SUM(CASE WHEN DPF.ACTVN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS ACTVN_PACKFEE
		   ,SUM(CASE WHEN DPF.PORT_IN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS PORT_IN_PACKFEE
		   ,SUM(CASE WHEN DPF.PP2PO = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) AS PP2PO_PACKFEE
	FROM ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS DPF
	LEFT JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS CPF
		ON DPF.PKGP_CD = CPF.PKGP_CD
		AND DPF.DAY_ID BETWEEN CPF.REC_START_DT AND CPF.REC_END_DT
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON DPF.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE DPF.DAY_ID = ADD_MONTHS(DATE'${DATE_DATE}',-1)
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_PACK_FEE_CHNL_PREV2 ON COMMIT PRESERVE ROWS AS 
(
	SELECT  PROVNC_CD
		   ,AMPHUR_CD
		   ,TMBN_CD
		   ,CASE WHEN DPF.CHNL = 'Call center' THEN 'l) Call center' 
				 WHEN DPF.CHNL = 'OnlineMedia' 
				   OR DPF.CHNL = 'OnlineStore' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'Online' THEN 'm) Digital'
				 WHEN DPF.CHNL = 'SelfService' THEN 'n) SelfService'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
				 WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
				 WHEN SGMT_CD = 3000 THEN 'i) SME'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 0 THEN 'j) Corp'
				 WHEN SGMT_CD = 1000 AND IFNULL(CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
				 ELSE 'o) Others'
		   END AS CHNL
		  ,COUNT(1) GROSSADD
		  ,SUM(ZEROIFNULL(CPF.PACK_FEE)) + SUM(ZEROIFNULL(DSCT_AMNT)) AS PACKFEE
		  ,SUM(DPF.ACTVN) ACTVN
		  ,SUM(DPF.PORT_IN) PORT_IN
		  ,SUM(DPF.PP2PO) PP2PO
		  ,SUM(CASE WHEN DPF.ACTVN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) ACTVN_PACKFEE
		  ,SUM(CASE WHEN DPF.PORT_IN = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) PORT_IN_PACKFEE
		  ,SUM(CASE WHEN DPF.PP2PO = 1 THEN ZEROIFNULL(CPF.PACK_FEE) + ZEROIFNULL(DSCT_AMNT) ELSE 0 END) PP2PO_PACKFEE
	FROM ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS DPF
	LEFT JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS CPF
		ON DPF.PKGP_CD = CPF.PKGP_CD
		AND DPF.DAY_ID BETWEEN CPF.REC_START_DT AND CPF.REC_END_DT
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_INFO
		ON DPF.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE DPF.DAY_ID = ADD_MONTHS(DATE'${DATE_DATE}',-2)
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_PACK_FEE_CHNL ON COMMIT PRESERVE ROWS AS 
(
	SELECT   COALESCE(CUR.PROVNC_CD,PREV.PROVNC_CD,PREV2.PROVNC_CD) PROVNC_CD
	,        COALESCE(CUR.AMPHUR_CD,PREV.AMPHUR_CD,PREV2.AMPHUR_CD) AMPHUR_CD
	,        COALESCE(CUR.TMBN_CD,PREV.TMBN_CD,PREV2.TMBN_CD) TMBN_CD
	,        COALESCE(CUR.CHNL,PREV.CHNL,PREV2.CHNL) CHNL
	,        MAX(CUR.GROSSADD) CUR_GROSSADD
	,        MAX(PREV.GROSSADD) PREV_GROSSADD
	,        MAX(PREV2.GROSSADD) PREV2_GROSSADD
	,        MAX(CUR.PACKFEE) CUR_PACKFEE
	,        MAX(PREV.PACKFEE) PREV_PACKFEE
	,        MAX(PREV2.PACKFEE) PREV2_PACKFEE
	,        MAX(CUR.ACTVN) CUR_ACTVN
	,        MAX(PREV.ACTVN) PREV_ACTVN
	,        MAX(PREV2.ACTVN) PREV2_ACTVN
	,        MAX(CUR.PORT_IN) CUR_PORT_IN
	,        MAX(PREV.PORT_IN) PREV_PORT_IN
	,        MAX(PREV2.PORT_IN) PREV2_PORT_IN
	,        MAX(CUR.PP2PO) CUR_PP2PO
	,        MAX(PREV.PP2PO) PREV_PP2PO
	,        MAX(PREV2.PP2PO) PREV2_PP2PO
	,        MAX(CUR.ACTVN_PACKFEE) CUR_ACTVN_PACKFEE
	,        MAX(PREV.ACTVN_PACKFEE) PREV_ACTVN_PACKFEE
	,        MAX(PREV2.ACTVN_PACKFEE) PREV2_ACTVN_PACKFEE
	,        MAX(CUR.PORT_IN_PACKFEE) CUR_PORT_IN_PACKFEE
	,        MAX(PREV.PORT_IN_PACKFEE) PREV_PORT_IN_PACKFEE
	,        MAX(PREV2.PORT_IN_PACKFEE) PREV2_PORT_IN_PACKFEE
	,        MAX(CUR.PP2PO_PACKFEE) CUR_PP2PO_PACKFEE
	,        MAX(PREV.PP2PO_PACKFEE) PREV_PP2PO_PACKFEE
	,        MAX(PREV2.PP2PO_PACKFEE) PREV2_PP2PO_PACKFEE
	FROM VOL_PACK_FEE_CHNL_CUR AS CUR
	FULL OUTER JOIN VOL_PACK_FEE_CHNL_PREV AS PREV
		ON CUR.PROVNC_CD = PREV.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV.AMPHUR_CD
		AND CUR.TMBN_CD = PREV.TMBN_CD
		AND CUR.CHNL = PREV.CHNL
	FULL OUTER JOIN VOL_PACK_FEE_CHNL_PREV2 AS PREV2
		ON CUR.PROVNC_CD = PREV2.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV2.AMPHUR_CD
		AND CUR.TMBN_CD = PREV2.TMBN_CD
		AND CUR.CHNL = PREV2.CHNL
	GROUP BY 1,2,3,4
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD,CHNL) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.5 : Create Temp Table Summary Postpaid Pack Fee Value
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_PACK_FEE ON COMMIT PRESERVE ROWS AS  (
SELECT   PROVNC_CD
,        AMPHUR_CD
,        TMBN_CD
,        SUM(CUR_GROSSADD) CUR_GROSSADD_PO
,        SUM(PREV_GROSSADD) PREV_GROSSADD_PO
,        SUM(PREV2_GROSSADD) PREV2_GROSSADD_PO
,        SUM(CUR_PACKFEE) CUR_PACKFEE_PO
,        SUM(PREV_PACKFEE) PREV_PACKFEE_PO
,        SUM(PREV2_PACKFEE) PREV2_PACKFEE_PO
FROM     VOL_PACK_FEE_CHNL
GROUP BY 1,2,3
) 
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.6 : Create Temp Table Refill Detail
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_RFLL_CUR ON COMMIT PRESERVE ROWS AS  
(
	SELECT 
		HOL.PROVNC_CD, HOL.AMPHUR_CD, HOL.TMBN_CD
		,CAST('HOL' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_CHNL.HOL_CHNL = 'Retail Sales'  THEN 'a) Retail Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Direct Sales' THEN 'b) Direct Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Key Account' THEN 'f) Key Account'
				WHEN MAP_CHNL.HOL_CHNL = 'Whole Sales' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,IFNULL(SUM(RFLL_HOL_SALE_AMT),0) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL HOL
	LEFT JOIN ${DB_AGG}.MAST_RTR_PROF RTR_PROF 
		ON HOL.RTR_ID = RTR_PROF.RTR_ID
	LEFT JOIN ${DB_AGG}.MAST_DTR_PROF DTR_PROF 
		ON RTR_PROF.DTR_ID = DTR_PROF.DTR_ID
	LEFT JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL MAP_CHNL
		ON DTR_PROF.DTR_CD = MAP_CHNL.DTR_CD
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
	GROUP BY 1,2,3,4,5
	
	UNION ALL
	
	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('Cash Card / Voucher' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'c) Branded'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'e) Modern Trade'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(CSHCARD.RFLL_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD CSHCARD
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL PRTNR_INFO
		ON CSHCARD.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
	GROUP BY 1,2,3,4,5
	
	UNION ALL
	
	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('E-Channel / Other' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'dtac Center' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'c) Branded' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Modern Trade' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'e) Modern Trade' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Whole Sales' AND OTH.RFLL_PROD_ID = '1706' THEN 'd) Whole Sales'
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Other' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'g) Financial Service' /* TPM240500005 TMN Proserm Improvement */
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(OTH.RFLL_OTH_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH OTH 
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-1)) + 1 AND DATE'${DATE_DATE}'
	GROUP BY 1,2,3,4,5
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_RFLL_PREV ON COMMIT PRESERVE ROWS AS  
(
	SELECT 
		HOL.PROVNC_CD, HOL.AMPHUR_CD, HOL.TMBN_CD
		,CAST('HOL' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_CHNL.HOL_CHNL = 'Retail Sales'  THEN 'a) Retail Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Direct Sales' THEN 'b) Direct Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Key Account' THEN 'f) Key Account'
				WHEN MAP_CHNL.HOL_CHNL = 'Whole Sales' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,IFNULL(SUM(RFLL_HOL_SALE_AMT),0) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL HOL
	LEFT JOIN ${DB_AGG}.MAST_RTR_PROF RTR_PROF 
		ON HOL.RTR_ID = RTR_PROF.RTR_ID
	LEFT JOIN ${DB_AGG}.MAST_DTR_PROF DTR_PROF 
		ON RTR_PROF.DTR_ID = DTR_PROF.DTR_ID
	LEFT JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL MAP_CHNL
		ON DTR_PROF.DTR_CD = MAP_CHNL.DTR_CD
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-2)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
	GROUP BY 1,2,3,4,5
	
	UNION ALL
	
	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('Cash Card / Voucher' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'c) Branded'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'e) Modern Trade'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(CSHCARD.RFLL_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD CSHCARD
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL PRTNR_INFO
		ON CSHCARD.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-2)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
	GROUP BY 1,2,3,4,5

	UNION ALL

	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('E-Channel / Other' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'dtac Center' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'c) Branded' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Modern Trade' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'e) Modern Trade' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Whole Sales' AND OTH.RFLL_PROD_ID = '1706' THEN 'd) Whole Sales'
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Other' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'g) Financial Service' /* TPM240500005 TMN Proserm Improvement */
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(OTH.RFLL_OTH_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH OTH 
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-2)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
	GROUP BY 1,2,3,4,5
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_RFLL_PREV2 ON COMMIT PRESERVE ROWS AS  
(
	SELECT 
		HOL.PROVNC_CD, HOL.AMPHUR_CD, HOL.TMBN_CD
		,CAST('HOL' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_CHNL.HOL_CHNL = 'Retail Sales'  THEN 'a) Retail Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Direct Sales' THEN 'b) Direct Sales'
				WHEN MAP_CHNL.HOL_CHNL = 'Key Account' THEN 'f) Key Account'
				WHEN MAP_CHNL.HOL_CHNL = 'Whole Sales' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,IFNULL(SUM(RFLL_HOL_SALE_AMT),0) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_HOL HOL
	LEFT JOIN ${DB_AGG}.MAST_RTR_PROF RTR_PROF 
		ON HOL.RTR_ID = RTR_PROF.RTR_ID
	LEFT JOIN ${DB_AGG}.MAST_DTR_PROF DTR_PROF 
		ON RTR_PROF.DTR_ID = DTR_PROF.DTR_ID
	LEFT JOIN ${DB_AGG}.ODS_DEF_MAPP_HOL_CHNL MAP_CHNL
		ON DTR_PROF.DTR_CD = MAP_CHNL.DTR_CD
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-3)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
	GROUP BY 1,2,3,4,5

	UNION ALL

	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('Cash Card / Voucher' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'a) Retail Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'b) Direct Sales'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'c) Branded'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'e) Modern Trade'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'f) Key Account'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'd) Whole Sales'
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(CSHCARD.RFLL_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_CSHCARD CSHCARD
	LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL PRTNR_INFO
		ON CSHCARD.RTR_ID = PRTNR_INFO.PRTNR_ID
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-3)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
	GROUP BY 1,2,3,4,5

	UNION ALL

	SELECT 
		PROVNC_CD, AMPHUR_CD, TMBN_CD
		,CAST('E-Channel / Other' AS VARCHAR(50)) AS CHNL
		,CAST(
			CASE 
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'dtac Center' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'c) Branded' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Modern Trade' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'e) Modern Trade' /* TPM240500005 TMN Proserm Improvement */
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Whole Sales' AND OTH.RFLL_PROD_ID = '1706' THEN 'd) Whole Sales'
				WHEN IFNULL(( OTH.DTR_CHNL ),'#') = 'Other' AND OTH.RFLL_PROD_ID IN ('1707','3906') THEN 'g) Financial Service' /* TPM240500005 TMN Proserm Improvement */
				ELSE 'h) Others' 
			END AS VARCHAR(50)
		) AS SUB_CHNL
		,SUM(OTH.RFLL_OTH_SALE_AMT) AS RFLL_AMT
	FROM ${DB_AGG}.CLSTR_DAIL_PP_OTH OTH 
	WHERE RFLL_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}',-3)) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
	GROUP BY 1,2,3,4,5
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_RFLL ON COMMIT PRESERVE ROWS AS  
(
	SELECT 
		COALESCE(CUR.PROVNC_CD,PREV.PROVNC_CD,PREV2.PROVNC_CD) AS PROVNC_CD
		,COALESCE(CUR.AMPHUR_CD,PREV.AMPHUR_CD,PREV2.AMPHUR_CD) AS AMPHUR_CD
		,COALESCE(CUR.TMBN_CD,PREV.TMBN_CD,PREV2.TMBN_CD) AS TMBN_CD
		,COALESCE(CUR.CHNL,PREV.CHNL,PREV2.CHNL) AS CHNL
		,COALESCE(CUR.SUB_CHNL,PREV.SUB_CHNL,PREV2.SUB_CHNL) AS SUB_CHNL
		,SUM(CUR.RFLL_AMT) AS CUR_RFLL_AMT
		,SUM(PREV.RFLL_AMT) AS PREV_RFLL_AMT
		,SUM(PREV2.RFLL_AMT) AS PREV2_RFLL_AMT
	FROM VOL_RFLL_CUR AS CUR
	FULL OUTER JOIN VOL_RFLL_PREV AS PREV
		ON CUR.PROVNC_CD = PREV.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV.AMPHUR_CD
		AND CUR.TMBN_CD = PREV.TMBN_CD
		AND CUR.CHNL = PREV.CHNL
		AND CUR.SUB_CHNL = PREV.SUB_CHNL
	FULL OUTER JOIN VOL_RFLL_PREV2 AS PREV2
		ON CUR.PROVNC_CD = PREV2.PROVNC_CD
		AND CUR.AMPHUR_CD = PREV2.AMPHUR_CD
		AND CUR.TMBN_CD = PREV2.TMBN_CD
		AND CUR.CHNL = PREV2.CHNL
		AND CUR.SUB_CHNL = PREV2.SUB_CHNL
	GROUP BY 1,2,3,4,5
)
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.7 : Insert data to Refill
-----------------------------------------------------------------------------------
INSERT INTO VOL_RFLL
(
	PROVNC_CD,
	 AMPHUR_CD,
	 TMBN_CD,
	 CHNL,
	 SUB_CHNL
 )
SELECT 
	PROVINCE_CD
	, AMPHUR_CD
	, TUMBON_CD
	, CAST('HOL' AS VARCHAR(50)) CHNL
	, SUB_CHNL
FROM VOL_MAST_CHNL_CLSTR_RFLL
UNION ALL
SELECT 
	PROVINCE_CD
	, AMPHUR_CD
	, TUMBON_CD
	, CAST('Cash Card / Voucher' AS VARCHAR(50)) CHNL
	, SUB_CHNL
FROM VOL_MAST_CHNL_CLSTR_RFLL
UNION ALL
SELECT 
	PROVINCE_CD
	, AMPHUR_CD
	, TUMBON_CD
	, CAST('E-Channel / Other' AS VARCHAR(50)) CHNL
	, SUB_CHNL
FROM VOL_MAST_CHNL_CLSTR_RFLL;


-----------------------------------------------------------------------------------
-- Step 2.8 : Create Temp Table Key KPI
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_KEY_KPI_PER_SHRE_RATE  ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		   KPI.DAY_ID,
		   KPI.PROVNC_CD,
		   KPI.AMPHUR_CD,
		   KPI.TMBN_CD,
		   
		   KPI.RFLL_AMNT,
		   
		   /*Prepaid Revenue After Share Rate*/ 
		   (CAST(KPI.PP_REVN_AMNT_TOURIST AS DECIMAL(38,6)) +
			CAST(KPI.PP_REVN_AMNT_OTH_SIM AS DECIMAL(38,6)) +
		   (CAST(KPI.PP_REVN_AMNT_NON_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PP.INDI_NON_CPA) / 100)+
		   (CAST(KPI.PP_REVN_AMNT_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PP.INDI_CPA) / 100)  +  
		   (CAST(KPI.PP_REVN_AMNT_CARRIER_BILLING AS DECIMAL(38,6)) * (100.000000 - RATE_PP.INDI_CARRIER_BILLING) / 100)) AS PP_REVN_AFTER_SHARE_AMNT,
		   KPI.PP_REVN_AMNT_TOURIST AS PP_REV_TOURIST,
		   
		   /*Postpaid Revenue After Share Rate*/ 
		   /*Individual*/
		   CASE WHEN IFNULL(KPI.ACCT_CLASS_CD ,'I' )  = 'I'
				THEN (CAST(KPI.PO_REVN_AMNT_NON_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.INDI_NON_CPA) / 100) +
					 (CAST(KPI.PO_REVN_AMNT_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.INDI_CPA) / 100) +
					 (CAST(KPI.PO_REVN_AMNT_CARRIER_BILLING AS DECIMAL(38,6)) * (100.000000 - RATE_PO.INDI_CARRIER_BILLING) / 100)
				ELSE 0
		   END AS INDI_PO_REVN_AFTER_SHARE_AMNT,
		   /*SME*/
		   CASE WHEN IFNULL(ACCT_CLASS_CD ,'I' )  = 'S'
				THEN (CAST(PO_REVN_AMNT_NON_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.SME_NON_CPA ) / 100)+
					 (CAST(PO_REVN_AMNT_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.SME_CPA ) / 100 ) +
					 (CAST(PO_REVN_AMNT_CARRIER_BILLING AS DECIMAL(38,6)) * (100.000000 - RATE_PO.SME_CARRIER_BILLING) / 100)
				ELSE 0
		   END AS SME_PO_REVN_AFTER_SHARE_AMNT,
		   /*Corporate*/
		   CASE WHEN IFNULL(ACCT_CLASS_CD,'I')  = 'C'
				THEN (CAST(PO_REVN_AMNT_NON_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.CORP_NON_CPA ) / 100)+
					 (CAST(PO_REVN_AMNT_CPA AS DECIMAL(38,6)) * (100.000000 - RATE_PO.CORP_CPA) / 100) +
					 (CAST(PO_REVN_AMNT_CARRIER_BILLING AS DECIMAL(38,6)) * (100.000000 - RATE_PO.CORP_CARRIER_BILLING) / 100)
				ELSE 0
		   END AS CORP_PO_REVN_AFTER_SHARE_AMNT,
		   
		   /* FLAG FOR MNTH*/
		   CASE WHEN DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}', - 1 ) ) + 1 AND DATE'${DATE_DATE}'
				THEN 1 ELSE 0 END AS CURR_MTD_F,
		   CASE WHEN DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}', - 2 ) ) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
				THEN 1 ELSE 0 END AS PREV_MTD_F,
		   CASE WHEN DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}', - 3 ) ) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-2)
				THEN 1 ELSE 0 END AS PREV_2MTD_F,
		   CASE WHEN DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${DATE_DATE}', - 13 ) ) + 1 AND ADD_MONTHS(DATE'${DATE_DATE}',-12)
				THEN 1 ELSE 0 END AS PREV_12MTD_F,
		   CASE WHEN DAY_ID BETWEEN CAST(SUBSTR('${DATE_DATE}',1,4)||'-01-01' AS DATE)  AND  DATE'${DATE_DATE}'
				THEN 1 ELSE 0 END AS CURR_YTD_F,
		   CASE WHEN DAY_ID BETWEEN ADD_MONTHS(CAST(SUBSTR('${DATE_DATE}',1,4)||'-01-01' AS DATE),-12) AND ADD_MONTHS(DATE'${DATE_DATE}',-12)
				THEN 1 ELSE 0 END AS PREV_YTD_F

	FROM ${DB_AGG}.CLSTR_DAIL_KEY_KPI AS KPI
	LEFT JOIN ${DB_AGG}.MAPP_REV_PP_SHARE AS RATE_PP
		ON KPI.DAY_ID BETWEEN RATE_PP.START_DATE AND RATE_PP.END_DATE
	LEFT JOIN ${DB_AGG}.MAPP_REV_PO_SHARE AS RATE_PO
		ON KPI.DAY_ID BETWEEN RATE_PO.START_DATE AND RATE_PO.END_DATE
	WHERE DAY_ID BETWEEN ADD_MONTHS(CAST(SUBSTR('${DATE_DATE}',1,4)||'-01-01' AS DATE),-12) AND '${DATE_DATE}'
)
SEGMENTED BY hash(DAY_ID,PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_KEY_KPI ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		 PROVNC_CD AS PROVNC_CD 
		,AMPHUR_CD AS AMPHUR_CD
		,TMBN_CD AS TMBN_CD 
		 /*Prepaid Revenue After Share*/
		,SUM(CASE WHEN CURR_MTD_F   = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_CURR_MTD
		,SUM(CASE WHEN PREV_MTD_F   = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_PREV_MTD
		,SUM(CASE WHEN PREV_2MTD_F  = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_PREV_2MTD
		,SUM(CASE WHEN PREV_12MTD_F = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_PREV_12MTD
		,SUM(CASE WHEN CURR_YTD_F   = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_CURR_YTD
		,SUM(CASE WHEN PREV_YTD_F   = 1 THEN PP_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PP_REV_PREV_YTD
		 /*Prepaid Revenue After Share by Tiurist SIM*/
		,SUM(CASE WHEN CURR_MTD_F   = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_CURR_MTD
		,SUM(CASE WHEN PREV_MTD_F   = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_PREV_MTD
		,SUM(CASE WHEN PREV_2MTD_F  = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_PREV_2MTD
		,SUM(CASE WHEN PREV_12MTD_F = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_PREV_12MTD
		,SUM(CASE WHEN CURR_YTD_F   = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_CURR_YTD
		,SUM(CASE WHEN PREV_YTD_F   = 1 THEN PP_REV_TOURIST ELSE 0 END) AS PP_REV_TOURIST_PREV_YTD
		 /*Postpaid Revenue After Share*/
		,SUM(CASE WHEN CURR_MTD_F   = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_CURR_MTD
		,SUM(CASE WHEN PREV_MTD_F   = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_PREV_MTD 
		,SUM(CASE WHEN PREV_2MTD_F  = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_PREV_2MTD
		,SUM(CASE WHEN PREV_12MTD_F = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_PREV_12MTD
		,SUM(CASE WHEN CURR_YTD_F   = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_CURR_YTD
		,SUM(CASE WHEN PREV_YTD_F   = 1 THEN INDI_PO_REVN_AFTER_SHARE_AMNT + SME_PO_REVN_AFTER_SHARE_AMNT + CORP_PO_REVN_AFTER_SHARE_AMNT ELSE 0 END) AS PO_REV_PREV_YTD
		 /*Refill Amount*/
		,SUM(CASE WHEN CURR_MTD_F   = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_CURR_MTD
		,SUM(CASE WHEN PREV_MTD_F   = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_PREV_MTD
		,SUM(CASE WHEN PREV_2MTD_F  = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_PREV_2MTD
		,SUM(CASE WHEN PREV_12MTD_F = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_PREV_12MTD
		,SUM(CASE WHEN CURR_YTD_F   = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_CURR_YTD
		,SUM(CASE WHEN PREV_YTD_F   = 1 THEN RFLL_AMNT ELSE 0 END) AS RFLL_AMT_PREV_YTD
	FROM VOL_KEY_KPI_PER_SHRE_RATE
	WHERE CURR_MTD_F + PREV_MTD_F + PREV_2MTD_F + PREV_12MTD_F + CURR_YTD_F + PREV_YTD_F > 0
	GROUP BY 1,2,3
) 
SEGMENTED BY hash(PROVNC_CD,AMPHUR_CD,TMBN_CD) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 2.9 : Create Temp Table Main
-----------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MAIN_PP ON COMMIT PRESERVE ROWS AS 
(
	SELECT DATE'${DATE_DATE}' AS DAY_ID
	,  ZI.ZONE_ITEM
	,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown') AS ZONE_EN
	,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown') AS CLSTR_NM
	,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown') AS PROVINCE_NM
	,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown') AS AMPHUR_NM
	,  SUM(CAST(CUR_GROSSADD_PP AS DECIMAL(38,6))) AS CUR_GROSSADD_PP
	,  SUM(CAST(PREV_GROSSADD_PP AS DECIMAL(38,6))) AS PREV_GROSSADD_PP
	,  SUM(CAST(PREV2_GROSSADD_PP AS DECIMAL(38,6))) AS PREV2_GROSSADD_PP
	
	    --prepaid Gross add include po2pp
	,  SUM(CAST(CUR_GA_INCL_PO2PP_PP AS DECIMAL(38,6))) AS CUR_GA_INCL_PO2PP_PP
	,  SUM(CAST(PREV_GA_INCL_PO2PP_PP AS DECIMAL(38,6))) AS PREV_GA_INCL_PO2PP_PP
	,  SUM(CAST(PREV2_GA_INCL_PO2PP_PP AS DECIMAL(38,6))) AS PREV2_GA_INCL_PO2PP_PP

	,  SUM(CAST(CUR_CHURN_PP AS DECIMAL(38,6))) AS CUR_CHURN_PP
	,  SUM(CAST(PREV_CHURN_PP AS DECIMAL(38,6))) AS PREV_CHURN_PP
	,  SUM(CAST(PREV2_CHURN_PP AS DECIMAL(38,6))) AS PREV2_CHURN_PP

	,  SUM(CAST(RFLL_AMT_CURR_MTD AS DECIMAL(38,6))) AS RFLL_AMT_CURR_MTD
	,  SUM(CAST(RFLL_AMT_PREV_MTD AS DECIMAL(38,6))) AS RFLL_AMT_PREV_MTD
	,  SUM(CAST(RFLL_AMT_PREV_2MTD AS DECIMAL(38,6))) AS RFLL_AMT_PREV_2MTD
	,  SUM(CAST(RFLL_AMT_PREV_12MTD AS DECIMAL(38,6))) AS RFLL_AMT_PREV_12MTD
	,  SUM(CAST(RFLL_AMT_CURR_YTD AS DECIMAL(38,6))) AS RFLL_AMT_CURR_YTD
	,  SUM(CAST(RFLL_AMT_PREV_YTD AS DECIMAL(38,6))) AS RFLL_AMT_PREV_YTD

	,  SUM(CAST(PP_REV_CURR_MTD AS DECIMAL(38,6))) AS PP_REV_CURR_MTD
	,  SUM(CAST(PP_REV_PREV_MTD AS DECIMAL(38,6))) AS PP_REV_PREV_MTD
	,  SUM(CAST(PP_REV_PREV_2MTD AS DECIMAL(38,6))) AS PP_REV_PREV_2MTD
	,  SUM(CAST(PP_REV_PREV_12MTD AS DECIMAL(38,6))) AS PP_REV_PREV_12MTD
	,  SUM(CAST(PP_REV_CURR_YTD AS DECIMAL(38,6))) AS PP_REV_CURR_YTD
	,  SUM(CAST(PP_REV_PREV_YTD AS DECIMAL(38,6))) AS PP_REV_PREV_YTD

	,  SUM(CAST(PP_REV_TOURIST_CURR_MTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_CURR_MTD
	,  SUM(CAST(PP_REV_TOURIST_PREV_MTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_PREV_MTD
	,  SUM(CAST(PP_REV_TOURIST_PREV_2MTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_PREV_2MTD
	,  SUM(CAST(PP_REV_TOURIST_CURR_YTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_CURR_YTD
	,  SUM(CAST(PP_REV_TOURIST_PREV_12MTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_PREV_12MTD
	,  SUM(CAST(PP_REV_TOURIST_PREV_YTD AS DECIMAL(38,6))) AS PP_REV_TOURIST_PREV_YTD

	FROM VOL_NET_ADD_PP NET_ADD
	FULL OUTER JOIN VOL_KEY_KPI KEY_KPI
		ON NET_ADD.PROVNC_CD = KEY_KPI.PROVNC_CD
		AND NET_ADD.AMPHUR_CD = KEY_KPI.AMPHUR_CD
		AND NET_ADD.TMBN_CD  = KEY_KPI.TMBN_CD
	FULL OUTER JOIN VOL_CLSTR_MAST_PP AS  CLSTR_MAST
		ON IFNULL(NET_ADD.PROVNC_CD,KEY_KPI.PROVNC_CD) = CLSTR_MAST.PROVINCE_CD
		AND IFNULL(NET_ADD.AMPHUR_CD,KEY_KPI.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
		AND IFNULL(NET_ADD.TMBN_CD,  KEY_KPI.TMBN_CD) = CLSTR_MAST.TUMBON_CD
	LEFT JOIN VOL_ZONE_PP as ZI
		ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
	GROUP BY 1,2,3,4,5,6
)
SEGMENTED BY hash(ZONE_EN,PROVINCE_NM) ALL NODES;


CREATE LOCAL TEMPORARY TABLE VOL_MAIN_PO ON COMMIT PRESERVE ROWS AS 
(
	SELECT DATE'${DATE_DATE}' AS DAY_ID
	,  ZI.ZONE_ITEM
	,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown') AS ZONE_EN
	,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown') AS CLSTR_NM
	,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown') AS PROVINCE_NM
	,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown') AS AMPHUR_NM
	,  SUM(CAST(PO_REV_CURR_MTD AS DECIMAL(38,6))) AS PO_REV_CURR_MTD
	,  SUM(CAST(PO_REV_PREV_MTD AS DECIMAL(38,6))) AS PO_REV_PREV_MTD
	,  SUM(CAST(PO_REV_PREV_2MTD AS DECIMAL(38,6))) AS PO_REV_PREV_2MTD
	,  SUM(CAST(PO_REV_PREV_12MTD AS DECIMAL(38,6)))AS PO_REV_PREV_12MTD
	,  SUM(CAST(PO_REV_CURR_YTD AS DECIMAL(38,6))) AS PO_REV_CURR_YTD
	,  SUM(CAST(PO_REV_PREV_YTD AS DECIMAL(38,6))) AS PO_REV_PREV_YTD

	,  SUM(CAST(NET_ADD.CUR_GROSSADD_PO AS DECIMAL(38,6))) AS CUR_GROSSADD_PO
	,  SUM(CAST(NET_ADD.PREV_GROSSADD_PO AS DECIMAL(38,6))) AS PREV_GROSSADD_PO
	,  SUM(CAST(NET_ADD.PREV2_GROSSADD_PO AS DECIMAL(38,6))) AS PREV2_GROSSADD_PO
	,  SUM(CAST(PACK_FEE.CUR_GROSSADD_PO AS DECIMAL(38,6))) AS CUR_PACKFEE_GA_PO
	,  SUM(CAST(PACK_FEE.PREV_GROSSADD_PO AS DECIMAL(38,6))) AS PREV_PACKFEE_GA_PO
	,  SUM(CAST(PACK_FEE.PREV2_GROSSADD_PO AS DECIMAL(38,6))) AS PREV2_PACKFEE_GA_PO
	,  SUM(CAST(PACK_FEE.CUR_PACKFEE_PO AS DECIMAL(38,6))) AS CUR_PACKFEE_PO
	,  SUM(CAST(PACK_FEE.PREV_PACKFEE_PO AS DECIMAL(38,6))) AS PREV_PACKFEE_PO
	,  SUM(CAST(PACK_FEE.PREV2_PACKFEE_PO AS DECIMAL(38,6))) AS PREV2_PACKFEE_PO
	,  SUM(CAST(CUR_CHURN_PO AS DECIMAL(38,6))) AS CUR_CHURN_PO
	,  SUM(CAST(PREV_CHURN_PO AS DECIMAL(38,6))) AS PREV_CHURN_PO
	,  SUM(CAST(PREV2_CHURN_PO AS DECIMAL(38,6))) AS PREV2_CHURN_PO
	FROM VOL_KEY_KPI KEY_KPI
	FULL OUTER JOIN VOL_NET_ADD_PO NET_ADD
		ON KEY_KPI.PROVNC_CD = NET_ADD.PROVNC_CD
		AND KEY_KPI.AMPHUR_CD = NET_ADD.AMPHUR_CD
		AND KEY_KPI.TMBN_CD  = NET_ADD.TMBN_CD
	FULL OUTER JOIN VOL_PACK_FEE PACK_FEE
		ON  KEY_KPI.PROVNC_CD = PACK_FEE.PROVNC_CD
		AND KEY_KPI.AMPHUR_CD = PACK_FEE.AMPHUR_CD
		AND KEY_KPI.TMBN_CD   = PACK_FEE.TMBN_CD
	FULL OUTER JOIN VOL_CLSTR_MAST_PO AS CLSTR_MAST
		ON COALESCE(KEY_KPI.PROVNC_CD,NET_ADD.PROVNC_CD,PACK_FEE.PROVNC_CD) = CLSTR_MAST.PROVINCE_CD
		AND COALESCE(KEY_KPI.AMPHUR_CD,NET_ADD.AMPHUR_CD,PACK_FEE.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
		AND COALESCE(KEY_KPI.TMBN_CD,  NET_ADD.TMBN_CD,  PACK_FEE.TMBN_CD) = CLSTR_MAST.TUMBON_CD
	LEFT JOIN VOL_ZONE_PO AS ZI
		ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
	GROUP BY 1,2,3,4,5,6
)
SEGMENTED BY hash(ZONE_EN,PROVINCE_NM) ALL NODES;


-----------------------------------------------------------------------------------
-- Step 3.1 : Insert Data --Nationwide --Prepaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Prepaid Revenue' AS REPORT_CATG
,  NULL  AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL  AS CLSTR_NM
,  SUM(PP_REV_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_CURR_MTD),0) - IFNULL(SUM(PP_REV_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PP_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.1.1 : Insert Data --Nationwide --Prepaid Tourist SIM and Others Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Prepaid Tourist SIM and Others Revenue' AS REPORT_CATG
,  NULL  AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL  AS CLSTR_NM
,  SUM(PP_REV_TOURIST_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_TOURIST_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_TOURIST_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_TOURIST_CURR_MTD),0) - IFNULL(SUM(PP_REV_TOURIST_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PP_REV_TOURIST_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_TOURIST_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_TOURIST_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.2 : Insert Data --Nationwide --Postpaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Postpaid Revenue' AS REPORT_CATG
,  NULL  AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL  AS CLSTR_NM
,  SUM(PO_REV_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PO_REV_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PO_REV_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PO_REV_CURR_MTD),0) - IFNULL(SUM(PO_REV_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PO_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PO_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PO_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.3 : Insert Data --Nationwide --Refill
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Refill' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(RFLL_AMT_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(RFLL_AMT_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(RFLL_AMT_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL_AMT_CURR_MTD),0) - IFNULL(SUM(RFLL_AMT_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(RFLL_AMT_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(RFLL_AMT_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(RFLL_AMT_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.4 : Insert Data --Nationwide --Prepaid Gross Add excl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Prepaid Gross Add excl. Post2Pre' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_GROSSADD_PP) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PP) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PP) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PP),0) - IFNULL(SUM(PREV_GROSSADD_PP),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.5 : Insert Data --Nationwide --Postpaid Gross Add
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Postpaid Gross Add' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_GROSSADD_PO) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PO) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PO) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PO),0) - IFNULL(SUM(PREV_GROSSADD_PO),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.5.1 : Insert Data   --Nationwide   --Postpaid Pack Fee Value
-- CR46
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Postpaid Pack Fee Value' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_PACKFEE_PO) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_PACKFEE_PO) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PACKFEE_PO) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PACKFEE_PO),0) - IFNULL(SUM(PREV_PACKFEE_PO),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.6 : Insert Data --Nationwide --Prepaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Prepaid Churn' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_CHURN_PP) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PP) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PP) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PP),0) - IFNULL(SUM(PREV_CHURN_PP),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 3.7 : Insert Data --Nationwide --Postpaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Postpaid Churn' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_CHURN_PO) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PO) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PO) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PO),0) - IFNULL(SUM(PREV_CHURN_PO),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;



-----------------------------------------------------------------------------------
-- Step 4.1 : Insert Data --Zone --Prepaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM AS ZONE_ITEM
,  ZONE_EN AS ZONE_EN
,  'Prepaid Revenue' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(PP_REV_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_CURR_MTD),0) - IFNULL(SUM(PP_REV_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PP_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE   
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.1.1 : Insert Data --Zone --Prepaid Tourist SIM and Others Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM AS ZONE_ITEM
,  ZONE_EN AS ZONE_EN
,  'Prepaid Tourist SIM and Others Revenue' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(PP_REV_TOURIST_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_TOURIST_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_TOURIST_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_TOURIST_CURR_MTD),0) - IFNULL(SUM(PP_REV_TOURIST_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PP_REV_TOURIST_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_TOURIST_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_TOURIST_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID 
,  DATE '${DATE_DATE}' AS BUSINESS_DATE  
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.2 : Insert Data --Zone --Postpaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM AS ZONE_ITEM
,  ZONE_EN AS ZONE_EN
,  'Postpaid Revenue' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(PO_REV_CURR_MTD) AS REPORT_VAL_CURR_MNTH
,  SUM(PO_REV_PREV_MTD) AS REPORT_VAL_PREV_MNTH
,  SUM(PO_REV_PREV_2MTD) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PO_REV_CURR_MTD),0) - IFNULL(SUM(PO_REV_PREV_MTD),0) AS REPORT_VAL_CHANGE
,  SUM(PO_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PO_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PO_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID  
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.3 : Insert Data --Zone --Refill
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Refill'          REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(RFLL_AMT_CURR_MTD)      REPORT_VAL_CURR_MNTH
,  SUM(RFLL_AMT_PREV_MTD)     REPORT_VAL_PREV_MNTH
,  SUM(RFLL_AMT_PREV_2MTD)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL_AMT_CURR_MTD),0) - IFNULL(SUM(RFLL_AMT_PREV_MTD),0) REPORT_VAL_CHANGE
,  SUM(RFLL_AMT_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(RFLL_AMT_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(RFLL_AMT_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.4 : Insert Data --Zone --Prepaid Gross Add excl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Gross Add excl. Post2Pre'          REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_GROSSADD_PP)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PP)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PP),0) - IFNULL(SUM(PREV_GROSSADD_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.5 : Insert Data --Zone --Postpaid Gross Add
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Gross Add'    REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_GROSSADD_PO)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PO)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PO)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PO),0) - IFNULL(SUM(PREV_GROSSADD_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.5.1 : Insert Data   --Zone   --Postpaid Pack Fee Value
-- CR46
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Pack Fee Value'            REPORT_CATG
,  NULL                                    PROVINCE
,  'ALL'                                    CHANNEL
,  'ALL'                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_PACKFEE_PO) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PACKFEE_PO) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PACKFEE_PO) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PACKFEE_PO),0) - IFNULL(SUM(PREV_PACKFEE_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM      VOL_MAIN_PO
GROUP BY   1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.6 : Insert Data --Zone --Prepaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Churn'       REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_CHURN_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PP),0) - IFNULL(SUM(PREV_CHURN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.7 : Insert Data --Zone --Postpaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Churn'      REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_CHURN_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PO),0) - IFNULL(SUM(PREV_CHURN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8;



-----------------------------------------------------------------------------------
-- Step 5.1 : Insert Data --Province --Prepaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Revenue'      REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(PP_REV_CURR_MTD)       REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_PREV_MTD)      REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_PREV_2MTD)      REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_CURR_MTD),0) - IFNULL(SUM(PP_REV_PREV_MTD),0) REPORT_VAL_CHANGE
,  SUM(PP_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.1.1 : Insert Data --Province --Prepaid Tourist SIM and Others Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Tourist SIM and Others Revenue'      REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(PP_REV_TOURIST_CURR_MTD)       REPORT_VAL_CURR_MNTH
,  SUM(PP_REV_TOURIST_PREV_MTD)      REPORT_VAL_PREV_MNTH
,  SUM(PP_REV_TOURIST_PREV_2MTD)      REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PP_REV_TOURIST_CURR_MTD),0) - IFNULL(SUM(PP_REV_TOURIST_PREV_MTD),0) REPORT_VAL_CHANGE
,  SUM(PP_REV_TOURIST_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PP_REV_TOURIST_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PP_REV_TOURIST_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.2 : Insert Data --Province --Postpaid Revenue
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Revenue'     REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(PO_REV_CURR_MTD)       REPORT_VAL_CURR_MNTH
,  SUM(PO_REV_PREV_MTD)      REPORT_VAL_PREV_MNTH
,  SUM(PO_REV_PREV_2MTD)      REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(PO_REV_CURR_MTD),0) - IFNULL(SUM(PO_REV_PREV_MTD),0) REPORT_VAL_CHANGE
,  SUM(PO_REV_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(PO_REV_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(PO_REV_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.3 : Insert Data --Province --Refill
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Refill'          REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(RFLL_AMT_CURR_MTD)      REPORT_VAL_CURR_MNTH
,  SUM(RFLL_AMT_PREV_MTD)     REPORT_VAL_PREV_MNTH
,  SUM(RFLL_AMT_PREV_2MTD)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL_AMT_CURR_MTD),0) - IFNULL(SUM(RFLL_AMT_PREV_MTD),0) REPORT_VAL_CHANGE
,  SUM(RFLL_AMT_PREV_12MTD) AS REPORT_VAL_PREV_12MNTH
,  SUM(RFLL_AMT_CURR_YTD) AS REPORT_VAL_CURR_YTD
,  SUM(RFLL_AMT_PREV_YTD) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.4 : Insert Data --Province --Prepaid Gross Add excl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Gross Add excl. Post2Pre'          REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(CUR_GROSSADD_PP)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PP)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PP),0) - IFNULL(SUM(PREV_GROSSADD_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.5 : Insert Data --Province --Postpaid Gross Add
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Gross Add'    REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(CUR_GROSSADD_PO)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GROSSADD_PO)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GROSSADD_PO)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GROSSADD_PO),0) - IFNULL(SUM(PREV_GROSSADD_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.5.1 : Insert Data   --Province   --Postpaid Pack Fee Value
-- CR46
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Pack Fee Value'            REPORT_CATG
,  PROVINCE_NM                           PROVINCE
,  AMPHUR_NM                              AMPHUR
,  'ALL'                                    CHANNEL
,  'ALL'                                    SUB_CHANNEL
,  CLSTR_NM                              CLSTR_NM
,  SUM(CUR_PACKFEE_PO) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PACKFEE_PO) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PACKFEE_PO) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PACKFEE_PO),0) - IFNULL(SUM(PREV_PACKFEE_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM      VOL_MAIN_PO
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.6 : Insert Data --Province --Prepaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Churn'       REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(CUR_CHURN_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PP),0) - IFNULL(SUM(PREV_CHURN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 5.7 : Insert Data --Province --Postpaid Churn
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Postpaid Churn'      REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(CUR_CHURN_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_CHURN_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_CHURN_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_CHURN_PO),0) - IFNULL(SUM(PREV_CHURN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PO
GROUP BY 1,2,3,4,5,6,7,8,9;



-----------------------------------------------------------------------------------
-- Step 6.1 : Insert Data --Nationwide --Prepaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Prepaid Activation'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_ACTVN_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PP),0) - IFNULL(SUM(PREV_ACTVN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP AS CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 6.2 : Insert Data --Zone --Prepaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Prepaid Activation'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_ACTVN_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PP),0) - IFNULL(SUM(PREV_ACTVN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 6.3 : Insert Data --Province --Prepaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Prepaid Activation'             REPORT_CATG
,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown')  PROVINCE
,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown')   AMPHUR
,  NULL                  CHANNEL
,  CHNL          SUB_CHANNEL
,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown')    CLSTR_NM
,  SUM(CUR_ACTVN_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PP),0) - IFNULL(SUM(PREV_ACTVN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP AS CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 7.1 : Insert Data --Nationwide --Refill --HOL
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Refill'          REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  CHNL            CHANNEL
,  SUB_CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(RFLL.CUR_RFLL_AMT) REPORT_VAL_CURR_MNTH
,  SUM(RFLL.PREV_RFLL_AMT) REPORT_VAL_PREV_MNTH
,  SUM(RFLL.PREV2_RFLL_AMT)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL.CUR_RFLL_AMT),0) - IFNULL(SUM(RFLL.PREV_RFLL_AMT),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_RFLL RFLL
FULL OUTER JOIN VOL_CLSTR_MAST_PP AS CLSTR_MAST
	ON RFLL.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND RFLL.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND RFLL.TMBN_CD = CLSTR_MAST.TUMBON_CD
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 8.1 : Insert Data --Zone --Refill --HOL
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Refill'          REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  CHNL            CHANNEL
,  SUB_CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(RFLL.CUR_RFLL_AMT) REPORT_VAL_CURR_MNTH
,  SUM(RFLL.PREV_RFLL_AMT) REPORT_VAL_PREV_MNTH
,  SUM(RFLL.PREV2_RFLL_AMT)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL.CUR_RFLL_AMT),0) - IFNULL(SUM(RFLL.PREV_RFLL_AMT),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_RFLL RFLL
FULL OUTER JOIN VOL_CLSTR_MAST_PP as CLSTR_MAST
	ON RFLL.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND RFLL.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND RFLL.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 9.1 : Insert Data --Province --Refill --HOL
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Refill'          REPORT_CATG
,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown')       PROVINCE
,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown')        AMPHUR
,  CHNL            CHANNEL
,  SUB_CHNL            SUB_CHANNEL
,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown')         CLSTR_NM
,  SUM(RFLL.CUR_RFLL_AMT) REPORT_VAL_CURR_MNTH
,  SUM(RFLL.PREV_RFLL_AMT) REPORT_VAL_PREV_MNTH
,  SUM(RFLL.PREV2_RFLL_AMT)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(RFLL.CUR_RFLL_AMT),0) - IFNULL(SUM(RFLL.PREV_RFLL_AMT),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_RFLL RFLL
FULL OUTER JOIN VOL_CLSTR_MAST_PP as CLSTR_MAST
	ON RFLL.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND RFLL.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND RFLL.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.1 : Insert Data --Nationwide --Postpaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Activation'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_ACTVN_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PO),0) - IFNULL(SUM(PREV_ACTVN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.2 : Insert Data --Zone --Postpaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_ACTVN_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PO),0) - IFNULL(SUM(PREV_ACTVN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.3 : Insert Data --Province --Postpaid Activation --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'             REPORT_CATG
,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown')  PROVINCE
,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown')   AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown')    CLSTR_NM
,  SUM(CUR_ACTVN_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PO),0) - IFNULL(SUM(PREV_ACTVN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9,10;


-----------------------------------------------------------------------------------
-- Step 10.4 : Insert Data   --Nationwide   --Postpaid Activation   --Value of Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_ACTVN_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PACKFEE),0) - IFNULL(SUM(PREV_ACTVN_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN   VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.5 : Insert Data   --Zone   --Postpaid Activation   --Value of Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_ACTVN_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PACKFEE),0) - IFNULL(SUM(PREV_ACTVN_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.6 : Insert Data   --Province   --Postpaid Activation   -- Value of Pack Fee --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'                                       REPORT_CATG
,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown') PROVINCE
,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown') AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_ACTVN_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_ACTVN_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_ACTVN_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_ACTVN_PACKFEE),0) - IFNULL(SUM(PREV_ACTVN_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO  AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.7 : Insert Data   --Nationwide   --Postpaid Activation   --Average Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_ACTVN) = 0 THEN 0 ELSE SUM(PREV2_ACTVN_PACKFEE)/SUM(PREV2_ACTVN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END) AS  REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO  AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
GROUP BY   1,2,3,4,5,6,7,8,9;

	
-----------------------------------------------------------------------------------
-- Step 10.8 : Insert Data   --Zone   --Postpaid Activation   --Average Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_ACTVN) = 0 THEN 0 ELSE SUM(PREV2_ACTVN_PACKFEE)/SUM(PREV2_ACTVN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END )  AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 10.11 : Insert Data   --Nationwide   --Postpaid Activation   --Average Pack Fee   --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Total Grand total' AS CHANNEL
,  'Grand Total'                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_ACTVN) = 0 THEN 0 ELSE SUM(PREV2_ACTVN_PACKFEE)/SUM(PREV2_ACTVN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 10.12 : Insert Data   --Zone   --Postpaid Activation   --Average Pack Fee  --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Activation'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Total Grand total' AS CHANNEL
,  'Grand Total'                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_ACTVN) = 0 THEN 0 ELSE SUM(PREV2_ACTVN_PACKFEE)/SUM(PREV2_ACTVN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_ACTVN) = 0 THEN 0 ELSE SUM(CUR_ACTVN_PACKFEE)/SUM(CUR_ACTVN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_ACTVN) = 0 THEN 0 ELSE SUM(PREV_ACTVN_PACKFEE)/SUM(PREV_ACTVN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO  AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9 ; 


-----------------------------------------------------------------------------------
-- Step 11.1 : Insert Data --Nationwide --Postpaid Port-in --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Port-in'     REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PORT_IN_PO)     REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PO)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PO)    REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PO),0) - IFNULL(SUM(PREV_PORT_IN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 11.2 : Insert Data --Zone --Postpaid Port-in --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Port-in'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PORT_IN_PO)     REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PO)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PO)    REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PO),0) - IFNULL(SUM(PREV_PORT_IN_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 11.3 : Insert Data   --Nationwide   --Postpaid Port-in   --Value of Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_PORT_IN_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PACKFEE),0) - IFNULL(SUM(PREV_PORT_IN_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO  AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 11.4 : Insert Data   --Zone   --Postpaid Port-in   --Value of Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_PORT_IN_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PACKFEE),0) - IFNULL(SUM(PREV_PORT_IN_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 11.5 : Insert Data   --Nationwide   --Postpaid Port-in   --Average Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PORT_IN) = 0 THEN 0 ELSE SUM(PREV2_PORT_IN_PACKFEE)/SUM(PREV2_PORT_IN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
LEFT JOIN VOL_CLSTR_MAST_PO  AS CLSTR_MAST
	ON   IFNULL(NET_ADD.PROVNC_CD,CLSTR_CHNL_MAST.PROVINCE_CD) = CLSTR_MAST.PROVINCE_CD
	AND   IFNULL(NET_ADD.AMPHUR_CD,CLSTR_CHNL_MAST.AMPHUR_CD) = CLSTR_MAST.AMPHUR_CD
	AND   IFNULL(NET_ADD.TMBN_CD,CLSTR_CHNL_MAST.TUMBON_CD) = CLSTR_MAST.TUMBON_CD
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 11.6 : Insert Data   --Zone   --Postpaid Port-in   --Average Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PORT_IN) = 0 THEN 0 ELSE SUM(PREV2_PORT_IN_PACKFEE)/SUM(PREV2_PORT_IN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 11.9 : Insert Data   --Nationwide   --Postpaid Port-in   --Average Pack Fee   --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Total Grand total' AS CHANNEL
,  'Grand Total'                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PORT_IN) = 0 THEN 0 ELSE SUM(PREV2_PORT_IN_PACKFEE)/SUM(PREV2_PORT_IN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 11.10 : Insert Data   --Zone   --Postpaid Port-in   --Average Pack Fee  --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid Port-in'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Total Grand total' AS CHANNEL
,  'Grand Total'                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PORT_IN) = 0 THEN 0 ELSE SUM(PREV2_PORT_IN_PACKFEE)/SUM(PREV2_PORT_IN) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PORT_IN) = 0 THEN 0 ELSE SUM(CUR_PORT_IN_PACKFEE)/SUM(CUR_PORT_IN) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PORT_IN) = 0 THEN 0 ELSE SUM(PREV_PORT_IN_PACKFEE)/SUM(PREV_PORT_IN) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN

GROUP BY   1,2,3,4,5,6,7,8,9 ; 


-----------------------------------------------------------------------------------
-- Step 12.1 : Insert Data --Nationwide --Prepaid Port-in --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Prepaid Port-in'     REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PORT_IN_PP)     REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PP)    REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PP),0) - IFNULL(SUM(PREV_PORT_IN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID
,  DATE '${DATE_DATE}' AS BUSINESS_DATE   
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 12.2 : Insert Data --Zone --Prepaid Port-in --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Prepaid Port-in'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PORT_IN_PP)     REPORT_VAL_CURR_MNTH
,  SUM(PREV_PORT_IN_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PORT_IN_PP)    REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PORT_IN_PP),0) - IFNULL(SUM(PREV_PORT_IN_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.1 : Insert Data --Nationwide --Postpaid PP2PO --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid PP2PO'     REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,                    'Gross Add' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PP2PO_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_PP2PO_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PP2PO_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PP2PO_PO),0) - IFNULL(SUM(PREV_PP2PO_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.2 : Insert Data --Zone --Postpaid PP2PO --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM                ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid PP2PO'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  'Gross Add'     CHANNEL_GRP
,  NULL            CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PP2PO_PO)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_PP2PO_PO)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PP2PO_PO)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PP2PO_PO),0) - IFNULL(SUM(PREV_PP2PO_PO),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PO NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.3 : Insert Data   --Nationwide   --Postpaid PP2PO   --Value of Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid PP2PO'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_PP2PO_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PP2PO_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PP2PO_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PP2PO_PACKFEE),0) - IFNULL(SUM(PREV_PP2PO_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.4 : Insert Data   --Zone   --Postpaid PP2PO   --Value of Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid PP2PO'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Value of Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  SUM(CUR_PP2PO_PACKFEE) REPORT_VAL_CURR_MNTH
,  SUM(PREV_PP2PO_PACKFEE) REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PP2PO_PACKFEE) REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PP2PO_PACKFEE),0) - IFNULL(SUM(PREV_PP2PO_PACKFEE),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.5 : Insert Data   --Nationwide   --Postpaid PP2PO   --Average Pack Fee   --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid PP2PO'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PP2PO) = 0 THEN 0 ELSE SUM(PREV2_PP2PO_PACKFEE)/SUM(PREV2_PP2PO) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 13.6 : Insert Data   --Zone   --Postpaid PP2PO   --Average Pack Fee  --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid PP2PO'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  NULL                  CHANNEL
,  CHNL                                    SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PP2PO) = 0 THEN 0 ELSE SUM(PREV2_PP2PO_PACKFEE)/SUM(PREV2_PP2PO) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 13.9 : Insert Data   --Nationwide   --Postpaid PP2PO   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}' AS DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Postpaid PP2PO'      AS REPORT_CATG
,  NULL                  AS PROVINCE
,  NULL                  AS AMPHUR
,  'Average Pack Fee'    AS CHANNEL_GRP
,  'Total Grand total'         AS CHANNEL
,  'Grand Total' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PP2PO) = 0 THEN 0 ELSE SUM(PREV2_PP2PO_PACKFEE)/SUM(PREV2_PP2PO) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 13.10 : Insert Data   --Zone   --Postpaid PP2PO   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Postpaid PP2PO'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Total Grand total' AS CHANNEL
,  'Grand Total'       AS SUB_CHANNEL
,  NULL                AS CLSTR_NM
,  CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(PREV2_PP2PO) = 0 THEN 0 ELSE SUM(PREV2_PP2PO_PACKFEE)/SUM(PREV2_PP2PO) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL( CASE WHEN SUM(CUR_PP2PO) = 0 THEN 0 ELSE SUM(CUR_PP2PO_PACKFEE)/SUM(CUR_PP2PO) END ) - ZEROIFNULL( CASE WHEN SUM(PREV_PP2PO) = 0 THEN 0 ELSE SUM(PREV_PP2PO_PACKFEE)/SUM(PREV_PP2PO) END ) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 14.1 : Insert Data   --Nationwide   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}' AS DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Average Pack Fee'      AS REPORT_CATG
,  NULL                  AS PROVINCE
,  NULL                  AS AMPHUR
,  'Average Pack Fee'    AS CHANNEL_GRP
,  'Grand Total'         AS CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL AS CLSTR_NM
,  CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV2_PP2PO_PACKFEE)+ZEROIFNULL(PREV2_PORT_IN_PACKFEE)+ZEROIFNULL(PREV2_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL(
		CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END
) - ZEROIFNULL(
		CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END
) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 14.2 : Insert Data   --Zone   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Average Pack Fee'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Grand Total' AS CHANNEL
,  IFNULL(CLSTR_CHNL_MAST.CHNL,NET_ADD.CHNL)  as SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV2_PP2PO_PACKFEE)+ZEROIFNULL(PREV2_PORT_IN_PACKFEE)+ZEROIFNULL(PREV2_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) END REPORT_VAL_PREV_2MNTH
, ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END
) - ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END
) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
FULL OUTER JOIN VOL_CLSTR_MAST_PO AS CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO AS ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 14.3 : Insert Data   --Nationwide   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}' AS DAY_ID
,       1                        ZONE_ITEM
,       'Nationwide'                        ZONE_EN
,  'Average Pack Fee'      AS REPORT_CATG
,  NULL                  AS PROVINCE
,  NULL                  AS AMPHUR
,  'Average Pack Fee'    AS CHANNEL_GRP
,  'Grand Total'         AS CHANNEL
,  'Grand Total' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV2_PP2PO_PACKFEE)+ZEROIFNULL(PREV2_PORT_IN_PACKFEE)+ZEROIFNULL(PREV2_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END
) - ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END
) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN  VOL_MAST_CHNL_CLSTR_PO AS  CLSTR_CHNL_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_CHNL_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_CHNL_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_CHNL_MAST.TUMBON_CD
	AND   NET_ADD.CHNL = CLSTR_CHNL_MAST.CHNL
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 14.4 : Insert Data   --Zone   --Average Pack Fee --Grand Total
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL_GRP
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT   DATE'${DATE_DATE}'            DAY_ID
,       ZI.ZONE_ITEM                ZONE_ITEM
,       IFNULL(CLSTR_MAST.ZONE_EN,'unknown')     ZONE_EN
,  'Average Pack Fee'            REPORT_CATG
,  NULL                                    PROVINCE
,  NULL                                    AMPHUR
,  'Average Pack Fee' CHANNEL_GRP
,  'Grand Total' AS CHANNEL
,  'Grand Total' AS SUB_CHANNEL
,  NULL                                    CLSTR_NM
,  CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END REPORT_VAL_CURR_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END REPORT_VAL_PREV_MNTH
,  CASE WHEN SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV2_PP2PO_PACKFEE)+ZEROIFNULL(PREV2_PORT_IN_PACKFEE)+ZEROIFNULL(PREV2_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV2_PP2PO)+ZEROIFNULL(PREV2_PORT_IN)+ZEROIFNULL(PREV2_ACTVN)) END REPORT_VAL_PREV_2MNTH
,  ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(CUR_PP2PO_PACKFEE)+ZEROIFNULL(CUR_PORT_IN_PACKFEE)+ZEROIFNULL(CUR_ACTVN_PACKFEE))/SUM(ZEROIFNULL(CUR_PP2PO)+ZEROIFNULL(CUR_PORT_IN)+ZEROIFNULL(CUR_ACTVN)) END
) - ZEROIFNULL(
	CASE WHEN SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) = 0 THEN 0 ELSE SUM(ZEROIFNULL(PREV_PP2PO_PACKFEE)+ZEROIFNULL(PREV_PORT_IN_PACKFEE)+ZEROIFNULL(PREV_ACTVN_PACKFEE))/SUM(ZEROIFNULL(PREV_PP2PO)+ZEROIFNULL(PREV_PORT_IN)+ZEROIFNULL(PREV_ACTVN)) END
) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM     VOL_PACK_FEE_CHNL   NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PO as CLSTR_MAST
	ON   NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND   NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND   NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PO as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
GROUP BY   1,2,3,4,5,6,7,8,9 ;


-----------------------------------------------------------------------------------
-- Step 3.x : Insert Data --Nationwide --Prepaid Gross Add incl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  1 AS ZONE_ITEM
,  'Nationwide' AS ZONE_EN
,  'Prepaid Gross Add incl. Post2Pre' AS REPORT_CATG
,  NULL AS PROVINCE
,  'ALL' AS CHANNEL
,  'ALL' AS SUB_CHANNEL
,  NULL AS CLSTR_NM
,  SUM(CUR_GA_INCL_PO2PP_PP) AS REPORT_VAL_CURR_MNTH
,  SUM(PREV_GA_INCL_PO2PP_PP) AS REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GA_INCL_PO2PP_PP) AS REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GA_INCL_PO2PP_PP),0) - IFNULL(SUM(PREV_GA_INCL_PO2PP_PP),0) AS REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 4.x : Insert Data --Zone --Prepaid Gross Add incl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Gross Add incl. Post2Pre'          REPORT_CATG
,  NULL            PROVINCE
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_GA_INCL_PO2PP_PP)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GA_INCL_PO2PP_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GA_INCL_PO2PP_PP)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GA_INCL_PO2PP_PP),0) - IFNULL(SUM(PREV_GA_INCL_PO2PP_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8;


-----------------------------------------------------------------------------------
-- Step 5.x : Insert Data --Province --Prepaid Gross Add incl. Post2Pre
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DAY_ID
,  ZONE_ITEM         ZONE_ITEM
,  ZONE_EN          ZONE_EN
,  'Prepaid Gross Add incl. Post2Pre'          REPORT_CATG
,  PROVINCE_NM         PROVINCE
,  AMPHUR_NM          AMPHUR
,  'ALL'            CHANNEL
,  'ALL'            SUB_CHANNEL
,  CLSTR_NM          CLSTR_NM
,  SUM(CUR_GA_INCL_PO2PP_PP)    REPORT_VAL_CURR_MNTH
,  SUM(PREV_GA_INCL_PO2PP_PP)    REPORT_VAL_PREV_MNTH
,  SUM(PREV2_GA_INCL_PO2PP_PP)   REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_GA_INCL_PO2PP_PP),0) - IFNULL(SUM(PREV_GA_INCL_PO2PP_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_MAIN_PP
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 6.x : Insert Data --Nationwide --Prepaid Post2Pre --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,   1                        ZONE_ITEM
,  'Nationwide'                        ZONE_EN
,  'Prepaid Post2Pre'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PO2PP_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_PO2PP_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PO2PP_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PO2PP_PP),0) - IFNULL(SUM(PREV_PO2PP_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP AS CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
WHERE CHNL IS NOT NULL 
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 6.x : Insert Data --Zone --Prepaid Post2Pre --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Prepaid Post2Pre'    REPORT_CATG
,  NULL            PROVINCE
,  NULL            AMPHUR
,  NULL                  CHANNEL
,  CHNL            SUB_CHANNEL
,  NULL            CLSTR_NM
,  SUM(CUR_PO2PP_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_PO2PP_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PO2PP_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PO2PP_PP),0) - IFNULL(SUM(PREV_PO2PP_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL 
GROUP BY 1,2,3,4,5,6,7,8,9;


-----------------------------------------------------------------------------------
-- Step 6.3 : Insert Data --Province --Prepaid Post2Pre --By Channel
-----------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
 ,ZONE_ITEM
 ,ZONE_EN
 ,REPORT_CATG
 ,PROVINCE
 ,AMPHUR
 ,CHANNEL
 ,SUB_CHANNEL
 ,CLSTR_NM
 ,REPORT_VAL_CURR_MNTH
 ,REPORT_VAL_PREV_MNTH
 ,REPORT_VAL_PREV_2MNTH
 ,REPORT_VAL_CHANGE
 ,REPORT_VAL_PREV_12MNTH
 ,REPORT_VAL_CURR_YTD
 ,REPORT_VAL_PREV_YTD
 ,REC_START_DT
 ,REC_END_DT
 ,REC_DELETED_FLAG
 ,CTL_ID
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
 ,BUSINESS_DATE
)
SELECT DATE'${DATE_DATE}'    DAY_ID
,  ZI.ZONE_ITEM
,  IFNULL(CLSTR_MAST.ZONE_EN,'unknown')   ZONE_EN
,  'Prepaid Post2Pre'             REPORT_CATG
,  IFNULL(CLSTR_MAST.PROVINCE_EN,'unknown')  PROVINCE
,  IFNULL(CLSTR_MAST.AMPHUR_EN,'unknown')   AMPHUR
,  NULL                  CHANNEL
,  CHNL          SUB_CHANNEL
,  IFNULL(CLSTR_MAST.CLSTR_NM,'unknown')    CLSTR_NM
,  SUM(CUR_PO2PP_PP)      REPORT_VAL_CURR_MNTH
,  SUM(PREV_PO2PP_PP)     REPORT_VAL_PREV_MNTH
,  SUM(PREV2_PO2PP_PP)     REPORT_VAL_PREV_2MNTH
,  IFNULL(SUM(CUR_PO2PP_PP),0) - IFNULL(SUM(PREV_PO2PP_PP),0) REPORT_VAL_CHANGE
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_12MNTH
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_CURR_YTD
,  CAST(NULL AS DECIMAL(38,4)) AS REPORT_VAL_PREV_YTD
,  CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP) AS REC_START_DT
,  CAST('9999-12-31 23:59:59' AS TIMESTAMP)  AS REC_END_DT
,  0 AS REC_DELETED_FLAG
,  NULL AS CTL_ID
,  NULL AS INS_PROC_NAME
,  NULL AS INS_TXF_BATCHID
,  NULL AS UPD_PROC_NAME
,  NULL AS UPD_TXF_BATCHID   
,  DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  VOL_NET_ADD_CHNL_PP NET_ADD
FULL OUTER JOIN VOL_CLSTR_MAST_PP AS CLSTR_MAST
	ON NET_ADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD
	AND NET_ADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD
	AND NET_ADD.TMBN_CD = CLSTR_MAST.TUMBON_CD
LEFT JOIN VOL_ZONE_PP as ZI
	ON CLSTR_MAST.ZONE_EN=ZI.MAP_ZONE_EN
WHERE CHNL IS NOT NULL 
GROUP BY 1,2,3,4,5,6,7,8,9;
