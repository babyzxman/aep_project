/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_USAG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PP_USAG
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  ----------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_USAG
#  ----------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ----------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ----------------------------------------------------------------------
#  Kanokwan R.      2023-03-14         Initial Version
#  Kanokwan R.      2023-04-25         Change step insert from target table to temp ready to target (Pop value Processing column)
#  ----------------------------------------------------------------------
########################################################################*/

----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : SNP_DAIL_SUBR_LOCN -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('SNP_DAIL_SUBR_LOCN as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM DTPVTA.SNP_DAIL_SUBR_LOCN
       WHERE DT = DATE '${DATE_DATE}'
     ) SNP_DAIL_SUBR_LOCN ;	
	
----------------------------------------------------------------------------------
---- PRE-VALIDATE SOURCE TABLE : FCT_USG_DAIL -----
-----------------------------------------------------------------------------------
SELECT CASE WHEN CHECK_DATA = 0 THEN THROW_ERROR('FCT_USG_DAIL as of '||'${DATE_DATE}'||'  Data date not ready.') END
FROM ( SELECT SUM(1) AS CHECK_DATA
       FROM DTPVTA.FCT_USG_DAIL
       WHERE DT = DATE '${DATE_DATE}'
     ) FCT_USG_DAIL ;

-------------------------------------------------------------------------
-- MASTER
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS 
(
  SELECT PP_CLSTR_NM
		,PP_ZONE_CD
		,CASE WHEN PROVINCE_CD = -2 then 'BMA-East' 
			  WHEN PROVINCE_CD = -6 then 'NE-1' 
			  WHEN PROVINCE_CD = -8 then 'BMA-East' 
			  WHEN PROVINCE_CD = -9 then 'BMA-West' 
			  WHEN PROVINCE_CD = -11 then 'NE-2' 
			  ELSE PP_ZONE_EN
		 END AS PP_ZONE_EN
		,PP_REGION_EN
		,PO_CLSTR_CD
		,PO_CLSTR_NM
		,PO_ZONE_CD
		,CASE WHEN PROVINCE_CD = -2 then 'BMA-East' 
			  WHEN PROVINCE_CD = -6 then 'NE-1' 
			  WHEN PROVINCE_CD = -8 then 'BMA-East' 
			  WHEN PROVINCE_CD = -9 then 'BMA-West' 
			  WHEN PROVINCE_CD = -11 then 'NE-2' 
			  ELSE PO_ZONE_EN
		 END AS PO_ZONE_EN
		,PO_REGION_EN
		,PROVINCE_CD
		,PROVINCE_EN
		,PROVINCE_TH
		,AMPHUR_CD
		,AMPHUR_EN
		,AMPHUR_TH
		,TUMBON_CD
		,TUMBON_EN
		,TUMBON_TH
	
	FROM ${DB_AGG}.CLSTR_MAST
);

-------------------------------------------------------------------------
-- PROFILE SIM 
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TMP_SUBR_PROF ON COMMIT PRESERVE ROWS AS 
(
   SELECT PROFL.SUBR_ID
		 ,SIM.SIM_SPCL_TYPE_CD
		 ,SIM.SIM_SPCL_TYPE_NM
		 ,CASE WHEN UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%MASS%' THEN 'Mass SIM'
		 	   WHEN UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' 
			     OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' 
				 OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%HOLIDAY%' 
				 OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%TOURGUIDE%' THEN 'Tourist SIM'
		 	   WHEN SIM.SIM_SPCL_TYPE_NM LIKE '%MM%' 
			     OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%MYANMAR%'  
				 OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%' 
				 OR SIM.SIM_SPCL_TYPE_CD IN ('D21', 'D22', 'D23') THEN 'Migrant SIM'
		 	   WHEN UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%LAO%' THEN 'Migrant SIM'
		 	   WHEN SIM.SIM_SPCL_TYPE_NM LIKE '%CM%' 
			     OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%CAMBODIA%' 
				 OR UPPER(SIM.SIM_SPCL_TYPE_NM) LIKE '%KHMER%' THEN 'Migrant SIM'
		 	   ELSE 'Mass SIM' 
		  END AS SIM_TYPE
	  
	FROM ${DB_AGG}.DIM_SUBR_PROFL PROFL
	LEFT OUTER JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE SIM 
	ON PROFL.SIM_SPCL_TYPE_CD = SIM.SIM_SPCL_TYPE_CD
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES;
;

-------------------------------------------------------------------------
-- CALL TYPE
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_DIM_CALL_TYPE ON COMMIT PRESERVE ROWS AS
(
	SELECT B.USG_SRVC_PROD_ID
		  ,B.CALL_TYPE_GRP
	FROM ${DB_AGG}.DIM_CALL_TYPE AS B
	WHERE B.CALL_NATION IN ('Domestic')
	AND B.CALL_TYPE_GRP IN ('Voice', 'DATA')	
)
UNSEGMENTED ALL NODES
;

-------------------------------------------------------------------------
-- LOCATION
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_SNP_DAIL_SUBR_LOCN ON COMMIT PRESERVE ROWS AS 
(
	SELECT LOCN.DT
		  ,LOCN.SUBR_ID
	      ,CASE WHEN CAST(Trim(LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN LOCN.L4W_PROVNC_CD
	           	WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
	           	WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
	           	ELSE COALESCE(LOCN.L4W_PROVNC_CD ,'-1') 
	       END AS PROVINCE_CD
	      ,CASE WHEN CAST(Trim(LOCN.L4W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L4W_AMPHUR_CD
		        WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
		        WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
		        ELSE COALESCE(LOCN.L4W_AMPHUR_CD,'-1') 
	       END AS AMPHUR_CD
	      ,CASE WHEN CAST(Trim(LOCN.L4W_TMBN_CD) AS INT) > 0 THEN LOCN.L4W_TMBN_CD
		        WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
		        WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
		        ELSE COALESCE(LOCN.L4W_TMBN_CD,'-1') 
	       END AS TUMBON_CD

	FROM ${DB_AGG}.SNP_DAIL_SUBR_LOCN LOCN  
	WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
	AND LOCN.DT BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
)
SEGMENTED BY HASH(SUBR_ID, DT) ALL NODES
;

CREATE LOCAL TEMP TABLE VOL_DAIL_SUBR_LOCN ON COMMIT PRESERVE ROWS AS 
(
	SELECT LOCN.DT
		  ,LOCN.SUBR_ID
		  ,B.PP_ZONE_EN
		  ,B.PROVINCE_EN
		  ,B.AMPHUR_EN
		  ,B.TUMBON_EN
		  ,D.SIM_TYPE

	FROM VOL_SNP_DAIL_SUBR_LOCN LOCN
	
	LEFT JOIN TMP_SUBR_PROF AS D 
	ON LOCN.SUBR_ID = D.SUBR_ID
	
	LEFT OUTER JOIN TEMP_CLSTR_MAST B
	ON  LOCN.PROVINCE_CD = B.PROVINCE_CD
	AND LOCN.AMPHUR_CD = B.AMPHUR_CD
	AND LOCN.TUMBON_CD = B.TUMBON_CD
)
SEGMENTED BY HASH(SUBR_ID, DT) ALL NODES
;

-------------------------------------------------------------------------
-- USAGE 
-------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_FCT_USG_DAIL ON COMMIT PRESERVE ROWS AS
(
  SELECT A.DT
	    ,A.SUBR_ID
	    ,A.SUBR_TYPE	 
	    ,CASE WHEN Upper(A.USG_TYPE) = ('BONUS USAGE') THEN 'Bonus Charge'		
	       	  WHEN B.CALL_TYPE_GRP = 'Voice' AND A.PROD_ID <> -1 AND A.USG_REV <= 0 THEN 'Topping Charge'
	       	  WHEN B.CALL_TYPE_GRP = 'Voice' AND A.PROD_ID = -1 AND A.USG_REV <= 0 THEN 'Topping Charge'
	       	  WHEN B.CALL_TYPE_GRP = 'Voice' AND A.USG_REV > 0 THEN 'Main Charge'		
	       	  WHEN B.CALL_TYPE_GRP = 'DATA' AND A.PROD_ID <> -1 AND A.USG_REV <= 0 THEN 'Topping Charge'
	       	  WHEN B.CALL_TYPE_GRP = 'DATA' AND A.PROD_ID = -1 AND A.USG_REV <= 0 THEN 'Main Charge'
	       	  WHEN B.CALL_TYPE_GRP = 'DATA' AND A.USG_REV > 0 THEN 'Main Charge'		
	     END AS CHRG_TYPE
	    ,MAX(CASE WHEN B.CALL_TYPE_GRP IN ('Voice') THEN 1 ELSE 0 END) AS VC_USER
	    ,MAX(CASE WHEN B.CALL_TYPE_GRP IN ('DATA')  THEN 1 ELSE 0 END) AS DATA_USER
        ,SUM(CASE WHEN B.CALL_TYPE_GRP IN ('Voice') THEN Cast(A.SUM_OF_MOU AS DECIMAL(21,2)) ELSE 0 END) AS MOU
	    ,SUM(CASE WHEN B.CALL_TYPE_GRP IN ('DATA') THEN Cast(ZeroIfNull(A.SUM_OF_ACTL_VOL) AS DECIMAL(18,4))/Cast(1024 * 1024 AS DECIMAL(18, 4)) ELSE 0 END) AS DATA_MB

  FROM ${DB_AGG}.FCT_USG_DAIL AS A
  INNER JOIN VOL_DIM_CALL_TYPE B 
  ON A.USG_SRVC_PROD_ID = B.USG_SRVC_PROD_ID
  
  WHERE A.SUBR_TYPE = 'Prepaid'
  AND A.SRC = 'CDR'
  AND A.INCMNG_OUTGNG_IND = 'Outgoing'
  AND A.DT BETWEEN '${DATE_DATE}'::DATE -2 AND '${DATE_DATE}'::DATE
  GROUP BY 1, 2, 3, 4
)
SEGMENTED BY HASH(SUBR_ID, DT) ALL NODES
;

-------------------------------------------------------------------------
-- CLEAR DATA --
-------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PP_USAG',DATE '${DATE_DATE}'-2,DATE '${DATE_DATE}','true');

-------------------------------------------------------------------------
-- INSERT INTO TARGET TABLE : DAIL_PERF_PP_USAG
-------------------------------------------------------------------------
-- INSERT INTO ${DB_AGG_DASH}.DAIL_PERF_PP_USAG
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID,
 ACCT_TYPE,
 SIM_TYPE,
 REGION_NM,
 PROVINCE_EN,
 CHRG_TYPE,
 VC_USER,
 DATA_USER,
 MOU,
 DATA_MB,
 BUSINESS_DATE
)
SELECT A.DT AS DAY_ID
	  ,A.SUBR_TYPE AS ACCT_TYPE
	  ,COALESCE(E.SIM_TYPE    , 'Mass SIM') AS SIM_TYPE
	  ,COALESCE(E.PP_ZONE_EN  , 'unknown' ) AS REGION_NM
	  ,COALESCE(E.PROVINCE_EN , 'unknown' ) AS PROVINCE_EN
	  ,A.CHRG_TYPE
	  ,SUM(A.VC_USER) AS VC_USER
	  ,SUM(A.DATA_USER) AS DATA_USER
	  ,SUM(A.MOU) AS MOU
	  ,SUM(A.DATA_MB) AS DATA_MB
	  ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
FROM VOL_FCT_USG_DAIL AS A
INNER JOIN VOL_DAIL_SUBR_LOCN AS E 
ON A.SUBR_ID = E.SUBR_ID 
AND A.DT = E.DT

GROUP BY 1, 2, 3, 4, 5, 6
;