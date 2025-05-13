/*#######################################################################
#  Script          :  Transform_OLAP_VCDMDG_VCDM_DG_FCT_MAU_ALL_CHNL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_DG_FCT_MAU_ALL_CHNL
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :
#  Description     :  Postpaid Revenue -1
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMACS.DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#
#  Source Tables
#  1. EDWOACS.TRU_DG_FCT_MAU_ALL_CHNL
#  2. EDWOACS.DTN_DG_FCT_MAU_ALL_CHNL
#
#  EDWOACS -> ${DB_ODS}
#  EDWACS -> ${DB_AGG}
#
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE VOL_DIM_IDNT_MAPPING ON COMMIT PRESERVE ROWS AS
(
	SELECT
		 t.CUST_KEY
		,t.SOURCE
		,t.HASH_IDNT_NBR
	FROM (
		SELECT
			 CUST_KEY
			,SOURCE
			,HASH_IDNT_NBR
			,ROW_NUMBER() OVER (PARTITION BY CUST_KEY,SOURCE ORDER BY HASH_IDNT_NBR) as RNK
		FROM ${DB_AGG}.DIM_IDNT_MAPPING
	) t
	where t.RNK = 1
)
SEGMENTED BY hash(CUST_KEY,SOURCE) ALL NODES;

--STEP 2 Delete before insert business data before framework insedrt to target--
SELECT DROP_PARTITIONS ('${DB_TRG}.DG_FCT_MAU_ALL_CHNL','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

--STEP Insert to Ready target--
INSERT INTO ${DB_TRG}.DG_FCT_MAU_ALL_CHNL /* EDMACS.DG_FCT_MAU_ALL_CHNL */
(
	 DT
	,ID
	,HASH_IDNT_NBR
	,PROD_KEY
	,CUST_KEY
	,CUST_BAGG_KEY
	,CUST_ACCNT_KEY
	,REF_RESRE_NBR
	,PROD_TYP_NM
	,PROD_CTGRY
	,SUB_CHNL
	,CHNL_NM
	,SRVC
	,SRC
	,CNT_DAU
	,CNT_MAU
	,DATA_DT
	,VC_SYN_DATE
)
SELECT
	 FCT.DT
	,FCT.ID
	,D_IDNT.HASH_IDNT_NBR
	,FCT.PROD_KEY
	,FCT.CUST_KEY
	,FCT.CUST_BAGG_KEY
	,FCT.CUST_ACCNT_KEY
	,FCT.REF_RESRE_NBR
	,FCT.PROD_TYP_NM
	,FCT.PROD_CTGRY
	,FCT.SUB_CHNL
	,FCT.CHNL_NM
	,FCT.SRVC
	,FCT.SRC
	,FCT.CNT_DAU
	,FCT.CNT_MAU
	,FCT.BUSINESS_DATE
	,CURRENT_TIMESTAMP
FROM
	${DB_ODS}.DTN_DG_FCT_MAU_ALL_CHNL AS FCT
LEFT JOIN VOL_DIM_IDNT_MAPPING AS D_IDNT
ON
    D_IDNT.SOURCE = 'DTN'
AND D_IDNT.CUST_KEY = FCT.CUST_KEY
WHERE BUSINESS_DATE = '${DATE_DATE}'::date;
-- UNION
-- SELECT
-- 	 FCT.DT
-- 	,FCT.ID
-- 	,NVL(D_IDNT_TRUE.HASH_IDNT_NBR,D_IDNT_DTN.HASH_IDNT_NBR)
-- 	,FCT.PROD_KEY
-- 	,FCT.CUST_KEY
-- 	,FCT.CUST_BAGG_KEY
-- 	,FCT.CUST_ACCNT_KEY
-- 	,NVL(FCT.REF_RESRE_NBR,'N/A')
-- 	,NVL(FCT.PROD_TYP_NM,'N/A')
-- 	,NVL(FCT.PROD_CTGRY,'N/A')
-- 	,FCT.SUB_CHNL
-- 	,FCT.CHNL_NM
-- 	,FCT.SRVC
-- 	,FCT.SRC
-- 	,FCT.CNT_DAU
-- 	,FCT.CNT_MAU
-- 	,FCT.DT
-- 	,CURRENT_TIMESTAMP
-- FROM
-- 	${DB_ODS}.TRU_DG_FCT_MAU_ALL_CHNL FCT
-- LEFT JOIN VOL_DIM_IDNT_MAPPING AS D_IDNT_TRUE
-- ON
-- 	D_IDNT.SOURCE = 'TRUE'
-- AND D_IDNT.CUST_KEY = FCT.CUST_KEY

-- LEFT JOIN VOL_DIM_IDNT_MAPPING AS D_IDNT_DTN
-- ON
-- 	D_IDNT.SOURCE = 'DTN'
-- AND D_IDNT_TRUE.HASH_IDNT_NBR IS NULL
-- AND D_IDNT.CUST_KEY = FCT.CUST_KEY

-- WHERE DT = '${DATE_DATE}'::date;
