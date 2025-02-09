/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DG_FCT_MAU_ALL_CHNL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_DG_FCT_MAU_ALL_CHNL
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :
#  Description     :  Postpaid Revenue -1
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMTMP.VC2VCDM_DG_FCT_MAU_ALL_CHNL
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
#  1. EDMOACS.TRU_DG_FCT_MAU_ALL_CHNL
#  2. EDMOACS.DTN_DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* EDMTMP.VC2VCDM_DG_FCT_MAU_ALL_CHNL */
(
	 DT
	,ID
	,IDNT
	,PROD_KEY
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
	,CAST WHEN D_CUST.CUST_KEY IS NOT NULL THEN D_CUST.IDNT_NBR
	      ELSE 'N/A'
	 END AS IDNT
	,FCT.PROD_KEY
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
	EDMOACS.FCT_MAU_DTAC_CHNL AS FCT
LEFT JOIN EDMACS.DIM_PROFILE_PROD_MOL_SNAP_D AS D_MOL
ON
	D_MOL.PROD_KEY = FCT.PROD_KEY
AND D_MOL.SOURCE = 'DTN'
AND D_MOL.DATA_DT = FCT.DT
AND D_MOL.ACTV_IND = 1
LEFT JOIN EDMACS.DIM_PROFILE_CUST AS D_CUST
ON
	D_CUST.CUST_KEY = D_MOL.CUST_KEY
WHERE BUSINESS_DATE = '${DATE_DATE}'::date
UNION
SELECT
	 FCT.DT
	,FCT.ID
	,CAST WHEN D_CUST.CUST_KEY IS NOT NULL THEN D_CUST.IDNT_NBR
		  WHEN FCT.PROD_TYP_NM = 'True Online' AND D_TOL.IDNT_NBR IS NOT NULL THEN D_TOL.IDNT_NBR
	      ELSE 'N/A'
	 END AS IDNT
	,FCT.PROD_KEY
	,NVL(FCT.REF_RESRE_NBR,'N/A')
	,NVL(FCT.PROD_TYP_NM,'N/A')
	,NVL(FCT.PROD_CTGRY,'N/A')
	,FCT.SUB_CHNL
	,FCT.CHNL_NM
	,FCT.SRVC
	,FCT.SRC
	,FCT.CNT_DAU
	,FCT.CNT_MAU
	,FCT.DT
	,CURRENT_TIMESTAMP
FROM
	EDMOACS.FCT_MAU_ALL_CHNL FCT
LEFT JOIN EDMACS.DIM_PROFILE_PROD_MOL_SNAP_D AS D_MOL
ON
	D_MOL.PROD_KEY = FCT.PROD_KEY
AND FCT.PROD_TYP_NM = 'True Mobile'
AND D_MOL.SOURCE = 'TRUE'
AND D_MOL.DATA_DT = FCT.DT
AND D_MOL.ACTV_IND = 1

LEFT JOIN EDMACS.DIM_PROFILE_PROD_TVS_SNAP_D AS D_TVS
ON
	D_TVS.PROD_KEY = FCT.PROD_KEY
AND FCT.PROD_TYP_NM = 'True Vision'
AND D_TVS.SOURCE = 'TRUE'
AND D_TVS.DATA_DT = FCT.DT

LEFT JOIN EDMACS.CP_DIM_TOL_360_SNAP_D AS D_TOL
ON
	D_TOL.PROD_KEY = FCT.PROD_KEY
AND FCT.PROD_TYP_NM = 'True Online'
AND D_TOL.DATA_DT = FCT.DT

LEFT JOIN EDMACS.DIM_PROFILE_CUST AS D_CUST
ON
	D_CUST.CUST_KEY = D_MOL.CUST_KEY
OR	D_CUST.CUST_KEY = D_TOL.CUST_KEY

WHERE DT = '${DATE_DATE}'::date;
