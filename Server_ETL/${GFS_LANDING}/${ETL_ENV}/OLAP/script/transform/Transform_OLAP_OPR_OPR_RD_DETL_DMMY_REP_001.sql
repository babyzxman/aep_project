/***************************************************************************************
 ########################################################################################
 #  Project         :  DTAC - AEP
 #  Process name    :  OPR_RD_DETL_DMMY_REP
 #  Team            :  BI
 #  -------------------------------------------------------------------------------------
 #  Purpose         :  SQL Script for load semantic table RD_DETL_DMMY_REP
 #  -------------------------------------------------------------------------------------
 #  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
 #  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP_DMMY
 #               : DTPVTB.DWR_CCB_RD_TELP
 #               : DTPVTA_OPR.MAST_SPCL_TYPE
 #               : DTPVTO.DIM_CCB_RD_IMSI_GRUP
 #               : DTPVTO.DIM_CCB_RD_AREA
 #               : DTPVTB.DWR_CCB_RD_SIMD_VALD
 #  -------------------------------------------------------------------------------------
 #  TARGET TABLE : DTPVTA_OPR.RD_DETL_DMMY_REP
 #  -------------------------------------------------------------------------------------
 #  DATABASE VARIABLES AND SUBSTITUTE VALUES
 #      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
 #      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
 #      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
 #      ${DB_BASE}  =  DTPVTB       ** BAST TABLE                    **
 #      ${DB_OPR}   =  DTPVTA_OPR   ** TO INSERT LOG TABLE T3        **
 #      ${DB_TRG}   =  DTPVTA_OPR    	** TO DEV T3                     **
 #      ${DB_AGG}   =  DTPVTA
 -----------------------------------------------------------------------------------------
 #  Change History:
 #  Version   Changed By            Date            Descriptions
 #  -------------------------------------------------------------------------------------
 #  1.0       Ploykwan N.          28-09-2020       Initial Version
 #  1.1       Chusakulchat R.      29-09-2020       Initial Version
 #  1.2       Manthana T.          10-03-2021       Revise Script 
 ########################################################################################
 ****************************************************************************************/

CREATE LOCAL TEMPORARY TABLE VOL_RD_IMSI_GRUP ON COMMIT PRESERVE ROWS AS
(
SELECT 
		IMSI_GROUP
		,HLR
FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP RD_IMSI_GRUP 
WHERE RD_IMSI_GRUP.FILE_DATE = DATE '${DATE_DATE}'
GROUP BY 1,2
);

CREATE LOCAL TEMPORARY TABLE VOL_RD_AREA ON COMMIT PRESERVE ROWS AS
(
SELECT 
		AREA_CODE
		,AREA_DESC
FROM ${DB_ODS}.DIM_CCB_RD_AREA RD_AREA 
WHERE RD_AREA.FILE_DATE = DATE '${DATE_DATE}'
GROUP BY 1,2
);


/**********************************
 CREATE TEMP TABLE VOL_RD_DETL_DMMY
 **********************************/
CREATE LOCAL TEMPORARY TABLE VOL_RD_DETL_DMMY ON COMMIT PRESERVE ROWS AS
SELECT 
	T.TELP_TYPE,
	T.SPCL_TYPE,
	T.SPCL_TYPE_DESC,
	T.AREA_CODE,
	T.AREA_DESC,
	T.DMMY_NUMB,
	T.DMMY_STTS,
	T.CARD_NUMB,
	T.IMSI_GRUP,
	T.HLR,
	T.EXPR_DATE,
	T.ALLC_TYPE,
	T.RESV_FLAG
FROM (
		SELECT DISTINCT RD_TELP_DMMY.TELP_TYPE,
			RD_TELP_DMMY.SPCL_TYPE,
			MAST_SPCL_TYPE.SPCL_DESC AS SPCL_TYPE_DESC,
			RD_TELP_DMMY.AREA_CODE,
			RD_AREA.AREA_DESC,
			RD_TELP_DMMY.DMMY_NUMB,
			ROW_NUMBER() OVER (
				PARTITION BY RD_TELP_DMMY.AREA_CODE,
				RD_TELP_DMMY.DMMY_NUMB,
				RD_TELP_DMMY.IMSI_GRUP,
				RD_IMSI_GRUP.HLR
				ORDER BY RD_SIMD_VALD.EXPR_DATE DESC
			) AS ROW_NUMB,
			CASE
				WHEN RD_TELP_DMMY.TRNS_STTS = 'N' THEN 'Normal'
				WHEN RD_TELP_DMMY.TRNS_STTS = 'M' THEN 'Mapped'
				WHEN RD_TELP_DMMY.TRNS_STTS = 'P' THEN 'Preactivated'
				ELSE RD_TELP_DMMY.TRNS_STTS
			END DMMY_STTS,
			RD_TELP_DMMY.CARD_NUMB,
			RD_TELP_DMMY.IMSI_GRUP,
			RD_IMSI_GRUP.HLR,
			RD_SIMD_VALD.EXPR_DATE,
			RD_TELP.ALLC_TYPE,
			RD_TELP.RESV_FLAG
		FROM ${DB_BASE}.DWR_CCB_RD_TELP_DMMY RD_TELP_DMMY
			LEFT OUTER JOIN ${DB_OPR}.MAST_SPCL_TYPE MAST_SPCL_TYPE 
				ON MAST_SPCL_TYPE.SPCL_TYPE = RD_TELP_DMMY.SPCL_TYPE
			LEFT OUTER JOIN VOL_RD_IMSI_GRUP AS  RD_IMSI_GRUP 
				ON RD_IMSI_GRUP.IMSI_GROUP = RD_TELP_DMMY.IMSI_GRUP
			LEFT OUTER JOIN VOL_RD_AREA AS RD_AREA 
				ON RD_AREA.AREA_CODE = RD_TELP_DMMY.AREA_CODE
			LEFT OUTER JOIN ${DB_BASE}.DWR_CCB_RD_SIMD_VALD RD_SIMD_VALD 
				ON RD_SIMD_VALD.CARD_NUMB = RD_TELP_DMMY.CARD_NUMB
			LEFT OUTER JOIN ${DB_BASE}.DWR_CCB_RD_TELP RD_TELP 
				ON RD_TELP.CARD_NUMB = RD_TELP_DMMY.CARD_NUMB
		WHERE TO_DATE(RD_TELP_DMMY.LAST_CHNG_DTTM::VARCHAR(30),'YYYY-MM-DD') = DATE '${DATE_DATE}' 
	 ) T
WHERE T.ROW_NUMB = 1;

UPDATE ${DB_OPR}.RD_DETL_DMMY_REP
SET TELP_TYPE = VOL_RD_DETL_DMMY.TELP_TYPE
   ,SPCL_TYPE = VOL_RD_DETL_DMMY.SPCL_TYPE
   ,SPCL_TYPE_DESC = VOL_RD_DETL_DMMY.SPCL_TYPE_DESC
   ,AREA_DESC = VOL_RD_DETL_DMMY.AREA_DESC
   ,DMMY_STTS = VOL_RD_DETL_DMMY.DMMY_STTS
   ,CARD_NUMB = VOL_RD_DETL_DMMY.CARD_NUMB
   ,EXPR_DATE = VOL_RD_DETL_DMMY.EXPR_DATE
   ,ALLC_TYPE = VOL_RD_DETL_DMMY.ALLC_TYPE
   ,RESV_FLAG = VOL_RD_DETL_DMMY.RESV_FLAG
FROM VOL_RD_DETL_DMMY
WHERE ${DB_OPR}.RD_DETL_DMMY_REP.AREA_CODE = VOL_RD_DETL_DMMY.AREA_CODE
AND   ${DB_OPR}.RD_DETL_DMMY_REP.DMMY_NUMB = VOL_RD_DETL_DMMY.DMMY_NUMB
AND   ${DB_OPR}.RD_DETL_DMMY_REP.IMSI_GRUP = VOL_RD_DETL_DMMY.IMSI_GRUP
AND   ${DB_OPR}.RD_DETL_DMMY_REP.HLR = VOL_RD_DETL_DMMY.HLR;


/**********************************
 INSERT TO TARGET TABLE
 **********************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
	(
		TELP_TYPE,
		SPCL_TYPE,
		SPCL_TYPE_DESC,
		AREA_CODE,
		AREA_DESC,
		DMMY_NUMB,
		DMMY_STTS,
		CARD_NUMB,
		IMSI_GRUP,
		HLR,
		EXPR_DATE,
		ALLC_TYPE,
		RESV_FLAG,
		REC_START_DT,
		REC_END_DT,
		REC_DELETED_FLAG,
		BUSINESS_DATE
	)
SELECT TELP_TYPE,
	SPCL_TYPE,
	SPCL_TYPE_DESC,
	AREA_CODE,
	AREA_DESC,
	DMMY_NUMB,
	DMMY_STTS,
	CARD_NUMB,
	IMSI_GRUP,
	HLR,
	EXPR_DATE,
	ALLC_TYPE,
	RESV_FLAG,
	'${DATE_DATE} 00:00:00' AS REC_START_DT,
	'9999-12-31 23:59:59' AS REC_END_DT,
	'0' AS REC_DELETED_FLAG,
	'${DATE_DATE}' AS BUSINESS_DATE
FROM VOL_RD_DETL_DMMY SRC
WHERE NOT EXISTS (
		SELECT AREA_CODE,
			DMMY_NUMB,
			IMSI_GRUP,
			HLR
		FROM ${DB_OPR}.RD_DETL_DMMY_REP TGT
		WHERE TGT.AREA_CODE = SRC.AREA_CODE
			AND TGT.DMMY_NUMB = SRC.DMMY_NUMB
			AND TGT.IMSI_GRUP = SRC.IMSI_GRUP
			AND TGT.HLR = SRC.HLR
	);

